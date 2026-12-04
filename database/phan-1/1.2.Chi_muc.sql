-- Năm nhu cầu truy cập nghiệp vụ. Chạy sau khi lấy EXPLAIN trước trong demo/1.2.Demo_EXPLAIN.sql.
-- Đây là các chỉ mục bổ sung, không phải chỉ mục tự sinh từ PK/UNIQUE.
BEGIN;

-- I1. Tra lịch chiếu theo phim và khoảng thời gian, sắp xếp theo giờ.
CREATE INDEX IF NOT EXISTS ix_cinema_suat_phim_gio
    ON cinema.suat_chieu (ma_phim, thoi_diem_bat_dau);

-- I2. Xem lịch sử đơn của một khách theo thời gian mới nhất.
CREATE INDEX IF NOT EXISTS ix_cinema_don_khach_gio
    ON cinema.don_hang (ma_tai_khoan_khach_hang, thoi_diem_tao DESC);

-- I3. Lọc các giao dịch thu thành công chưa hoàn theo thời điểm xác nhận.
CREATE INDEX IF NOT EXISTS ix_cinema_tt_thu_gio
    ON cinema.thanh_toan (thoi_diem_xac_nhan)
    WHERE trang_thai = 'THANH_CONG' AND thoi_diem_hoan IS NULL AND coalesce(so_tien_hoan,0) = 0;

-- I4. Danh sách mã tại một chi nhánh, truy ngược theo chi nhánh thay vì theo mã.
CREATE INDEX IF NOT EXISTS ix_cinema_km_cn_nguoc
    ON cinema.khuyen_mai_ap_dung_chi_nhanh (ma_chi_nhanh, ma_khuyen_mai);

-- I5. Đếm các đơn đã xác nhận dùng một chiến dịch để kiểm tra hạn mức.
CREATE INDEX IF NOT EXISTS ix_cinema_don_km_xac_nhan
    ON cinema.don_hang (ma_khuyen_mai)
    WHERE trang_thai = 'DA_XAC_NHAN';

COMMIT;
