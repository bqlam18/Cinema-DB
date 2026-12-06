-- 1.3. Ba truy vấn của Trang.
-- QUERY 1: Tra cứu phim và lịch chiếu
SELECT  cn.ten_chi_nhanh,
        pc.ten_phong,
        p.ten_phim,
        sc.dinh_dang,
        to_char(sc.thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh', 'HH24:MI')
            AS gio_bat_dau,
        to_char((sc.thoi_diem_bat_dau + sc.thoi_luong_ap_dung * INTERVAL '1 minute')
                    AT TIME ZONE 'Asia/Ho_Chi_Minh', 'HH24:MI')
            AS gio_ket_thuc,
        sc.ma_suat
FROM    cinema.suat_chieu  AS sc
JOIN    cinema.phim        AS p  ON p.ma_phim       = sc.ma_phim
JOIN    cinema.phong_chieu AS pc ON pc.ma_phong     = sc.ma_phong
JOIN    cinema.chi_nhanh   AS cn ON cn.ma_chi_nhanh = pc.ma_chi_nhanh
WHERE   cn.tinh_thanh = 'TP. Hồ Chí Minh'
  AND   cn.trang_thai = 'HOAT_DONG'
  AND   p.trang_thai  = 'DANG_CHIEU'
  AND   sc.dinh_dang  = '2D'
  AND   sc.thoi_diem_bat_dau >= TIMESTAMPTZ '2026-11-29 00:00:00+07'
  AND   sc.thoi_diem_bat_dau <  TIMESTAMPTZ '2026-11-30 00:00:00+07'
ORDER BY cn.ten_chi_nhanh, pc.ten_phong, sc.thoi_diem_bat_dau;


-- QUERY 2: Tra cứu đơn hàng thanh toán thành công
SELECT  dh.ma_don,
        to_char(dh.thoi_diem_tao AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM/YYYY HH24:MI')
            AS thoi_diem_tao,
        cn.ten_chi_nhanh,
        dh.kenh_dat,
        tk_kh.ho || ' ' || tk_kh.ten                                AS khach_hang,
        COALESCE(tk_nv.ho || ' ' || tk_nv.ten, 'Khách tự đặt online') AS nhan_vien_lap,
        tt.phuong_thuc,
        tt.so_tien,
        dh.tien_giam_ap_dung
FROM    cinema.don_hang   AS dh
JOIN    cinema.chi_nhanh  AS cn    ON cn.ma_chi_nhanh   = dh.ma_chi_nhanh
JOIN    cinema.khach_hang AS kh    ON kh.ma_tai_khoan   = dh.ma_tai_khoan_khach_hang
JOIN    cinema.tai_khoan  AS tk_kh ON tk_kh.ma_tai_khoan = kh.ma_tai_khoan
LEFT JOIN cinema.tai_khoan AS tk_nv ON tk_nv.ma_tai_khoan = dh.ma_nhan_vien_lap
JOIN    cinema.thanh_toan AS tt    ON tt.ma_don         = dh.ma_don
WHERE   dh.trang_thai = 'DA_XAC_NHAN'
  AND   tt.trang_thai = 'THANH_CONG'
  AND COALESCE(tt.so_tien_hoan, 0) = 0
  AND   dh.thoi_diem_tao >= TIMESTAMPTZ '2026-11-29 00:00:00+07'
  AND   dh.thoi_diem_tao <  TIMESTAMPTZ '2026-11-30 00:00:00+07'
ORDER BY tt.so_tien DESC, dh.thoi_diem_tao;

-- Câu 3. Khách chi tiêu cao hơn bình quân của những khách đã thanh toán.
SELECT
    tk.ma_tai_khoan,
    tk.ho,
    tk.ten,
    SUM(tt.so_tien) AS tong_chi_tieu
FROM cinema.tai_khoan tk
JOIN cinema.don_hang dh
    ON tk.ma_tai_khoan = dh.ma_tai_khoan_khach_hang
JOIN cinema.thanh_toan tt
    ON dh.ma_don = tt.ma_don
WHERE tt.trang_thai = 'THANH_CONG'
    AND dh.trang_thai = 'DA_XAC_NHAN'
    AND COALESCE(tt.so_tien_hoan, 0) = 0
GROUP BY tk.ma_tai_khoan, tk.ho, tk.ten
HAVING SUM(tt.so_tien) > (
    SELECT AVG(x.tong_chi_tieu)
    FROM (
        SELECT
            dh2.ma_tai_khoan_khach_hang,
            SUM(tt2.so_tien) AS tong_chi_tieu
        FROM cinema.don_hang dh2
        JOIN cinema.thanh_toan tt2
            ON dh2.ma_don = tt2.ma_don
        WHERE tt2.trang_thai = 'THANH_CONG'
            AND dh2.trang_thai = 'DA_XAC_NHAN'
            AND COALESCE(tt2.so_tien_hoan, 0) = 0
        GROUP BY dh2.ma_tai_khoan_khach_hang
    ) x
)
ORDER BY tong_chi_tieu DESC;
