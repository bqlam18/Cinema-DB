-- TÙY CHỌN. Chỉ chạy trong database riêng có tên cinema_v8_benchmark.
-- Tạo DB đó, tạo bảng, ràng buộc và nạp dữ liệu mẫu 1.1 trước. Không nạp dữ liệu đo vào DB làm bài.
-- Chỉ để đo độ chọn lọc và kế hoạch thực thi, không dùng cho kịch bản nghiệp vụ.
BEGIN;
DO $guard$
BEGIN
  IF current_database() <> 'cinema_v8_benchmark' THEN
    RAISE EXCEPTION 'Chi chay tep du lieu do chi muc trong database cinema_v8_benchmark';
  END IF;
END
$guard$;

INSERT INTO cinema.phim
 (ma_phim,ten_phim,thoi_luong_phut,ngay_bat_dau_duoc_chieu,ngay_ket_thuc_duoc_chieu,trang_thai)
VALUES ('BM-PHIM','Phim dữ liệu đo chỉ mục',100,'2027-01-01','2030-01-01','DANG_CHIEU');
INSERT INTO cinema.thuoc_the_loai VALUES ('BM-PHIM','TL001');
INSERT INTO cinema.phim_dinh_dang VALUES ('BM-PHIM','2D');

INSERT INTO cinema.suat_chieu
 (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
SELECT 'BM-SC-' || g, TIMESTAMPTZ '2027-01-01 08:00+07' + g * INTERVAL '2 hours',
       100, '2D', 'DA_LEN_LICH', 'BM-PHIM', 'PC002'
FROM generate_series(1,10000) g;

INSERT INTO cinema.khuyen_mai
 (ma_khuyen_mai,ma_nhap,ten,bat_dau,ket_thuc,gia_tri_don_toi_thieu,trang_thai)
SELECT 'BM-KM-' || g, 'BM-MA-' || g, 'Mã dữ liệu đo ' || g,
       TIMESTAMPTZ '2027-01-01 00:00+07', TIMESTAMPTZ '2030-01-01 00:00+07', 0, 'HOAT_DONG'
FROM generate_series(1,10000) g;
INSERT INTO cinema.voucher
SELECT 'BM-KM-' || g, 'SO_TIEN', 1000, NULL FROM generate_series(1,10000) g;
INSERT INTO cinema.khuyen_mai_ap_dung_chi_nhanh
SELECT 'BM-KM-' || g, CASE WHEN g=1 THEN 'CN002' ELSE 'CN001' END
FROM generate_series(1,10000) g;

INSERT INTO cinema.don_hang
 (ma_don,thoi_diem_tao,trang_thai,han_thanh_toan,kenh_dat,tien_giam_ap_dung,
  ma_tai_khoan_khach_hang,ma_khuyen_mai,ma_chi_nhanh)
SELECT 'BM-DH-' || g, t, 'DA_XAC_NHAN', t + INTERVAL '5 minutes',
       'ONLINE', 1000, 'TK003', 'BM-KM-1', 'CN002'
FROM (
  SELECT g,TIMESTAMPTZ '2027-01-01 08:00+07' + g * INTERVAL '10 minutes' AS t
  FROM generate_series(1,20000) g
) x;

INSERT INTO cinema.gom_san_pham
SELECT 'BM-DH-' || g,'SP003',1,50000 FROM generate_series(1,20000) g;

INSERT INTO cinema.thanh_toan
 (ma_thanh_toan,phuong_thuc,so_tien,thoi_diem_tao,thoi_diem_xac_nhan,ma_giao_dich_ngoai,trang_thai,ma_don)
SELECT 'BM-TT-' || g,'THE',49000,d.thoi_diem_tao + INTERVAL '1 minute',
       d.thoi_diem_tao + INTERVAL '2 minutes','BM-GD-' || g,'THANH_CONG',d.ma_don
FROM generate_series(1,20000) g
JOIN cinema.don_hang d ON d.ma_don = 'BM-DH-' || g;
COMMIT;
