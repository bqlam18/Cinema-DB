import logging

import psycopg
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from psycopg_pool import PoolTimeout
from pydantic.alias_generators import to_camel
from starlette.exceptions import HTTPException


log = logging.getLogger(__name__)


class ApiError(Exception):
    def __init__(self, status: int, code: str, message: str, fields: dict[str, str] | None = None):
        super().__init__(message)
        self.status = status
        self.code = code
        self.fields = fields

    def response(self) -> JSONResponse:
        body = {"code": self.code, "message": str(self)}
        if self.fields:
            body["fields"] = self.fields
        return JSONResponse({"error": body}, status_code=self.status)


def missing(label: str) -> ApiError:
    return ApiError(404, "P0002", f"Không tìm thấy {label}.")


def validation_error(errors: list[dict]) -> ApiError:
    fields = {}
    for error in errors:
        loc = error["loc"]
        if loc and loc[0] in ("body", "query", "path"):
            loc = loc[1:]
        if loc:
            key = to_camel(str(loc[0]))
            if key in ("email", "sdt"):
                key = "contact"
            fields.setdefault(key, "Giá trị không hợp lệ.")
    return ApiError(422, "22023", "Kiểm tra lại thông tin đã nhập.", fields)


def sql_error(error: psycopg.Error) -> ApiError:
    code = error.sqlstate
    primary = error.diag.message_primary
    if code == "P0002":
        return ApiError(404, code, primary or "Không tìm thấy dữ liệu yêu cầu.")
    if code in {"P2001", "P2002", "P2003", "P2004"}:
        return ApiError(409, code, primary or "Dữ liệu đã thay đổi. Vui lòng kiểm tra lại.")
    if code == "23505":
        return ApiError(409, code, "Mã đã tồn tại hoặc giao dịch đã được ghi nhận.")
    if code == "23503":
        return ApiError(409, code, "Dữ liệu còn được tham chiếu hoặc cấu hình liên quan đã thay đổi.")
    if code == "23P01":
        if error.diag.constraint_name == "ex_suat_chieu_phong_khoang":
            message = "Phòng đã có lịch trùng, tính cả 15 phút vệ sinh."
            return ApiError(409, code, message, {"thoiDiemBatDau": message})
        return ApiError(409, code, "Ghế vừa được chọn ở một đơn khác. Hãy kiểm tra lại sơ đồ.")
    if code in {"22001", "22003", "22007", "22008", "22023", "23502", "23514"}:
        return ApiError(422, "22023", "Dữ liệu vượt giới hạn hoặc chưa đúng quy tắc nghiệp vụ.")
    if code in {"40001", "40P01", "55P03"}:
        return ApiError(409, code, "Dữ liệu đang được xử lý. Vui lòng thử lại.")
    if isinstance(error, psycopg.OperationalError):
        return ApiError(503, "DB_UNAVAILABLE", "Database đang tạm thời không truy cập được.")
    log.error("Unexpected PostgreSQL error (SQLSTATE %s)", code)
    return ApiError(500, "DB_ERROR", "Không thể hoàn tất thao tác trên database.")


def add_error_handlers(app: FastAPI) -> None:
    @app.exception_handler(ApiError)
    async def handle_domain(_: Request, error: ApiError):
        return error.response()

    @app.exception_handler(RequestValidationError)
    async def handle_validation(_: Request, error: RequestValidationError):
        return validation_error(error.errors()).response()

    @app.exception_handler(psycopg.Error)
    async def handle_sql(_: Request, error: psycopg.Error):
        return sql_error(error).response()

    @app.exception_handler(PoolTimeout)
    async def handle_pool(_: Request, error: PoolTimeout):
        return ApiError(503, "DB_UNAVAILABLE", "Database đang tạm thời không truy cập được.").response()

    @app.exception_handler(HTTPException)
    async def handle_http(_: Request, error: HTTPException):
        message = "Không tìm thấy đường dẫn." if error.status_code == 404 else "Yêu cầu không được hỗ trợ."
        return ApiError(error.status_code, f"HTTP_{error.status_code}", message).response()
