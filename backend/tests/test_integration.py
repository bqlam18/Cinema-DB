from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta
from decimal import Decimal
from uuid import uuid4

import psycopg
from fastapi.testclient import TestClient
from psycopg.rows import dict_row

from app import orders


PREFIX = "/api/v1"


def response_json(response, expected=200):
    assert response.status_code == expected, response.text
    return response.json()


def inventory(client, branch):
    return response_json(client.get(f"{PREFIX}/branches/{branch}/products"))["items"]


def show_to_buy(client, branch="CN001"):
    shows = response_json(client.get(f"{PREFIX}/showtimes", params={"maPhim": "PH001", "maChiNhanh": branch}))["items"]
    return next(show for show in shows if show["dangBan"] and show["maPhong"].startswith("PCW"))


def hold_request(show, seats, with_snack=False):
    products = [{"maSanPham": "SP001", "soLuong": 1}] if with_snack else []
    return {"maSuat": show["maSuat"], "ghe": seats, "sanPham": products, "email": "test@example.invalid"}


def purchase_product(client, branch, code, count=1):
    return client.post(f"{PREFIX}/orders", json={"maChiNhanh": branch, "ghe": [],
                       "sanPham": [{"maSanPham": code, "soLuong": count}], "sdt": "0900000000"})


def confirm(client, order, *, code=None, key=None):
    body = {"phuongThuc": "DEMO", "idempotencyKey": key or uuid4().hex}
    if code:
        body["maNhap"] = code
    return client.post(f"{PREFIX}/orders/{order}/confirm", json=body)


def test_catalogue_returns_seed_and_prices(client):
    assert response_json(client.get(f"{PREFIX}/health"))["status"] == "ok"
    movies = response_json(client.get(f"{PREFIX}/movies", params={"search": "running man viet nam"}))
    assert movies["total"] == 1 and movies["items"][0]["maPhim"] == "PH001"
    assert movies["items"][0]["posterUrl"] == "/images/ph001.webp"
    assert response_json(client.get(f"{PREFIX}/branches"))["total"] == 3
    show = show_to_buy(client)
    seats = response_json(client.get(f"{PREFIX}/showtimes/{show['maSuat']}/seats"))["seats"]
    assert any(s["trangThai"] == "BAO_TRI" for s in seats)
    assert len(seats) == 48 and any(s["trangThai"] == "TRONG" and isinstance(s["donGiaVe"], str) for s in seats)
    assert response_json(client.get(f"{PREFIX}/movies/PH404"), 404)["error"]["code"] == "P0002"


def test_admin_auth_and_origin(client, settings):
    assert client.get(f"{PREFIX}/admin/movies").status_code == 401
    login = f"{PREFIX}/auth/admin/login"
    assert client.post(login, json={"password": "wrong"}).status_code == 401
    assert client.post(login, headers={"Origin": "https://other.invalid"}, json={"password": settings.admin_password}).status_code == 403
    response = client.post(login, json={"password": settings.admin_password})
    assert response.status_code == 200 and "HttpOnly" in response.headers["set-cookie"]
    assert response_json(client.get(f"{PREFIX}/auth/admin/session"))["authenticated"] is True
    assert client.post(f"{PREFIX}/auth/admin/logout").status_code == 204
    assert client.get(f"{PREFIX}/admin/movies").status_code == 401


def test_movie_procedures_and_patch(admin_client):
    url = f"{PREFIX}/admin/movies"
    movie = {"maPhim": "PHTEST01", "tenPhim": "Phim kiểm thử", "thoiLuongPhut": 100,
             "ngayBatDauDuocChieu": "2026-11-01", "ngayKetThucDuocChieu": "2026-12-31",
             "trangThai": "SAP_CHIEU", "tuoiToiThieu": 13, "tomTat": "Nội dung kiểm thử"}
    assert response_json(admin_client.post(url, json={**movie, "tuoiToiThieu": 12}), 422)["error"]["code"] == "22023"
    assert response_json(admin_client.post(url, json=movie), 201)["maPhim"] == "PHTEST01"
    assert response_json(admin_client.post(url, json=movie), 409)["error"]["code"] == "23505"
    updated = response_json(admin_client.patch(f"{url}/PHTEST01", json={"thoiLuongPhut": 105, "tomTat": None}))
    assert (updated["thoiLuongPhut"], updated["tomTat"], updated["tuoiToiThieu"]) == (105, None, 13)
    assert admin_client.delete(f"{url}/PHTEST01").status_code == 204
    assert response_json(admin_client.delete(f"{url}/PH001"), 409)["error"]["code"] == "23503"


def test_show_history_and_exclusion_are_distinct(admin_client):
    base = f"{PREFIX}/admin/showtimes"
    historical = response_json(admin_client.get(base, params={"maSuat": "SC003"}))["items"][0]
    keys = ("maPhim", "maPhong", "thoiDiemBatDau", "thoiLuongApDung", "dinhDang", "longTieng", "phuDe", "trangThai")
    changed = {key: historical[key] for key in keys}
    changed["thoiDiemBatDau"] = "2026-11-29T18:35:00+07:00"
    assert response_json(admin_client.patch(f"{base}/SC003", json=changed), 409)["error"]["code"] == "P2001"
    assert response_json(admin_client.delete(f"{base}/SC003"), 409)["error"]["code"] == "P2001"
    preserved = response_json(admin_client.get(base, params={"maSuat": "SC003"}))["items"][0]
    assert preserved["phuDe"] == historical["phuDe"] and preserved["thoiDiemBatDau"] == historical["thoiDiemBatDau"]

    new = {"maPhim": "PH001", "maPhong": "PC001", "thoiDiemBatDau": "2026-11-29T23:37:00+07:00",
           "thoiLuongApDung": 100, "dinhDang": "2D", "longTieng": None, "phuDe": ["Tiếng Việt"], "trangThai": "DA_LEN_LICH"}
    assert response_json(admin_client.post(base, json=new), 409)["error"]["code"] == "23P01"
    created = response_json(admin_client.post(base, json={**new, "thoiDiemBatDau": "2026-11-29T23:38:00+07:00"}), 201)
    assert created["phuDe"] == ["Tiếng Việt"]
    edited = response_json(admin_client.patch(f"{base}/{created['maSuat']}",
                           json={**new, "thoiDiemBatDau": "2026-11-29T23:43:00+07:00", "phuDe": []}))
    assert edited["phuDe"] == []
    assert admin_client.delete(f"{base}/{created['maSuat']}").status_code == 204


def test_revenue_comes_from_hau_procedure(admin_client):
    url = f"{PREFIX}/admin/reports/revenue"
    params = {"tuNgay": "2026-11-01", "denNgay": "2026-11-30"}
    report = response_json(admin_client.get(url, params=params))
    assert (report["tongThu"], report["soGiaoDich"], report["binhQuanMoiRap"]) == ("604000.00", 4, "201333.33")
    assert [(item["maChiNhanh"], item["tongThu"]) for item in report["items"]] == [
        ("CN001", "364000.00"), ("CN002", "240000.00"), ("CN003", "0.00")]
    assert [item["xepLoai"] for item in report["items"]] == [
        "Khoản thu tốt", "Khoản thu tốt", "Chưa phát sinh khoản thu"]
    branch = response_json(admin_client.get(url, params={**params, "maChiNhanh": "CN003"}))
    assert branch["binhQuanMoiRap"] is None and branch["tongThu"] == "0.00"
    assert response_json(admin_client.get(url, params={**params, "denNgay": "2026-10-31"}), 422)["error"]["fields"]["denNgay"]
    promos = response_json(admin_client.get(f"{PREFIX}/admin/promotions"))["items"]
    assert any(p["maNhap"] == "WEBGIAM10" and p["maPhim"] == ["PH001"] for p in promos)


def test_hold_voucher_ticket_and_idempotency(client, settings):
    show = show_to_buy(client)
    other = TestClient(client.app, base_url=str(client.base_url))
    try:
        request = hold_request(show, ["A2", "A3"], with_snack=True)
        with ThreadPoolExecutor(max_workers=2) as workers:
            pending = [workers.submit(api.post, f"{PREFIX}/orders", json=request) for api in (client, other)]
            outcomes = [job.result() for job in pending]
        assert sorted(response.status_code for response in outcomes) == [201, 409]
        assert next(response.json() for response in outcomes if response.status_code == 409)["error"]["code"] == "23P01"
        winner, outsider = (client, other) if outcomes[0].status_code == 201 else (other, client)
        success = next(response for response in outcomes if response.status_code == 201)
        held = success.json()
        key = held["maDon"]
        assert "HttpOnly" in success.headers["Set-Cookie"]
        assert held["trangThai"] == "CHO_THANH_TOAN" and held["ve"] == []
        assert 0 < (datetime.fromisoformat(held["hanThanhToan"]) - datetime.fromisoformat(held["thoiDiemTao"])).total_seconds() <= 300

        assert purchase_product(outsider, "CN002", "SP003").status_code == 201
        assert outsider.get(f"{PREFIX}/orders/{key}").status_code == 404
        assert confirm(outsider, key).status_code == 404
        assert response_json(winner.post(f"{PREFIX}/orders/{key}/promotion/check", json={"maNhap": "WEBTANGNUOC"}))["maLyDo"] == "SAI_CHI_NHANH"
        promo = response_json(winner.post(f"{PREFIX}/orders/{key}/promotion/check", json={"maNhap": "WEBGIAM10"}))
        assert promo["hopLe"] is True and Decimal(promo["tienGiamDeXuat"]) == Decimal(held["tamTinh"]) / 10
        with psycopg.connect(settings.database_url) as conn:
            conn.execute("""
                INSERT INTO cinema.the_thanh_vien
                    (ma_the, ngay_cap, trang_thai, ma_tai_khoan_khach_hang)
                SELECT 'THETEST01', DATE '2026-10-01', 'HOAT_DONG', ma_tai_khoan_khach_hang
                FROM cinema.don_hang WHERE ma_don = %s
            """, (key,))
        marker = uuid4().hex
        paid = response_json(confirm(winner, key, code="WEBGIAM10", key=marker))
        repeated = response_json(confirm(winner, key, code="WEBGIAM10", key=marker))
        assert paid["trangThai"] == "DA_XAC_NHAN" and len(paid["ve"]) == 2
        assert paid["ve"] == repeated["ve"] and paid["thanhToan"] == repeated["thanhToan"]
        assert paid["ve"] == response_json(winner.get(f"{PREFIX}/orders/{key}"))["ve"]
        assert response_json(confirm(winner, key, key=marker), 409)["error"]["code"] == "IDEMPOTENCY_MISMATCH"
        with psycopg.connect(settings.database_url, row_factory=dict_row) as conn:
            actual = conn.execute("""
                SELECT (SELECT count(*) FROM cinema.thanh_toan WHERE ma_don = %(id)s) AS payments,
                       (SELECT count(*) FROM cinema.ve WHERE ma_don = %(id)s) AS tickets,
                       (SELECT count(*) FROM cinema.dat_ghe WHERE ma_don = %(id)s AND trang_thai = 'DA_CHOT') AS seats,
                       (SELECT so_diem_thay_doi FROM cinema.lich_su_diem
                        WHERE ma_don = %(id)s AND loai_giao_dich = 'TICH_DIEM') AS points
            """, {"id": key}).fetchone()
        assert actual == {"payments": 1, "tickets": 2, "seats": 2, "points": int(Decimal(paid["tongTien"]) // 10000)}
    finally:
        other.close()


def test_expiry_releases_seat(client, settings, monkeypatch):
    show = show_to_buy(client)
    request = hold_request(show, ["B1"])
    with monkeypatch.context() as hold:
        hold.setattr(orders, "FIVE_MINUTES", timedelta(seconds=2))
        old = response_json(client.post(f"{PREFIX}/orders", json=request), 201)["maDon"]
    with psycopg.connect(settings.database_url) as conn:
        conn.execute("""
            SELECT pg_sleep_until(han_thanh_toan + interval '1 millisecond')
            FROM cinema.don_hang WHERE ma_don = %s
        """, (old,))
    assert response_json(client.get(f"{PREFIX}/orders/{old}"))["trangThai"] == "HET_HAN"
    assert response_json(confirm(client, old), 409)["error"]["code"] == "NGOAI_HAN_DON"
    assert client.post(f"{PREFIX}/orders", json=request).status_code == 201
    with psycopg.connect(settings.database_url) as conn:
        conn.execute("UPDATE cinema.dat_ghe SET trang_thai = 'DA_GIAI_PHONG' WHERE ma_don = %s", (old,))
        assert conn.execute("SELECT trang_thai FROM cinema.don_hang WHERE ma_don = %s", (old,)).fetchone() == ("HET_HAN",)


def test_product_order_coupon_and_stock_rollback(client, settings):
    items = {row["maSanPham"]: row["soLuongTon"] for row in inventory(client, "CN002")}
    order = response_json(purchase_product(client, "CN002", "SP003"), 201)
    key = order["maDon"]
    promo = response_json(client.post(f"{PREFIX}/orders/{key}/promotion/check", json={"maNhap": "WEBTANGNUOC"}))
    assert promo["hopLe"] is True and promo["maQuaTang"] == "SP002"
    confirmed = response_json(confirm(client, key, code="WEBTANGNUOC"))
    assert not confirmed["ve"] and confirmed["tongTien"] == order["tamTinh"]
    assert confirmed["quaTang"]["maSanPham"] == "SP002"
    now = {row["maSanPham"]: row["soLuongTon"] for row in inventory(client, "CN002")}
    assert (now["SP003"], now["SP002"]) == (items["SP003"] - 1, items["SP002"] - 1)

    first = response_json(purchase_product(client, "CN003", "SP001"), 201)["maDon"]
    with psycopg.connect(settings.database_url) as conn:
        conn.execute("UPDATE cinema.chi_nhanh_ban_san_pham SET so_luong_ton = 0 WHERE ma_chi_nhanh='CN003' AND ma_san_pham='SP001'")
    rejected = response_json(confirm(client, first), 409)
    assert rejected["error"]["code"] == "SAN_PHAM_KHONG_KHA_DUNG"
    assert response_json(client.get(f"{PREFIX}/orders/{first}"))["trangThai"] == "CHO_THANH_TOAN"
    with psycopg.connect(settings.database_url) as conn:
        assert conn.execute("SELECT count(*) FROM cinema.thanh_toan WHERE ma_don = %s", (first,)).fetchone()[0] == 0
