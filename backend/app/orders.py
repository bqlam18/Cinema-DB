import secrets
from datetime import timedelta

from fastapi import APIRouter, Request, Response
from psycopg import Connection

from .auth import customer_for_order, require_customer, set_session_cookie
from .catalog import show_by_id
from .db import database, db_time, money, new_id
from .errors import ApiError, missing
from .models import ConfirmOrder, Id, OrderCreate, PromotionCheck


router = APIRouter(prefix="/orders", tags=["Đặt vé"])
FIVE_MINUTES = timedelta(minutes=5)


def owned(conn: Connection, order: str, customer: str, *, write=False):
    query = """
        SELECT d.*, c.ten_chi_nhanh FROM cinema.don_hang d JOIN cinema.chi_nhanh c USING (ma_chi_nhanh)
        WHERE d.ma_don = %s AND d.ma_tai_khoan_khach_hang = %s
    """
    data = conn.execute(query + (" FOR UPDATE OF d" if write else " FOR SHARE OF d"), (order, customer)).fetchone()
    if data is None:
        raise missing("đơn hàng trong phiên này")
    return data


def lock_show(conn: Connection, code: str):
    show = conn.execute("""
        SELECT s.*, r.ma_chi_nhanh, r.trang_thai AS room_status, p.trang_thai AS film_status,
               c.trang_thai AS branch_status
        FROM cinema.suat_chieu s JOIN cinema.phong_chieu r USING (ma_phong)
        JOIN cinema.phim p USING (ma_phim) JOIN cinema.chi_nhanh c USING (ma_chi_nhanh)
        WHERE s.ma_suat = %s FOR SHARE OF s, r, p, c
    """, (code,)).fetchone()
    if show is None:
        raise missing("suất chiếu")
    return show


def check_sale(show: dict, now) -> None:
    if (show["trang_thai"] != "DA_LEN_LICH" or show["room_status"] != "HOAT_DONG"
        or show["branch_status"] != "HOAT_DONG" or show["film_status"] != "DANG_CHIEU"
        or show["thoi_diem_bat_dau"] <= now + FIVE_MINUTES):
        raise ApiError(409, "SUAT_KHONG_HOP_LE", "Suất chiếu đã ngừng bán hoặc chưa mở bán.")


def stock_rows(conn: Connection, branch: str, codes, *, lock=False):
    if not codes:
        return {}
    query = """
        SELECT b.ma_san_pham, b.gia_ban, b.so_luong_ton, b.trang_thai_ban, p.trang_thai
        FROM cinema.chi_nhanh_ban_san_pham b JOIN cinema.san_pham p USING (ma_san_pham)
        WHERE b.ma_chi_nhanh = %s AND b.ma_san_pham = ANY(%s::text[])
        ORDER BY b.ma_san_pham
    """
    rows = conn.execute(query + (" FOR UPDATE OF b" if lock else ""), (branch, sorted(codes))).fetchall()
    return {row["ma_san_pham"]: row for row in rows}


def check_stock(rows: dict, counts: dict[str, int]) -> None:
    for code, wanted in counts.items():
        row = rows.get(code)
        if not row or row["trang_thai_ban"] != "DANG_BAN" or row["trang_thai"] != "DANG_BAN" or row["so_luong_ton"] < wanted:
            raise ApiError(409, "SAN_PHAM_KHONG_KHA_DUNG", "Sản phẩm hoặc quà tặng đã hết tồn ở chi nhánh.", {
                "sanPham": "Kiểm tra lại số lượng sản phẩm."
            })


def check_open(order: dict, now) -> None:
    if order["trang_thai"] == "HET_HAN" or (order["trang_thai"] == "CHO_THANH_TOAN" and order["han_thanh_toan"] <= now):
        raise ApiError(409, "NGOAI_HAN_DON", "Hết thời gian giữ đơn. Bạn có thể chọn lại ghế hoặc sản phẩm.")
    if order["trang_thai"] != "CHO_THANH_TOAN":
        raise ApiError(409, "P2002", "Đơn hiện không ở trạng thái chờ thanh toán.")


def order_summary(conn: Connection, order: dict):
    order_id = order["ma_don"]
    now = db_time(conn)
    status = order["trang_thai"]
    if status == "CHO_THANH_TOAN" and order["han_thanh_toan"] <= now:
        status = "HET_HAN"

    seats = conn.execute("""
        SELECT d.so_thu_tu AS "soDong", d.so_ghe AS "soGhe", g.loai_ghe AS "loaiGhe", d.don_gia_ve AS "donGiaVe"
        FROM cinema.dat_ghe d JOIN cinema.ghe g USING (ma_phong, so_ghe)
        WHERE d.ma_don = %s AND d.trang_thai <> 'DA_GIAI_PHONG' ORDER BY d.so_thu_tu
    """, (order_id,)).fetchall()
    products = conn.execute("""
        SELECT g.ma_san_pham AS "maSanPham", s.ten_san_pham AS "tenSanPham", g.so_luong AS "soLuong",
               g.don_gia_tai_dat AS "donGiaTaiDat"
        FROM cinema.gom_san_pham g JOIN cinema.san_pham s USING (ma_san_pham)
        WHERE g.ma_don = %s ORDER BY g.ma_san_pham
    """, (order_id,)).fetchall()
    subtotal = sum(row["donGiaVe"] for row in seats) + sum(row["donGiaTaiDat"] * row["soLuong"] for row in products)
    discount = min(subtotal, order["tien_giam_ap_dung"] or 0)
    for row in seats:
        row["donGiaVe"] = money(row["donGiaVe"])
    for row in products:
        row["donGiaTaiDat"] = money(row["donGiaTaiDat"])

    payment = gift = None
    tickets = []
    if status == "DA_XAC_NHAN":
        payment = conn.execute("""
            SELECT coalesce(ma_giao_dich_ngoai, ma_thanh_toan) AS "maGiaoDich",
                   thoi_diem_xac_nhan AS "thoiDiemXacNhan", so_tien::text AS "soTien"
            FROM cinema.thanh_toan WHERE ma_don = %s AND trang_thai = 'THANH_CONG'
        """, (order_id,)).fetchone()
        tickets = conn.execute("""
            SELECT v.ma_ve AS "maVe", v.ma_qr AS "maQr", d.so_ghe AS "soGhe"
            FROM cinema.ve v JOIN cinema.dat_ghe d USING (ma_don, so_thu_tu)
            WHERE v.ma_don = %s AND v.trang_thai <> 'DA_HUY' ORDER BY v.so_thu_tu
        """, (order_id,)).fetchall()
        gift = conn.execute("""
            SELECT s.ma_san_pham AS "maSanPham", s.ten_san_pham AS "tenSanPham",
                   x.so_luong_qua_tang AS "soLuong", '0.00' AS "donGiaTaiDat"
            FROM cinema_web.xac_nhan_don x JOIN cinema.san_pham s ON s.ma_san_pham = x.ma_qua_tang
            WHERE x.ma_don = %s
        """, (order_id,)).fetchone()

    return {
        "maDon": order_id, "maChiNhanh": order["ma_chi_nhanh"], "tenChiNhanh": order["ten_chi_nhanh"],
        "trangThai": status, "thoiDiemTao": order["thoi_diem_tao"], "hanThanhToan": order["han_thanh_toan"],
        "serverNow": now, "suat": show_by_id(conn, order["ma_suat"]) if order["ma_suat"] else None,
        "ghe": seats, "sanPham": products, "quaTang": gift, "tamTinh": money(subtotal), "tienGiam": money(discount),
        "tongTien": payment["soTien"] if payment else money(subtotal - discount), "ve": tickets, "thanhToan": payment,
    }


@router.post("", status_code=201)
def create_order(body: OrderCreate, request: Request, response: Response):
    with database(request).connection() as conn:
        show = lock_show(conn, body.ma_suat) if body.ma_suat else None
        if show:
            branch = show["ma_chi_nhanh"]
        else:
            branch = body.ma_chi_nhanh
            if not conn.execute("""
                SELECT 1 FROM cinema.chi_nhanh WHERE ma_chi_nhanh = %s AND trang_thai = 'HOAT_DONG' FOR SHARE
            """, (branch,)).fetchone():
                raise missing("chi nhánh đang hoạt động")

        now = db_time(conn)
        prices = {}
        if show:
            check_sale(show, now)
            available = conn.execute("""
                SELECT so_ghe, trang_thai_ghe FROM cinema.fn_so_do_ghe_suat_chieu(%s,%s)
                WHERE so_ghe = ANY(%s::text[])
            """, (body.ma_suat, now, body.ghe)).fetchall()
            if len(available) != len(body.ghe) or any(row["trang_thai_ghe"] != "TRONG" for row in available):
                raise ApiError(409, "23P01", "Một số ghế vừa được giữ, đã bán hoặc không khả dụng.")
            for seat in body.ghe:
                prices[seat] = conn.execute("SELECT * FROM cinema.fn_tim_gia_ve(%s,%s)", (body.ma_suat, seat)).fetchone()

        counts = {item.ma_san_pham: item.so_luong for item in body.san_pham}
        products = stock_rows(conn, branch, counts)
        check_stock(products, counts)
        customer, token = customer_for_order(conn, request)
        order_id = new_id("DH")
        deadline = min(now + FIVE_MINUTES, show["thoi_diem_bat_dau"] - FIVE_MINUTES) if show else now + FIVE_MINUTES
        conn.execute("""
            INSERT INTO cinema.don_hang (ma_don, email, sdt, thoi_diem_tao, trang_thai, han_thanh_toan,
                         kenh_dat, tien_giam_ap_dung, ma_tai_khoan_khach_hang, ma_suat, ma_chi_nhanh)
            VALUES (%s,%s,%s,%s,'CHO_THANH_TOAN',%s,'ONLINE',0,%s,%s,%s)
        """, (order_id, body.email, body.sdt, now, deadline, customer, body.ma_suat, branch))

        with conn.cursor() as cur:
            if prices:
                cur.executemany("""
                    INSERT INTO cinema.dat_ghe (ma_don, so_thu_tu, thoi_diem_giu, han_giu, don_gia_ve,
                                               trang_thai, ma_phong, so_ghe, ma_gia, ma_suat)
                    VALUES (%s,%s,%s,%s,%s,'DANG_GIU',%s,%s,%s,%s)
                """, [(order_id, index, now, deadline, price["don_gia"], show["ma_phong"],
                       seat, price["ma_gia"], show["ma_suat"]) for index, (seat, price) in enumerate(sorted(prices.items()), 1)])
            if counts:
                cur.executemany("""
                    INSERT INTO cinema.gom_san_pham (ma_don, ma_san_pham, so_luong, don_gia_tai_dat)
                    VALUES (%s,%s,%s,%s)
                """, [(order_id, product, count, products[product]["gia_ban"]) for product, count in counts.items()])
        result = order_summary(conn, owned(conn, order_id, customer))

    if token:
        set_session_cookie(response, request, "customer", token)
    return result


@router.get("/{ma_don}")
def get_order(ma_don: Id, request: Request):
    with database(request).connection() as conn:
        return order_summary(conn, owned(conn, ma_don, require_customer(conn, request)))


def review_promotion(conn: Connection, order: str, code: str, now):
    return conn.execute("""
        SELECT k.*, s.ten_san_pham AS ten_qua_tang FROM cinema.kiem_tra_khuyen_mai(%s,%s,%s) k
        LEFT JOIN cinema.san_pham s ON s.ma_san_pham = k.ma_qua_tang
    """, (order, code, now)).fetchone()


@router.post("/{ma_don}/promotion/check")
def check_promotion(ma_don: Id, body: PromotionCheck, request: Request):
    with database(request).connection() as conn:
        owned(conn, ma_don, require_customer(conn, request))
        data = review_promotion(conn, ma_don, body.ma_nhap.upper(), db_time(conn))
        return {"hopLe": data["hop_le"], "maLyDo": data["ma_ly_do"], "thongBao": data["thong_bao"],
                "tienGiamDeXuat": money(data["tien_giam_de_xuat"]) if data["tien_giam_de_xuat"] is not None else None,
                "maQuaTang": data["ma_qua_tang"], "soLuongQuaTang": data["so_luong_qua_tang"], "tenQuaTang": data["ten_qua_tang"]}


def lock_held_seats(conn: Connection, order_id: str):
    return conn.execute("""
        SELECT dg.so_thu_tu, dg.ma_phong, dg.ma_suat, dg.trang_thai, dg.thoi_diem_giu, dg.han_giu, g.tinh_trang_vat_ly
        FROM cinema.dat_ghe dg JOIN cinema.ghe g USING (ma_phong, so_ghe)
        WHERE dg.ma_don = %s AND dg.trang_thai <> 'DA_GIAI_PHONG'
        ORDER BY dg.so_thu_tu FOR UPDATE OF dg FOR SHARE OF g
    """, (order_id,)).fetchall()


def verify_held_seats(rows: list, show: dict, now):
    if not rows or any(row["trang_thai"] != "DANG_GIU" or not row["thoi_diem_giu"] <= now < row["han_giu"]
                       or row["tinh_trang_vat_ly"] != "SU_DUNG_DUOC" or row["ma_phong"] != show["ma_phong"]
                       or row["ma_suat"] != show["ma_suat"] for row in rows):
        raise ApiError(409, "23P01", "Lượt giữ ghế đã hết hạn hoặc ghế không còn khả dụng.")


@router.post("/{ma_don}/confirm")
def confirm_order(ma_don: Id, body: ConfirmOrder, request: Request):
    with database(request).connection() as conn:
        customer = require_customer(conn, request)
        order = owned(conn, ma_don, customer, write=True)
        code = body.ma_nhap.upper() if body.ma_nhap else None
        if order["trang_thai"] == "DA_XAC_NHAN":
            previous = conn.execute("SELECT idempotency_key, ma_nhap FROM cinema_web.xac_nhan_don WHERE ma_don = %s",
                                    (ma_don,)).fetchone()
            if previous and previous["idempotency_key"] == body.idempotency_key:
                if previous["ma_nhap"] != code:
                    raise ApiError(409, "IDEMPOTENCY_MISMATCH", "Khóa xác nhận đã dùng cho nội dung khác.")
                return order_summary(conn, order)
        check_open(order, db_time(conn))

        show = lock_show(conn, order["ma_suat"]) if order["ma_suat"] else None
        promo = conn.execute("""
            SELECT k.ma_khuyen_mai, q.ma_san_pham, q.so_luong_qua_tang
            FROM cinema.khuyen_mai k LEFT JOIN cinema.coupon q USING (ma_khuyen_mai)
            WHERE k.ma_nhap = %s FOR UPDATE OF k
        """, (code,)).fetchone() if code else None
        lines = conn.execute("SELECT ma_san_pham, so_luong FROM cinema.gom_san_pham WHERE ma_don=%s", (ma_don,)).fetchall()
        counts = {line["ma_san_pham"]: line["so_luong"] for line in lines}
        stock_codes = set(counts)
        if promo and promo["ma_san_pham"]:
            stock_codes.add(promo["ma_san_pham"])
        stock = stock_rows(conn, order["ma_chi_nhanh"], stock_codes, lock=True)

        held = lock_held_seats(conn, ma_don) if show else []
        if not show and not conn.execute("""
            SELECT 1 FROM cinema.chi_nhanh WHERE ma_chi_nhanh = %s AND trang_thai = 'HOAT_DONG' FOR SHARE
        """, (order["ma_chi_nhanh"],)).fetchone():
            raise ApiError(409, "CHI_NHANH_NGUNG_HOAT_DONG", "Chi nhánh đã ngừng hoạt động.")

        now = db_time(conn)
        check_open(order, now)
        if show:
            check_sale(show, now)
            verify_held_seats(held, show, now)
        review = review_promotion(conn, ma_don, code, now) if code else None
        if review and not review["hop_le"]:
            raise ApiError(409, review["ma_ly_do"], review["thong_bao"], {"maNhap": review["thong_bao"]})
        gift = review["ma_qua_tang"] if review else None
        quantity = review["so_luong_qua_tang"] if review else None
        if gift:
            counts[gift] = counts.get(gift, 0) + quantity
        check_stock(stock, counts)

        price = conn.execute("SELECT * FROM cinema.fn_tinh_tong_tien_don(%s,%s)", (ma_don, now)).fetchone()
        discount = review["tien_giam_de_xuat"] if review else 0
        amount = price["tam_tinh"] - discount
        payment = new_id("TT")
        conn.execute("""
            INSERT INTO cinema.thanh_toan (ma_thanh_toan, phuong_thuc, so_tien, thoi_diem_tao, thoi_diem_xac_nhan,
                                           ma_giao_dich_ngoai, trang_thai, ma_don)
            VALUES (%s,'DEMO',%s,%s,%s,%s,'THANH_CONG',%s)
        """, (payment, amount, now, now, f"WEB-{payment}", ma_don))
        conn.execute("""
            UPDATE cinema.don_hang SET trang_thai='DA_XAC_NHAN', tien_giam_ap_dung=%s, ma_khuyen_mai=%s WHERE ma_don=%s
        """, (discount, review["ma_khuyen_mai"] if review else None, ma_don))
        if held:
            conn.execute("UPDATE cinema.dat_ghe SET trang_thai='DA_CHOT' WHERE ma_don=%s AND trang_thai='DANG_GIU'", (ma_don,))
        points = int(amount // 10_000)
        if points:
            conn.execute("""
                INSERT INTO cinema.lich_su_diem
                    (ma_giao_dich_diem, ma_the, ma_don, loai_giao_dich, thoi_diem, so_diem_thay_doi)
                SELECT %s, ma_the, %s, 'TICH_DIEM', %s, %s
                FROM cinema.the_thanh_vien
                WHERE ma_tai_khoan_khach_hang = %s AND trang_thai = 'HOAT_DONG'
                  AND ngay_cap <= (%s::timestamptz AT TIME ZONE 'Asia/Ho_Chi_Minh')::date
                ON CONFLICT (ma_don, loai_giao_dich) DO NOTHING
            """, (new_id("LD"), ma_don, now, points, customer, now))
        conn.execute("""
            INSERT INTO cinema_web.xac_nhan_don (ma_don, idempotency_key, ma_nhap, ma_qua_tang, so_luong_qua_tang)
            VALUES (%s,%s,%s,%s,%s)
        """, (ma_don, body.idempotency_key, code, gift, quantity))
        with conn.cursor() as cur:
            if counts:
                cur.executemany("""
                    UPDATE cinema.chi_nhanh_ban_san_pham SET so_luong_ton = so_luong_ton - %s
                    WHERE ma_chi_nhanh=%s AND ma_san_pham=%s
                """, [(count, order["ma_chi_nhanh"], product) for product, count in sorted(counts.items())])
            if held:
                cur.executemany("""
                    INSERT INTO cinema.ve (ma_ve, ma_qr, thoi_diem_phat_hanh, trang_thai, ma_don, so_thu_tu)
                    VALUES (%s,%s,%s,'CHUA_SU_DUNG',%s,%s)
                """, [(new_id("VE"), "CINE09-" + secrets.token_urlsafe(24), now, ma_don, row["so_thu_tu"]) for row in held])
        return order_summary(conn, owned(conn, ma_don, customer))
