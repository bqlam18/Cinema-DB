from datetime import date
from typing import Annotated

from fastapi import APIRouter, Query, Request
from psycopg import Connection

from .db import database, money, page
from .errors import missing
from .models import Id, MovieStatus


router = APIRouter(tags=["Danh mục"])

MOVIE_SELECT = """
    SELECT p.ma_phim AS "maPhim", p.ten_phim AS "tenPhim", p.thoi_luong_phut AS "thoiLuongPhut",
           p.ngay_bat_dau_duoc_chieu AS "ngayBatDauDuocChieu", p.ngay_ket_thuc_duoc_chieu AS "ngayKetThucDuocChieu",
           p.trang_thai AS "trangThai", p.ngon_ngu_goc AS "ngonNguGoc", p.tuoi_toi_thieu AS "tuoiToiThieu",
           p.tom_tat AS "tomTat", p.ngay_khoi_chieu AS "ngayKhoiChieu", p.poster_url AS "posterUrl",
           p.trailer_url AS "trailerUrl",
           CASE WHEN p.poster_url = '/images/ph001.webp' THEN '/images/hero.webp' END AS "backdropUrl",
           ARRAY(SELECT l.ten_the_loai FROM cinema.thuoc_the_loai t JOIN cinema.the_loai l USING (ma_the_loai)
                 WHERE t.ma_phim = p.ma_phim ORDER BY l.ma_the_loai) AS "theLoai",
           ARRAY(SELECT f.dinh_dang_co_the_co FROM cinema.dinh_dang_co_the_co f
                 WHERE f.ma_phim = p.ma_phim ORDER BY f.dinh_dang_co_the_co) AS "dinhDang"
    FROM cinema.phim AS p
"""

MOVIE_FILTER = """
    WHERE (%(admin)s OR p.trang_thai <> 'NGUNG_CHIEU')
      AND (%(status)s::text IS NULL OR p.trang_thai = %(status)s)
      AND (%(search)s::text IS NULL OR strpos(public.unaccent(lower(p.ten_phim || ' ' || p.ma_phim)),
                                             public.unaccent(lower(%(search)s))) > 0)
      AND (%(genre)s::text IS NULL OR EXISTS (
            SELECT 1 FROM cinema.thuoc_the_loai t JOIN cinema.the_loai l USING (ma_the_loai)
            WHERE t.ma_phim = p.ma_phim AND l.ten_the_loai = %(genre)s))
      AND ((%(branch)s::text IS NULL AND %(date)s::date IS NULL) OR EXISTS (
            SELECT 1 FROM cinema.suat_chieu s JOIN cinema.phong_chieu r USING (ma_phong)
            JOIN cinema.chi_nhanh c USING (ma_chi_nhanh)
            WHERE s.ma_phim = p.ma_phim AND s.trang_thai = 'DA_LEN_LICH'
              AND r.trang_thai = 'HOAT_DONG' AND c.trang_thai = 'HOAT_DONG' AND p.trang_thai = 'DANG_CHIEU'
              AND s.thoi_diem_bat_dau > statement_timestamp() + interval '5 minutes'
              AND (%(branch)s::text IS NULL OR c.ma_chi_nhanh = %(branch)s)
              AND (%(date)s::date IS NULL OR (s.thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = %(date)s)))
"""

SHOW_SELECT = """
    SELECT s.ma_suat AS "maSuat", s.ma_phim AS "maPhim", p.ten_phim AS "tenPhim", p.poster_url AS "posterUrl",
           p.tuoi_toi_thieu AS "tuoiToiThieu", p.ngon_ngu_goc AS "ngonNguGoc", s.ma_phong AS "maPhong",
           r.ten_phong AS "tenPhong", r.ma_chi_nhanh AS "maChiNhanh", c.ten_chi_nhanh AS "tenChiNhanh",
           s.thoi_diem_bat_dau AS "thoiDiemBatDau", s.thoi_luong_ap_dung AS "thoiLuongApDung", s.dinh_dang AS "dinhDang",
           s.long_tieng AS "longTieng", s.trang_thai AS "trangThai",
           ARRAY(SELECT d.phu_de FROM cinema.phu_de d
                 WHERE d.ma_suat = s.ma_suat ORDER BY d.phu_de) AS "phuDe",
           (s.trang_thai = 'DA_LEN_LICH' AND r.trang_thai = 'HOAT_DONG' AND c.trang_thai = 'HOAT_DONG'
            AND p.trang_thai = 'DANG_CHIEU' AND s.thoi_diem_bat_dau > statement_timestamp() + interval '5 minutes') AS "dangBan"
    FROM cinema.suat_chieu s JOIN cinema.phim p USING (ma_phim)
    JOIN cinema.phong_chieu r USING (ma_phong) JOIN cinema.chi_nhanh c USING (ma_chi_nhanh)
"""

PRODUCT_SELECT = """
    SELECT p.ma_san_pham AS "maSanPham", p.ten_san_pham AS "tenSanPham", p.loai_san_pham AS "loaiSanPham",
           p.mo_ta AS "moTa", b.gia_ban AS "giaBan", b.so_luong_ton AS "soLuongTon"
    FROM cinema.chi_nhanh_ban_san_pham b JOIN cinema.san_pham p USING (ma_san_pham)
    WHERE b.ma_chi_nhanh = %s AND p.trang_thai = 'DANG_BAN' AND b.trang_thai_ban = 'DANG_BAN'
"""


def movie_rows(conn: Connection, *, search=None, genre=None, status=None, branch=None, day=None, number=1, size=None, admin=False):
    filters = {"search": search.strip() if search else None, "genre": genre, "status": status, "branch": branch,
               "date": day, "admin": admin, "size": size, "offset": (number - 1) * size if size else 0}
    rows = conn.execute(MOVIE_SELECT + MOVIE_FILTER + " ORDER BY p.ma_phim LIMIT %(size)s OFFSET %(offset)s", filters).fetchall()
    if size is None:
        return page(rows)
    total = conn.execute("SELECT count(*) AS count FROM cinema.phim p " + MOVIE_FILTER, filters).fetchone()["count"]
    return page(rows, total)


def movie_by_id(conn: Connection, movie: str, *, admin=False):
    data = conn.execute(MOVIE_SELECT + " WHERE p.ma_phim = %s AND (%s OR p.trang_thai <> 'NGUNG_CHIEU')", (movie, admin)).fetchone()
    if data is None:
        raise missing("phim")
    return data


def show_by_id(conn: Connection, show: str):
    data = conn.execute(SHOW_SELECT + " WHERE s.ma_suat = %s", (show,)).fetchone()
    if data is None:
        raise missing("suất chiếu")
    return data


def show_rows(conn: Connection, *, show=None, movie=None, branch=None, room=None, day=None, admin=False):
    args = {"show": show, "movie": movie, "branch": branch, "room": room, "date": day, "admin": admin}
    return page(conn.execute(SHOW_SELECT + """
        WHERE (%(show)s::text IS NULL OR s.ma_suat = %(show)s)
          AND (%(movie)s::text IS NULL OR s.ma_phim = %(movie)s)
          AND (%(branch)s::text IS NULL OR c.ma_chi_nhanh = %(branch)s)
          AND (%(room)s::text IS NULL OR r.ma_phong = %(room)s)
          AND (%(date)s::date IS NULL OR (s.thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh')::date = %(date)s)
          AND (%(admin)s OR %(show)s::text IS NOT NULL OR s.trang_thai = 'DA_LEN_LICH' AND
               s.thoi_diem_bat_dau > statement_timestamp() AND p.trang_thai <> 'NGUNG_CHIEU' AND
               r.trang_thai = 'HOAT_DONG' AND c.trang_thai = 'HOAT_DONG')
        ORDER BY s.thoi_diem_bat_dau, s.ma_suat
    """, args).fetchall())


@router.get("/movies")
def movies(request: Request, search: Annotated[str | None, Query(max_length=200)] = None, genre: str | None = None,
           status: MovieStatus | None = None, branch: Id | None = None, date: date | None = None,
           page: Annotated[int, Query(ge=1, le=10000)] = 1, size: Annotated[int | None, Query(ge=1, le=100)] = None):
    with database(request).connection() as conn:
        return movie_rows(conn, search=search, genre=genre, status=status, branch=branch, day=date, number=page, size=size)


@router.get("/movies/{ma_phim}")
def movie(request: Request, ma_phim: Id):
    with database(request).connection() as conn:
        return movie_by_id(conn, ma_phim)


@router.get("/branches")
def branches(request: Request):
    with database(request).connection() as conn:
        return page(conn.execute("""
            SELECT ma_chi_nhanh AS "maChiNhanh", ten_chi_nhanh AS "tenChiNhanh", trang_thai AS "trangThai",
                   concat_ws(', ', nullif(so_nha_duong,''), nullif(phuong_xa,''), nullif(tinh_thanh,'')) AS "diaChi"
            FROM cinema.chi_nhanh ORDER BY ma_chi_nhanh
        """).fetchall())


def check_branch(conn: Connection, branch: str):
    if conn.execute("SELECT 1 FROM cinema.chi_nhanh WHERE ma_chi_nhanh = %s", (branch,)).fetchone() is None:
        raise missing("chi nhánh")


@router.get("/branches/{ma_chi_nhanh}/rooms")
def rooms(request: Request, ma_chi_nhanh: Id):
    with database(request).connection() as conn:
        check_branch(conn, ma_chi_nhanh)
        return page(conn.execute("""
            SELECT r.ma_phong AS "maPhong", r.ten_phong AS "tenPhong", r.ma_chi_nhanh AS "maChiNhanh", r.trang_thai AS "trangThai",
                   ARRAY(SELECT d.dinh_dang_ho_tro FROM cinema.dinh_dang_ho_tro d
                         WHERE d.ma_phong = r.ma_phong ORDER BY d.dinh_dang_ho_tro) AS "dinhDang"
            FROM cinema.phong_chieu r WHERE r.ma_chi_nhanh = %s ORDER BY r.ma_phong
        """, (ma_chi_nhanh,)).fetchall())


@router.get("/branches/{ma_chi_nhanh}/products")
def products(request: Request, ma_chi_nhanh: Id):
    with database(request).connection() as conn:
        check_branch(conn, ma_chi_nhanh)
        items = conn.execute(PRODUCT_SELECT + ' ORDER BY p.ma_san_pham', (ma_chi_nhanh,)).fetchall()
        for item in items:
            item["giaBan"] = money(item["giaBan"])
        return page(items)


@router.get("/showtimes")
def showtimes(request: Request, maSuat: Id | None = None, maPhim: Id | None = None, maChiNhanh: Id | None = None,
              maPhong: Id | None = None, date: date | None = None):
    with database(request).connection() as conn:
        return show_rows(conn, show=maSuat, movie=maPhim, branch=maChiNhanh, room=maPhong, day=date)


@router.get("/showtimes/{ma_suat}/seats")
def seats(request: Request, ma_suat: Id):
    with database(request).connection() as conn:
        show = show_by_id(conn, ma_suat)
        data = conn.execute("""
            SELECT statement_timestamp() AS "serverNow", coalesce(jsonb_agg(to_jsonb(g)
                        ORDER BY g."hangGhe", g."viTriTrongHang", g."soGhe"), '[]'::jsonb) AS seats
            FROM (
                SELECT s.so_ghe AS "soGhe", s.hang_ghe AS "hangGhe", s.vi_tri_trong_hang AS "viTriTrongHang",
                       s.loai_ghe AS "loaiGhe", CASE WHEN s.trang_thai_ghe = 'KHONG_KHA_DUNG' THEN 'BAO_TRI'
                                                ELSE s.trang_thai_ghe END AS "trangThai",
                       CASE WHEN %s AND s.trang_thai_ghe = 'TRONG'
                            THEN cinema_web.gia_ve_hien_thi(%s, s.so_ghe)::text END AS "donGiaVe"
                FROM cinema.fn_so_do_ghe_suat_chieu(%s) s
            ) g
        """, (show["dangBan"], ma_suat, ma_suat)).fetchone()
        return {"maPhong": show["maPhong"], **data}
