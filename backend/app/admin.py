from datetime import date
from typing import Annotated
from zoneinfo import ZoneInfo

from fastapi import APIRouter, Depends, Query, Request
from psycopg import Connection, errors
from pydantic import ValidationError

from .auth import require_admin
from .catalog import movie_by_id, movie_rows, show_by_id, show_rows
from .db import database, new_id, page
from .errors import ApiError, missing, validation_error
from .models import Id, MovieCreate, MovieFields, MoviePatch, MovieStatus, ShowWrite


router = APIRouter(prefix="/admin", tags=["Quản trị"], dependencies=[Depends(require_admin)])
VIETNAM = ZoneInfo("Asia/Ho_Chi_Minh")


def movie_args(movie: str, body: MovieFields) -> tuple:
    if body.ngay_ket_thuc_duoc_chieu < body.ngay_bat_dau_duoc_chieu or (
        body.ngay_khoi_chieu and body.ngay_khoi_chieu > body.ngay_ket_thuc_duoc_chieu
    ):
        raise ApiError(422, "22023", "Kỳ chiếu của phim không hợp lệ.", {
            "ngayKetThucDuocChieu": "Ngày kết thúc phải bằng hoặc sau ngày bắt đầu và ngày khởi chiếu."
        })
    return (movie, body.ten_phim, body.thoi_luong_phut, body.ngay_bat_dau_duoc_chieu, body.ngay_ket_thuc_duoc_chieu,
            body.tom_tat, body.ngay_khoi_chieu, body.ngon_ngu_goc, body.tuoi_toi_thieu, body.poster_url,
            body.trang_thai, body.trailer_url)


@router.get("/movies")
def movies(request: Request, search: Annotated[str | None, Query(max_length=200)] = None, genre: str | None = None,
           status: MovieStatus | None = None, branch: Id | None = None, date: date | None = None,
           page: Annotated[int, Query(ge=1, le=10000)] = 1, size: Annotated[int | None, Query(ge=1, le=100)] = None):
    with database(request).connection() as conn:
        return movie_rows(conn, search=search, genre=genre, status=status, branch=branch, day=date,
                          number=page, size=size, admin=True)


@router.post("/movies", status_code=201)
def add_movie(body: MovieCreate, request: Request):
    parameters = movie_args(body.ma_phim, body)
    with database(request).connection() as conn:
        try:
            conn.execute("CALL cinema.sp_them_phim(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)", parameters)
        except errors.UniqueViolation as exc:
            raise ApiError(409, "23505", "Mã phim đã tồn tại.", {"maPhim": "Chọn mã khác."}) from exc
        return movie_by_id(conn, body.ma_phim, admin=True)


@router.patch("/movies/{ma_phim}")
def edit_movie(ma_phim: Id, patch: MoviePatch, request: Request):
    with database(request).connection() as conn:
        record = conn.execute("SELECT * FROM cinema.phim WHERE ma_phim = %s FOR UPDATE", (ma_phim,)).fetchone()
        if record is None:
            raise missing("phim để sửa")
        values = {key: record[key] for key in MovieFields.model_fields}
        values.update(patch.model_dump(exclude_unset=True))
        try:
            body = MovieFields.model_validate(values)
        except ValidationError as exc:
            raise validation_error(exc.errors()) from exc
        conn.execute("CALL cinema.sp_cap_nhat_phim(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,true)", movie_args(ma_phim, body))
        return movie_by_id(conn, ma_phim, admin=True)


@router.delete("/movies/{ma_phim}", status_code=204)
def delete_movie(ma_phim: Id, request: Request):
    with database(request).connection() as conn:
        try:
            conn.execute("CALL cinema.sp_xoa_phim(%s)", (ma_phim,))
        except errors.ForeignKeyViolation as exc:
            raise ApiError(409, "23503", "Phim còn dữ liệu tham chiếu. Có thể chuyển sang ngừng chiếu.") from exc


@router.get("/showtimes")
def showtimes(request: Request, maSuat: Id | None = None, maPhim: Id | None = None, maChiNhanh: Id | None = None,
              maPhong: Id | None = None, date: date | None = None):
    with database(request).connection() as conn:
        return show_rows(conn, show=maSuat, movie=maPhim, branch=maChiNhanh, room=maPhong, day=date, admin=True)


def check_show(conn: Connection, body: ShowWrite) -> None:
    movie = conn.execute("""
        SELECT ngay_bat_dau_duoc_chieu, ngay_ket_thuc_duoc_chieu FROM cinema.phim WHERE ma_phim = %s FOR SHARE
    """, (body.ma_phim,)).fetchone()
    if movie is None:
        raise ApiError(422, "22023", "Phim không tồn tại.", {"maPhim": "Chọn một phim hợp lệ."})
    show_date = body.thoi_diem_bat_dau.astimezone(VIETNAM).date()
    if not movie["ngay_bat_dau_duoc_chieu"] <= show_date <= movie["ngay_ket_thuc_duoc_chieu"]:
        raise ApiError(422, "22023", "Suất chiếu nằm ngoài kỳ chiếu của phim.", {"thoiDiemBatDau": "Chọn ngày thuộc kỳ chiếu."})
    room = conn.execute("""
        SELECT 1 FROM cinema.phong_chieu r JOIN cinema.chi_nhanh c USING (ma_chi_nhanh)
        WHERE r.ma_phong = %s AND r.trang_thai = 'HOAT_DONG' AND c.trang_thai = 'HOAT_DONG'
    """, (body.ma_phong,)).fetchone()
    if room is None:
        raise ApiError(422, "22023", "Phòng hoặc chi nhánh hiện không hoạt động.", {"maPhong": "Chọn phòng đang hoạt động."})
    compatible = conn.execute("""
        SELECT 1 FROM cinema.phim_dinh_dang p JOIN cinema.dinh_dang_ho_tro r ON p.dinh_dang = r.dinh_dang_ho_tro
        WHERE p.ma_phim = %s AND r.ma_phong = %s AND p.dinh_dang = %s
    """, (body.ma_phim, body.ma_phong, body.dinh_dang)).fetchone()
    if compatible is None:
        raise ApiError(422, "22023", "Phim và phòng chưa hỗ trợ định dạng này.", {"dinhDang": "Chọn định dạng phù hợp."})


def store_subtitles(conn: Connection, show: str, subtitles: list[str]) -> None:
    conn.execute("DELETE FROM cinema.suat_chieu_phu_de WHERE ma_suat = %s", (show,))
    conn.execute("""
        INSERT INTO cinema.suat_chieu_phu_de (ma_suat, ngon_ngu_phu_de)
        SELECT %s, language FROM unnest(%s::text[]) AS language ON CONFLICT DO NOTHING
    """, (show, subtitles))


def show_args(body: ShowWrite) -> tuple:
    return (body.ma_phim, body.ma_phong, body.thoi_diem_bat_dau, body.thoi_luong_ap_dung,
            body.dinh_dang, body.long_tieng, body.trang_thai)


@router.post("/showtimes", status_code=201)
def add_showtime(body: ShowWrite, request: Request):
    with database(request).connection() as conn:
        check_show(conn, body)
        show = new_id("SC")
        conn.execute("""
            INSERT INTO cinema.suat_chieu (ma_suat, ma_phim, ma_phong, thoi_diem_bat_dau,
                                          thoi_luong_ap_dung, dinh_dang, long_tieng, trang_thai)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
        """, (show, *show_args(body)))
        store_subtitles(conn, show, body.phu_de)
        return show_by_id(conn, show)


@router.patch("/showtimes/{ma_suat}")
def edit_showtime(ma_suat: Id, body: ShowWrite, request: Request):
    with database(request).connection() as conn:
        current = conn.execute("SELECT * FROM cinema.suat_chieu WHERE ma_suat = %s FOR UPDATE", (ma_suat,)).fetchone()
        if current is None:
            raise missing("suất chiếu để sửa")

        fields = ("ma_phim", "ma_phong", "thoi_diem_bat_dau", "thoi_luong_ap_dung", "dinh_dang", "trang_thai")
        has_schedule_change = any(current[field] != getattr(body, field) for field in fields)
        historical = current["trang_thai"] in {"DA_KET_THUC", "DA_HUY"}
        if not historical:
            check_show(conn, body)
            if has_schedule_change and conn.execute("""
                SELECT 1 FROM cinema.don_hang WHERE ma_suat = %s AND
                  (trang_thai = 'DA_XAC_NHAN' OR trang_thai = 'CHO_THANH_TOAN' AND han_thanh_toan > statement_timestamp())
            """, (ma_suat,)).fetchone():
                raise ApiError(409, "SUAT_CO_DON", "Suất có đơn đang hiệu lực. Giữ nguyên phim, phòng, lịch và trạng thái.")

        conn.execute("""
            UPDATE cinema.suat_chieu SET ma_phim=%s, ma_phong=%s, thoi_diem_bat_dau=%s, thoi_luong_ap_dung=%s,
                                        dinh_dang=%s, long_tieng=%s, trang_thai=%s WHERE ma_suat=%s
        """, (*show_args(body), ma_suat))
        if historical:
            unchanged = show_by_id(conn, ma_suat)
            if set(unchanged["phuDe"]) != set(body.phu_de):
                raise ApiError(409, "P2001", "Phụ đề của suất lịch sử đã được khóa.")
            return unchanged
        store_subtitles(conn, ma_suat, body.phu_de)
        return show_by_id(conn, ma_suat)


@router.delete("/showtimes/{ma_suat}", status_code=204)
def delete_showtime(ma_suat: Id, request: Request):
    with database(request).connection() as conn:
        conn.execute("DELETE FROM cinema.suat_chieu_phu_de WHERE ma_suat = %s", (ma_suat,))
        if not conn.execute("DELETE FROM cinema.suat_chieu WHERE ma_suat = %s", (ma_suat,)).rowcount:
            raise missing("suất chiếu để xóa")


@router.get("/reports/revenue")
def revenue(tuNgay: date, denNgay: date, request: Request, maChiNhanh: Id | None = None):
    if denNgay < tuNgay:
        raise ApiError(422, "22023", "Khoảng ngày thống kê không hợp lệ.", {
            "denNgay": "Ngày kết thúc phải bằng hoặc sau ngày bắt đầu."
        })
    with database(request).connection() as conn:
        result = conn.execute("""
            CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh(%s, %s, 0, 'HOAT_DONG', %s, NULL, NULL, NULL)
        """, (tuNgay, denNgay, maChiNhanh)).fetchone()
        return result["ket_qua"]


@router.get("/promotions")
def promotions(request: Request):
    with database(request).connection() as conn:
        return page(conn.execute("""
            SELECT k.ma_nhap AS "maNhap", k.ten, CASE WHEN v.ma_khuyen_mai IS NOT NULL THEN 'VOUCHER' ELSE 'COUPON' END AS loai,
                   k.bat_dau AS "batDau", k.ket_thuc AS "ketThuc",
                   ARRAY(SELECT ma_phim FROM cinema.khuyen_mai_ap_dung_phim p
                         WHERE p.ma_khuyen_mai = k.ma_khuyen_mai ORDER BY ma_phim) AS "maPhim",
                   ARRAY(SELECT ma_chi_nhanh FROM cinema.khuyen_mai_ap_dung_chi_nhanh b
                         WHERE b.ma_khuyen_mai = k.ma_khuyen_mai ORDER BY ma_chi_nhanh) AS "maChiNhanh"
            FROM cinema.khuyen_mai k LEFT JOIN cinema.voucher v USING (ma_khuyen_mai)
            ORDER BY k.bat_dau DESC, k.ma_nhap
        """).fetchall())
