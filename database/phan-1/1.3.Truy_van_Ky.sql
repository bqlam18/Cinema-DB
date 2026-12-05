-- 1.3. Truy vấn của Kỳ.

-- Câu 3. Lịch sử đơn hàng của một khách hàng.
-- Đổi mã TK001 trong CTE tham_so khi cần xem khách hàng khác.
WITH tham_so AS (
    SELECT 'TK001'::varchar(20) AS ma_tai_khoan_khach_hang
)
SELECT
    dh.ma_don,
    tk.ma_tai_khoan,
    tk.ho || ' ' || tk.ten AS ten_khach_hang,
    dh.thoi_diem_tao,
    dh.trang_thai AS trang_thai_don,
    cn.ma_chi_nhanh,
    cn.ten_chi_nhanh,
    sc.ma_suat,
    p.ten_phim,
    sc.thoi_diem_bat_dau,
    ghe.so_dong_ghe,
    sp.so_mat_hang,
    sp.tong_so_luong_san_pham
FROM cinema.don_hang AS dh
JOIN cinema.tai_khoan AS tk
    ON tk.ma_tai_khoan = dh.ma_tai_khoan_khach_hang
JOIN cinema.chi_nhanh AS cn
    ON cn.ma_chi_nhanh = dh.ma_chi_nhanh
LEFT JOIN cinema.suat_chieu AS sc
    ON sc.ma_suat = dh.ma_suat
LEFT JOIN cinema.phim AS p
    ON p.ma_phim = sc.ma_phim
LEFT JOIN LATERAL (
    SELECT COUNT(*)::integer AS so_dong_ghe
    FROM cinema.dat_ghe AS dg
    WHERE dg.ma_don = dh.ma_don
) AS ghe ON TRUE
LEFT JOIN LATERAL (
    SELECT
        COUNT(*)::integer AS so_mat_hang,
        COALESCE(SUM(gsp.so_luong), 0)::integer AS tong_so_luong_san_pham
    FROM cinema.gom_san_pham AS gsp
    WHERE gsp.ma_don = dh.ma_don
) AS sp ON TRUE
WHERE dh.ma_tai_khoan_khach_hang = (SELECT ma_tai_khoan_khach_hang FROM tham_so)
ORDER BY dh.thoi_diem_tao DESC, dh.ma_don ASC;

-- Câu 4. Khuyến mãi đang có hiệu lực tại thời điểm chạy.
-- Để demo dữ liệu mẫu, thay CURRENT_TIMESTAMP bằng TIMESTAMPTZ '2026-11-16 12:00+07'.
WITH tham_so AS (
    SELECT CURRENT_TIMESTAMP AS thoi_diem_xet
)
SELECT
    km.ma_khuyen_mai,
    km.ma_nhap,
    km.ten,
    km.mo_ta,
    km.bat_dau,
    km.ket_thuc,
    km.gia_tri_don_toi_thieu,
    km.gioi_han_luot_dung
FROM cinema.khuyen_mai AS km
CROSS JOIN tham_so AS ts
WHERE km.trang_thai = 'HOAT_DONG'
  AND km.bat_dau <= ts.thoi_diem_xet
  AND km.ket_thuc > ts.thoi_diem_xet
ORDER BY km.ket_thuc ASC, km.ma_khuyen_mai ASC;
