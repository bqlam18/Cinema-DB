import hashlib
import hmac
import secrets

from fastapi import APIRouter, Request, Response
from psycopg import Connection

from .db import database, new_id
from .errors import ApiError
from .models import AdminLogin


router = APIRouter(prefix="/auth", tags=["Phiên demo"])
ADMIN_COOKIE = "cinel09_admin"
CUSTOMER_COOKIE = "cinel09_customer"
COOKIE_PATH = "/api/v1"
MAX_AGE = {"admin": 8 * 3600, "customer": 7 * 24 * 3600}


def token_hash(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


def find_session(conn: Connection, request: Request, role: str):
    cookie = ADMIN_COOKIE if role == "admin" else CUSTOMER_COOKIE
    token = request.cookies.get(cookie)
    if not token or len(token) > 128:
        return None
    return conn.execute("""
        SELECT s.ma_khach FROM cinema_web.phien s
        LEFT JOIN cinema.tai_khoan t ON t.ma_tai_khoan = s.ma_khach
        WHERE s.token_hash = %s AND s.vai_tro = %s AND s.het_han > statement_timestamp()
          AND (s.vai_tro = 'admin' OR t.trang_thai = 'HOAT_DONG')
    """, (token_hash(token), role)).fetchone()


def create_session(conn: Connection, role: str, customer: str | None = None) -> str:
    token = secrets.token_urlsafe(32)
    conn.execute("""
        INSERT INTO cinema_web.phien (token_hash, vai_tro, ma_khach, het_han)
        VALUES (%s, %s, %s, statement_timestamp() + make_interval(secs => %s))
    """, (token_hash(token), role, customer, MAX_AGE[role]))
    return token


def set_session_cookie(response: Response, request: Request, role: str, token: str) -> None:
    response.set_cookie(ADMIN_COOKIE if role == "admin" else CUSTOMER_COOKIE, token,
                        httponly=True, samesite="lax", secure=request.app.state.settings.secure_cookie,
                        max_age=MAX_AGE[role], path=COOKIE_PATH)


def require_admin(request: Request) -> None:
    with database(request).connection() as conn:
        if find_session(conn, request, "admin") is None:
            raise ApiError(401, "LOGIN_REQUIRED", "Đăng nhập quản trị để tiếp tục.")


def require_customer(conn: Connection, request: Request) -> str:
    session = find_session(conn, request, "customer")
    if not session:
        raise ApiError(401, "CUSTOMER_SESSION_REQUIRED", "Phiên đặt vé đã hết. Hãy tạo đơn mới trên trình duyệt này.")
    return session["ma_khach"]


def customer_for_order(conn: Connection, request: Request) -> tuple[str, str | None]:
    session = find_session(conn, request, "customer")
    if session:
        return session["ma_khach"], None
    customer = new_id("KW")
    conn.execute("""
        INSERT INTO cinema.tai_khoan (ma_tai_khoan, ho, ten, mat_khau_bam, email, trang_thai)
        VALUES (%s, 'Khách', 'CineL09', 'DEMO_SESSION_ONLY', %s, 'HOAT_DONG')
    """, (customer, f"{customer.lower()}@demo.invalid"))
    conn.execute("INSERT INTO cinema.khach_hang (ma_tai_khoan) VALUES (%s)", (customer,))
    return customer, create_session(conn, "customer", customer)


@router.get("/admin/session")
def admin_session(request: Request):
    with database(request).connection() as conn:
        return {"authenticated": find_session(conn, request, "admin") is not None}


@router.post("/admin/login")
def login(body: AdminLogin, request: Request, response: Response):
    if not hmac.compare_digest(body.password.encode(), request.app.state.settings.admin_password.encode()):
        raise ApiError(401, "INCORRECT_PASSWORD", "Mật khẩu quản trị demo không đúng.")
    with database(request).connection() as conn:
        revoke_admin(conn, request)
        token = create_session(conn, "admin")
    set_session_cookie(response, request, "admin", token)
    return {"authenticated": True}


def revoke_admin(conn: Connection, request: Request) -> None:
    token = request.cookies.get(ADMIN_COOKIE)
    if token and len(token) <= 128:
        conn.execute("DELETE FROM cinema_web.phien WHERE token_hash = %s AND vai_tro = 'admin'", (token_hash(token),))


@router.post("/admin/logout", status_code=204)
def logout(request: Request, response: Response):
    with database(request).connection() as conn:
        revoke_admin(conn, request)
    response.delete_cookie(ADMIN_COOKIE, path=COOKIE_PATH)
