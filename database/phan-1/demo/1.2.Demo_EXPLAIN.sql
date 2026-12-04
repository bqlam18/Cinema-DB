-- Chạy từng EXPLAIN, lưu kết quả lần 1 trước 1.2.Chi_muc.sql. Chạy lại sau 1.2.Chi_muc.sql.
-- Dùng cùng dữ liệu/cùng điều kiện; không tắt Seq Scan để ép chọn chỉ mục.
ANALYZE cinema.suat_chieu;
ANALYZE cinema.don_hang;
ANALYZE cinema.thanh_toan;
ANALYZE cinema.khuyen_mai_ap_dung_chi_nhanh;

-- I1: Lịch chiếu của một phim, một ngày.
EXPLAIN (ANALYZE, BUFFERS)
SELECT ma_suat, ma_phong, thoi_diem_bat_dau FROM cinema.suat_chieu
WHERE ma_phim = 'PH001'
  AND thoi_diem_bat_dau >= TIMESTAMPTZ '2026-11-02 00:00+07'
  AND thoi_diem_bat_dau < TIMESTAMPTZ '2026-11-03 00:00+07'
ORDER BY thoi_diem_bat_dau;

-- I2: Mười đơn đặt gần nhất của một khách.
EXPLAIN (ANALYZE, BUFFERS)
SELECT ma_don, trang_thai, thoi_diem_tao FROM cinema.don_hang
WHERE ma_tai_khoan_khach_hang = 'TK001'
ORDER BY thoi_diem_tao DESC LIMIT 10;

-- I3: Lọc khoản thu theo kỳ hẹp; cùng logic thời gian/trạng thái như Q5.
EXPLAIN (ANALYZE, BUFFERS)
SELECT ma_don, so_tien FROM cinema.thanh_toan
WHERE trang_thai = 'THANH_CONG' AND thoi_diem_hoan IS NULL AND coalesce(so_tien_hoan,0) = 0
  AND thoi_diem_xac_nhan >= TIMESTAMPTZ '2026-11-02 00:00+07'
  AND thoi_diem_xac_nhan <  TIMESTAMPTZ '2026-11-03 00:00+07';

-- I4: Danh sách chiến dịch được cấp cho một chi nhánh.
EXPLAIN (ANALYZE, BUFFERS)
SELECT ma_khuyen_mai FROM cinema.khuyen_mai_ap_dung_chi_nhanh
WHERE ma_chi_nhanh = 'CN002' ORDER BY ma_khuyen_mai;

-- I5: Số lượt đã dùng một mã đã chọn.
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM cinema.don_hang
WHERE ma_khuyen_mai = 'KM001' AND trang_thai = 'DA_XAC_NHAN';
