-- Chỉ dùng bộ dữ liệu mẫu của Trang. Nạp sau các ràng buộc Phần 1 và trước trigger Phần 2.
-- Hai đơn giữ ghế dùng mốc giờ cố định để so sánh kết quả demo.
-- Biểu giá mỗi ngày được biểu diễn theo hai nhóm ngày. Tên phim, mã đơn và khoản thu tháng 11 lấy từ bản Trang.
-- DH008 là ca hoàn toàn bộ. Các dòng điểm sai chủ thẻ hoặc thiếu đơn và đánh giá của DH008 được bỏ khỏi bộ cài.
BEGIN;
SET search_path TO cinema, public;
SET TIME ZONE 'Asia/Ho_Chi_Minh';

-- Bảng Phim
INSERT INTO cinema.phim
    (ma_phim, ten_phim, tom_tat, thoi_luong_phut, ngay_khoi_chieu, ngay_bat_dau_duoc_chieu, ngay_ket_thuc_duoc_chieu, ngon_ngu_goc, tuoi_toi_thieu, trang_thai) VALUES
    ('PH001', 'Running Man Việt Nam 2026: Về Nhà', 'Phim điện ảnh từ chương trình truyền hình Running Man Việt Nam.', 181, '2026-11-27', '2026-11-27', '2027-02-28', 'Tiếng Việt', 0, 'DANG_CHIEU'),
    ('PH002', 'Ngày Con Còn Mẹ', 'Phim tâm lý gia đình về tình mẹ con và sự tha thứ.', 113, '2026-11-11', '2026-11-11', '2027-01-15', 'Tiếng Việt', 16, 'DANG_CHIEU'),
    ('PH003', 'Mưa Đỏ', 'Phim lịch sử và chiến tranh Việt Nam.', 124, '2025-08-22', '2025-08-22', '2025-12-31', 'Tiếng Việt', 16, 'NGUNG_CHIEU'),
    ('PH006', 'Mai', 'Phim tâm lý tình cảm Việt Nam.', 131, '2024-02-10', '2024-02-10', '2024-05-31', 'Tiếng Việt', 18, 'NGUNG_CHIEU'),
    ('PH007', 'Inside Out 2', 'Phim hoạt hình về thế giới cảm xúc của Riley.', 96, '2024-06-14', '2024-06-14', '2024-12-31', 'Tiếng Anh', 0, 'NGUNG_CHIEU'),
    ('PH008', 'Ne Zha 2', 'Phim hoạt hình thần thoại Trung Quốc.', 128, '2025-02-08', '2025-02-08', '2025-12-31', 'Tiếng Trung', 13, 'NGUNG_CHIEU'),
    ('PH009', 'Đào, Phở và Piano', 'Phim điện ảnh lịch sử về Hà Nội thời chiến.', 130, '2024-02-09', '2024-02-09', '2024-05-31', 'Tiếng Việt', 16, 'NGUNG_CHIEU'),
    ('PH010', 'The Marvels', 'Phim siêu anh hùng thuộc vũ trụ Marvel.', 105, '2023-11-10', '2023-11-10', '2024-03-01', 'Tiếng Anh', 13, 'NGUNG_CHIEU');

-- Bảng Thể loại
INSERT INTO cinema.the_loai
    (ma_the_loai, ten_the_loai) VALUES
    ('TL001', 'Hài'),
    ('TL002', 'Tâm lý'),
    ('TL003', 'Gia đình'),
    ('TL004', 'Lịch sử'),
    ('TL005', 'Hoạt hình'),
    ('TL006', 'Hành động'),
    ('TL007', 'Phiêu lưu');

-- Bảng Chi nhánh
INSERT INTO cinema.chi_nhanh
    (ma_chi_nhanh, ten_chi_nhanh, so_nha_duong, phuong_xa, tinh_thanh, sdt, trang_thai) VALUES
    ('CN001', 'CGV Vincom Đồng Khởi', '72 Lê Thánh Tôn', 'Bến Nghé', 'TP. Hồ Chí Minh', '19006017', 'HOAT_DONG'),
    ('CN002', 'CGV Crescent Mall', '101 Tôn Dật Tiên', 'Tân Phú', 'TP. Hồ Chí Minh', '19006017', 'HOAT_DONG'),
    ('CN003', 'CGV Sư Vạn Hạnh', '11 Sư Vạn Hạnh', 'Phường 12', 'TP. Hồ Chí Minh', '19006017', 'HOAT_DONG');

-- Bảng Tài khoản
INSERT INTO cinema.tai_khoan
    (ma_tai_khoan, ho, ten, mat_khau_bam, email, trang_thai, sdt, thoi_diem_tao) VALUES
    ('TK001', 'Nguyễn Minh', 'An', 'DEMO_HASH_TK001', 'an.nguyen@example.com', 'HOAT_DONG', '0900000011', '2023-01-01 08:00:00+07'),
    ('TK002', 'Lê Thị', 'Hoa', 'DEMO_HASH_TK002', 'hoa.le@example.com', 'HOAT_DONG', '0900000012', '2023-01-01 08:00:00+07'),
    ('TK003', 'Trần Đức', 'Huy', 'DEMO_HASH_TK003', 'huy.tran@example.com', 'HOAT_DONG', '0900000013', '2023-01-01 08:00:00+07'),
    ('TK004', 'Phạm Gia', 'Bảo', 'DEMO_HASH_TK004', 'bao.pham@example.com', 'HOAT_DONG', '0900000014', '2023-01-01 08:00:00+07'),
    ('TK005', 'Đỗ Hồng', 'Nhung', 'DEMO_HASH_TK005', 'nhung.do@example.com', 'HOAT_DONG', '0900000015', '2023-01-01 08:00:00+07'),
    ('TK006', 'Võ Quốc', 'Khánh', 'DEMO_HASH_TK006', 'khanh.vo@example.com', 'HOAT_DONG', '0900000016', '2023-01-01 08:00:00+07'),
    ('TK101', 'Lê Mỹ', 'Dung', 'DEMO_HASH_TK101', 'dung.le@example.com', 'HOAT_DONG', '0900000101', '2023-01-01 08:00:00+07'),
    ('TK102', 'Phạm Minh', 'Kha', 'DEMO_HASH_TK102', 'kha.pham@example.com', 'HOAT_DONG', '0900000102', '2023-01-01 08:00:00+07'),
    ('TK103', 'Trần Bảo', 'Long', 'DEMO_HASH_TK103', 'long.tran@example.com', 'HOAT_DONG', '0900000103', '2023-01-01 08:00:00+07'),
    ('TK201', 'Đinh Hoài', 'Phương', 'DEMO_HASH_TK201', 'phuong.dinh@example.com', 'HOAT_DONG', '0900000201', '2023-01-01 08:00:00+07'),
    ('TK301', 'Huỳnh Ngọc', 'Thảo', 'DEMO_HASH_TK301', 'thao.huynh@example.com', 'HOAT_DONG', '0900000301', '2023-01-01 08:00:00+07');

-- Bảng Vị trí công việc
INSERT INTO cinema.vi_tri_cong_viec
    (ma_vi_tri, ten_vi_tri, mo_ta) VALUES
    ('VT001', 'Quản lý ca', 'Điều phối hoạt động chi nhánh'),
    ('VT002', 'Bán vé', 'Hỗ trợ khách mua vé và thanh toán'),
    ('VT003', 'Soát vé', 'Kiểm tra vé vào phòng chiếu'),
    ('VT004', 'Bán bắp nước', 'Phục vụ thức ăn và đồ uống');

-- Bảng Sản phẩm
INSERT INTO cinema.san_pham
    (ma_san_pham, ten_san_pham, loai_san_pham, mo_ta, trang_thai) VALUES
    ('SP001', 'Bắp rang bơ nhỏ', 'BAP_RANG', 'Bắp rang bơ size nhỏ', 'DANG_BAN'),
    ('SP002', 'Nước suối 500 ml', 'NUOC_UONG', 'Nước suối đóng chai 500 ml', 'DANG_BAN'),
    ('SP003', 'Combo một người', 'COMBO', 'Combo bắp và nước ưu đãi', 'DANG_BAN'),
    ('SP004', 'Coca-Cola 500 ml', 'NUOC_UONG', 'Nước ngọt Coca-Cola', 'DANG_BAN'),
    ('SP005', 'Combo bắp và nước lớn', 'COMBO', 'Bắp rang lớn và nước ngọt', 'DANG_BAN'),
    ('SP006', 'Bắp rang bơ lớn', 'BAP_RANG', 'Bắp rang bơ size lớn', 'DANG_BAN');

-- Bảng Khuyến mãi
INSERT INTO cinema.khuyen_mai
    (ma_khuyen_mai, ma_nhap, ten, mo_ta, bat_dau, ket_thuc, gia_tri_don_toi_thieu, gioi_han_luot_dung, trang_thai) VALUES
    ('KM001', 'VE2D20', 'Giảm 20% tiền vé 2D', 'Giảm tối đa 50.000đ; áp dụng riêng tiền vé.', '2026-11-01 00:00+07', '2027-01-31 23:59+07', 100000, 100, 'HOAT_DONG'),
    ('KM002', 'TANGNUOC', 'Tặng nước suối', 'Tặng một chai nước suối khi mua combo.', '2026-11-01 00:00+07', '2027-01-31 23:59+07', 50000, 80, 'HOAT_DONG'),
    ('KM003', 'GIAM20000', 'Giảm 20.000đ đơn hàng', 'Áp dụng từ 150.000đ', '2026-11-01 00:00+07', '2027-01-31 23:59+07', 150000, 60, 'HOAT_DONG');

-- Bảng Đạo diễn
INSERT INTO cinema.dao_dien
    (ma_phim, dao_dien) VALUES
    ('PH002', 'Vũ Ngọc Đãng'),
    ('PH003', 'Đặng Thái Huyền'),
    ('PH006', 'Trấn Thành'),
    ('PH007', 'Kelsey Mann'),
    ('PH008', 'Yang Yu'),
    ('PH009', 'Phi Tiến Sơn'),
    ('PH010', 'Nia DaCosta');

-- Bảng Diễn viên
INSERT INTO cinema.dien_vien
    (ma_phim, ho_ten, vai_dien) VALUES
    ('PH002', 'Hồng Đào', 'Vai diễn trong phim'),
    ('PH002', 'Phương Anh Đào', 'Vai diễn trong phim'),
    ('PH003', 'Đỗ Nhật Hoàng', 'Vai diễn trong phim'),
    ('PH006', 'Phương Anh Đào', 'Vai diễn trong phim'),
    ('PH006', 'Tuấn Trần', 'Vai diễn trong phim'),
    ('PH007', 'Amy Poehler', 'Lồng tiếng'),
    ('PH007', 'Maya Hawke', 'Lồng tiếng'),
    ('PH010', 'Brie Larson', 'Carol Danvers');

-- Bảng Thuộc thể loại
INSERT INTO cinema.thuoc_the_loai
    (ma_phim, ma_the_loai) VALUES
    ('PH001', 'TL001'),
    ('PH001', 'TL007'),
    ('PH002', 'TL002'),
    ('PH002', 'TL003'),
    ('PH003', 'TL004'),
    ('PH006', 'TL002'),
    ('PH007', 'TL005'),
    ('PH007', 'TL003'),
    ('PH008', 'TL005'),
    ('PH008', 'TL007'),
    ('PH009', 'TL004'),
    ('PH010', 'TL006');

-- Bảng Phòng chiếu
INSERT INTO cinema.phong_chieu
    (ma_phong, ten_phong, suc_chua_thiet_ke, trang_thai, ma_chi_nhanh) VALUES
    ('PC001', 'Phòng 1', 12, 'HOAT_DONG', 'CN001'),
    ('PC002', 'Phòng 2', 12, 'HOAT_DONG', 'CN001'),
    ('PC003', 'Phòng 1', 12, 'HOAT_DONG', 'CN002'),
    ('PC004', 'Phòng 1', 12, 'HOAT_DONG', 'CN003');

-- Bảng Định dạng hỗ trợ
INSERT INTO cinema.dinh_dang_ho_tro
    (ma_phong, dinh_dang_ho_tro) VALUES
    ('PC001', '2D'),
    ('PC002', '2D'),
    ('PC003', '2D'),
    ('PC004', '2D'),
    ('PC004', '3D');

-- Bảng Định dạng của phim
INSERT INTO cinema.dinh_dang_co_the_co
    (ma_phim, dinh_dang_co_the_co) VALUES
    ('PH001', '2D'),
    ('PH002', '2D'),
    ('PH003', '2D'),
    ('PH006', '2D'),
    ('PH007', '2D'),
    ('PH008', '2D'),
    ('PH009', '2D'),
    ('PH010', '2D'),
    ('PH007', '3D'),
    ('PH010', '3D');

-- Bảng Ghế
INSERT INTO cinema.ghe
    (ma_phong, so_ghe, hang_ghe, vi_tri_trong_hang, loai_ghe, tinh_trang_vat_ly) VALUES
    ('PC001', 'A1', 'A', 1, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A2', 'A', 2, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A3', 'A', 3, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A4', 'A', 4, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A5', 'A', 5, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A6', 'A', 6, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'B1', 'B', 1, 'VIP', 'SU_DUNG_DUOC'),
    ('PC001', 'B2', 'B', 2, 'VIP', 'SU_DUNG_DUOC'),
    ('PC001', 'B3', 'B', 3, 'VIP', 'SU_DUNG_DUOC'),
    ('PC001', 'B4', 'B', 4, 'VIP', 'SU_DUNG_DUOC'),
    ('PC001', 'B5', 'B', 5, 'VIP', 'SU_DUNG_DUOC'),
    ('PC001', 'B6', 'B', 6, 'VIP', 'BAO_TRI'),
    ('PC002', 'A1', 'A', 1, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'A2', 'A', 2, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'A3', 'A', 3, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'A4', 'A', 4, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'A5', 'A', 5, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'A6', 'A', 6, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'B1', 'B', 1, 'VIP', 'SU_DUNG_DUOC'),
    ('PC002', 'B2', 'B', 2, 'VIP', 'SU_DUNG_DUOC'),
    ('PC002', 'B3', 'B', 3, 'VIP', 'SU_DUNG_DUOC'),
    ('PC002', 'B4', 'B', 4, 'VIP', 'SU_DUNG_DUOC'),
    ('PC002', 'B5', 'B', 5, 'VIP', 'SU_DUNG_DUOC'),
    ('PC002', 'B6', 'B', 6, 'VIP', 'SU_DUNG_DUOC'),
    ('PC003', 'A1', 'A', 1, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC003', 'A2', 'A', 2, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC003', 'A3', 'A', 3, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC003', 'A4', 'A', 4, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC003', 'A5', 'A', 5, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC003', 'A6', 'A', 6, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC003', 'B1', 'B', 1, 'VIP', 'SU_DUNG_DUOC'),
    ('PC003', 'B2', 'B', 2, 'VIP', 'SU_DUNG_DUOC'),
    ('PC003', 'B3', 'B', 3, 'VIP', 'SU_DUNG_DUOC'),
    ('PC003', 'B4', 'B', 4, 'VIP', 'SU_DUNG_DUOC'),
    ('PC003', 'B5', 'B', 5, 'VIP', 'SU_DUNG_DUOC'),
    ('PC003', 'B6', 'B', 6, 'VIP', 'SU_DUNG_DUOC'),
    ('PC004', 'A1', 'A', 1, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC004', 'A2', 'A', 2, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC004', 'A3', 'A', 3, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC004', 'A4', 'A', 4, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC004', 'A5', 'A', 5, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC004', 'A6', 'A', 6, 'THUONG', 'BAO_TRI'),
    ('PC004', 'B1', 'B', 1, 'VIP', 'SU_DUNG_DUOC'),
    ('PC004', 'B2', 'B', 2, 'VIP', 'SU_DUNG_DUOC'),
    ('PC004', 'B3', 'B', 3, 'VIP', 'SU_DUNG_DUOC'),
    ('PC004', 'B4', 'B', 4, 'VIP', 'SU_DUNG_DUOC'),
    ('PC004', 'B5', 'B', 5, 'VIP', 'SU_DUNG_DUOC'),
    ('PC004', 'B6', 'B', 6, 'VIP', 'SU_DUNG_DUOC');

-- Bảng Suất chiếu
INSERT INTO cinema.suat_chieu
    (ma_suat, thoi_diem_bat_dau, thoi_luong_ap_dung, dinh_dang, long_tieng, trang_thai, ma_phim, ma_phong) VALUES
    ('SC001', '2026-11-29 18:00+07', 181, '2D', NULL, 'DA_KET_THUC', 'PH001', 'PC001'),
    ('SC002', '2026-11-29 21:30+07', 113, '2D', NULL, 'DA_KET_THUC', 'PH002', 'PC001'),
    ('SC003', '2026-11-29 18:30+07', 113, '2D', NULL, 'DA_KET_THUC', 'PH002', 'PC002'),
    ('SC004', '2026-11-30 19:00+07', 181, '2D', NULL, 'DA_KET_THUC', 'PH001', 'PC003'),
    ('SC005', '2024-03-05 18:30+07', 131, '2D', NULL, 'DA_KET_THUC', 'PH006', 'PC003'),
    ('SC006', '2025-08-25 17:00+07', 124, '2D', NULL, 'DA_KET_THUC', 'PH003', 'PC001'),
    ('SC007', '2024-06-18 16:00+07', 96, '3D', 'Tiếng Việt', 'DA_KET_THUC', 'PH007', 'PC004'),
    ('SC008', '2026-12-13 19:00+07', 181, '2D', NULL, 'DA_LEN_LICH', 'PH001', 'PC001'),
    ('SC009', '2026-12-13 19:00+07', 113, '2D', NULL, 'DA_LEN_LICH', 'PH002', 'PC003'),
    ('SC010', '2025-02-18 20:00+07', 128, '2D', NULL, 'DA_KET_THUC', 'PH008', 'PC002');

-- Bảng Phụ đề
INSERT INTO cinema.phu_de
    (ma_suat, phu_de) VALUES
    ('SC007', 'Tiếng Việt'),
    ('SC010', 'Tiếng Việt');

-- Bảng Giá vé
INSERT INTO cinema.bang_gia
    (ma_gia, loai_ghe, dinh_dang, nhom_ngay, gio_tu, gio_den, hieu_luc_tu, hieu_luc_den, don_gia, ma_chi_nhanh) VALUES
    ('BG001', 'THUONG', '2D', 'NGAY_THUONG', '00:00', '23:59', '2023-01-01', '2027-12-31', 90000, 'CN001'),
    ('BG001CT', 'THUONG', '2D', 'CUOI_TUAN', '00:00', '23:59', '2023-01-01', '2027-12-31', 90000, 'CN001'),
    ('BG002', 'VIP', '2D', 'NGAY_THUONG', '00:00', '23:59', '2023-01-01', '2027-12-31', 120000, 'CN001'),
    ('BG002CT', 'VIP', '2D', 'CUOI_TUAN', '00:00', '23:59', '2023-01-01', '2027-12-31', 120000, 'CN001'),
    ('BG003', 'THUONG', '2D', 'NGAY_THUONG', '00:00', '23:59', '2023-01-01', '2027-12-31', 85000, 'CN002'),
    ('BG003CT', 'THUONG', '2D', 'CUOI_TUAN', '00:00', '23:59', '2023-01-01', '2027-12-31', 85000, 'CN002'),
    ('BG004', 'VIP', '2D', 'NGAY_THUONG', '00:00', '23:59', '2023-01-01', '2027-12-31', 110000, 'CN002'),
    ('BG004CT', 'VIP', '2D', 'CUOI_TUAN', '00:00', '23:59', '2023-01-01', '2027-12-31', 110000, 'CN002'),
    ('BG005', 'THUONG', '3D', 'NGAY_THUONG', '00:00', '23:59', '2023-01-01', '2027-12-31', 130000, 'CN003'),
    ('BG005CT', 'THUONG', '3D', 'CUOI_TUAN', '00:00', '23:59', '2023-01-01', '2027-12-31', 130000, 'CN003'),
    ('BG006', 'THUONG', '2D', 'NGAY_THUONG', '00:00', '23:59', '2023-01-01', '2027-12-31', 90000, 'CN003'),
    ('BG006CT', 'THUONG', '2D', 'CUOI_TUAN', '00:00', '23:59', '2023-01-01', '2027-12-31', 90000, 'CN003');

-- Bảng Khách hàng
INSERT INTO cinema.khach_hang
    (ma_tai_khoan, ngay_sinh, gioi_tinh) VALUES
    ('TK001', '2000-01-01', 'NAM'),
    ('TK002', '1999-02-02', 'NU'),
    ('TK003', '2001-03-03', 'NAM'),
    ('TK004', '2002-04-10', 'NAM'),
    ('TK005', '2000-07-15', 'NU'),
    ('TK006', '1998-09-20', 'NAM');

-- Bảng Địa chỉ liên hệ
INSERT INTO cinema.dia_chi_lien_he
    (ma_tai_khoan_khach_hang, so_nha_duong, phuong_xa, tinh_thanh) VALUES
    ('TK001', '12 Đường số 3', 'Bình Thạnh', 'TP. Hồ Chí Minh'),
    ('TK002', '8 Đường số 9', 'Tân Phú', 'TP. Hồ Chí Minh'),
    ('TK003', '21 Đường số 5', 'Thủ Đức', 'TP. Hồ Chí Minh');

-- Bảng Thẻ thành viên
INSERT INTO cinema.the_thanh_vien
    (ma_the, ngay_cap, trang_thai, ma_tai_khoan_khach_hang) VALUES
    ('THE001', '2026-10-01', 'HOAT_DONG', 'TK001'),
    ('THE002', '2026-10-02', 'HOAT_DONG', 'TK002'),
    ('THE003', '2026-10-03', 'HOAT_DONG', 'TK003'),
    ('THE004', '2026-10-04', 'HOAT_DONG', 'TK004');

-- Bảng Nhân viên
INSERT INTO cinema.nhan_vien
    (ma_tai_khoan, cccd, ngay_vao_lam, luong, vai_tro, ma_chi_nhanh, ma_quan_ly) VALUES
    ('TK101', '000000000101', '2024-02-01', 15000000, 'QUAN_LY', 'CN001', NULL),
    ('TK201', '000000000201', '2024-03-01', 16000000, 'QUAN_LY', 'CN002', NULL),
    ('TK301', '000000000301', '2024-04-01', 14500000, 'QUAN_LY', 'CN003', NULL);

-- Bảng Nhân viên
INSERT INTO cinema.nhan_vien
    (ma_tai_khoan, cccd, ngay_vao_lam, luong, vai_tro, ma_chi_nhanh, ma_quan_ly) VALUES
    ('TK102', '000000000102', '2025-05-01', 8500000, 'NHAN_VIEN_QUAY', 'CN001', 'TK101'),
    ('TK103', '000000000103', '2025-06-01', 8200000, 'NHAN_VIEN_SOAT_VE', 'CN001', 'TK101');

-- Bảng Ca trực
INSERT INTO cinema.ca_truc
    (ma_ca, bat_dau, ket_thuc, trang_thai, ma_chi_nhanh) VALUES
    ('CA001', '2026-11-29 16:00+07', '2026-11-29 20:00+07', 'DA_KET_THUC', 'CN001'),
    ('CA002', '2026-11-29 20:00+07', '2026-11-29 23:59+07', 'DA_KET_THUC', 'CN001'),
    ('CA003', '2026-11-30 16:00+07', '2026-11-30 23:00+07', 'DA_KET_THUC', 'CN002'),
    ('CA004', '2026-11-29 16:00+07', '2026-11-29 23:00+07', 'DA_KET_THUC', 'CN003');

-- Bảng Phân công
INSERT INTO cinema.phan_cong
    (ma_tai_khoan_nhan_vien, ma_ca, ma_vi_tri, thoi_diem_phan_cong) VALUES
    ('TK101', 'CA001', 'VT001', '2026-11-28 09:00+07'),
    ('TK102', 'CA001', 'VT002', '2026-11-28 09:00+07'),
    ('TK103', 'CA001', 'VT003', '2026-11-28 09:00+07'),
    ('TK102', 'CA002', 'VT004', '2026-11-28 09:00+07'),
    ('TK201', 'CA003', 'VT001', '2026-11-29 09:00+07'),
    ('TK301', 'CA004', 'VT001', '2026-11-28 09:00+07');

-- Bảng Chi nhánh bán sản phẩm
INSERT INTO cinema.chi_nhanh_ban_san_pham
    (ma_chi_nhanh, ma_san_pham, gia_ban, so_luong_ton, trang_thai_ban) VALUES
    ('CN001', 'SP001', 45000, 40, 'DANG_BAN'),
    ('CN001', 'SP002', 25000, 40, 'DANG_BAN'),
    ('CN001', 'SP003', 50000, 40, 'DANG_BAN'),
    ('CN001', 'SP004', 35000, 40, 'DANG_BAN'),
    ('CN001', 'SP005', 90000, 40, 'DANG_BAN'),
    ('CN001', 'SP006', 65000, 20, 'DANG_BAN'),
    ('CN002', 'SP001', 47000, 40, 'DANG_BAN'),
    ('CN002', 'SP002', 27000, 40, 'DANG_BAN'),
    ('CN002', 'SP003', 50000, 40, 'DANG_BAN'),
    ('CN002', 'SP004', 37000, 40, 'DANG_BAN'),
    ('CN002', 'SP005', 92000, 40, 'DANG_BAN'),
    ('CN003', 'SP001', 45000, 40, 'DANG_BAN'),
    ('CN003', 'SP002', 25000, 40, 'DANG_BAN'),
    ('CN003', 'SP003', 50000, 40, 'DANG_BAN'),
    ('CN003', 'SP004', 35000, 40, 'DANG_BAN');

-- Bảng Voucher
INSERT INTO cinema.voucher
    (ma_khuyen_mai, kieu_giam, gia_tri_giam, muc_giam_toi_da) VALUES
    ('KM001', 'PHAN_TRAM', 20, 50000),
    ('KM003', 'SO_TIEN', 20000, NULL);

-- Bảng Coupon
INSERT INTO cinema.coupon
    (ma_khuyen_mai, so_luong_qua_tang, ma_san_pham) VALUES
    ('KM002', 1, 'SP002');

-- Bảng Đơn hàng
INSERT INTO cinema.don_hang
    (ma_don, email, sdt, thoi_diem_tao, trang_thai, han_thanh_toan, kenh_dat, tien_giam_ap_dung, ma_tai_khoan_khach_hang, ma_suat, ma_nhan_vien_lap, ma_khuyen_mai, ma_chi_nhanh) VALUES
    ('DH001', 'an.nguyen@example.com', '0900000011', '2026-11-29 17:48+07', 'DA_XAC_NHAN', '2026-11-29 17:53+07:00', 'TAI_QUAY', 36000, 'TK001', 'SC001', 'TK102', 'KM001', 'CN001'),
    ('DH002', 'hoa.le@example.com', '0900000012', '2026-11-29 17:30+07', 'DA_XAC_NHAN', '2026-11-29 17:35+07:00', 'ONLINE', 0, 'TK002', NULL, NULL, NULL, 'CN001'),
    ('DH003', 'huy.tran@example.com', '0900000013', '2026-11-29 21:00+07', 'HET_HAN', '2026-11-29 21:05+07:00', 'ONLINE', 0, 'TK003', 'SC002', NULL, NULL, 'CN001'),
    ('DH004', 'bao.pham@example.com', '0900000014', '2026-11-29 17:20+07', 'HET_HAN', '2026-11-29 17:25+07:00', 'ONLINE', 0, 'TK004', 'SC001', NULL, NULL, 'CN001'),
    ('DH005', 'nhung.do@example.com', '0900000015', '2026-11-29 18:00+07', 'DA_XAC_NHAN', '2026-11-29 18:05+07:00', 'ONLINE', 0, 'TK005', 'SC003', NULL, NULL, 'CN001'),
    ('DH006', 'khanh.vo@example.com', '0900000016', '2026-11-30 18:20+07', 'DA_XAC_NHAN', '2026-11-30 18:25+07:00', 'ONLINE', 20000, 'TK006', 'SC004', NULL, 'KM003', 'CN002'),
    ('DH007', 'an.nguyen@example.com', '0900000011', '2024-03-05 17:30+07', 'DA_XAC_NHAN', '2024-03-05 17:35+07:00', 'TAI_QUAY', 0, 'TK001', 'SC005', 'TK201', NULL, 'CN002'),
    ('DH008', 'hoa.le@example.com', '0900000012', '2025-08-25 16:15+07', 'DA_HUY', '2025-08-25 16:20+07:00', 'ONLINE', 0, 'TK002', 'SC006', NULL, NULL, 'CN001'),
    ('DH009', 'huy.tran@example.com', '0900000013', '2024-06-18 15:15+07', 'DA_XAC_NHAN', '2024-06-18 15:20+07:00', 'ONLINE', 0, 'TK003', 'SC007', NULL, NULL, 'CN003'),
    ('DH010', 'bao.pham@example.com', '0900000014', '2025-02-18 19:00+07', 'DA_XAC_NHAN', '2025-02-18 19:05+07:00', 'ONLINE', 0, 'TK004', 'SC010', NULL, NULL, 'CN001'),
    ('DH011', 'nhung.do@example.com', '0900000015', '2026-12-05 18:30+07', 'CHO_THANH_TOAN', '2026-12-05 18:35+07:00', 'ONLINE', 0, 'TK005', 'SC008', NULL, NULL, 'CN001'),
    ('DH012', 'khanh.vo@example.com', '0900000016', '2026-12-05 18:30+07', 'CHO_THANH_TOAN', '2026-12-05 18:35+07:00', 'ONLINE', 0, 'TK006', 'SC009', NULL, NULL, 'CN002');

-- Bảng Đặt ghế
INSERT INTO cinema.dat_ghe
    (ma_don, so_thu_tu, thoi_diem_giu, han_giu, don_gia_ve, trang_thai, ma_phong, so_ghe, ma_gia, ma_suat) VALUES
    ('DH001', 1, '2026-11-29 17:48+07:00', '2026-11-29 17:53+07:00', 90000, 'DA_CHOT', 'PC001', 'A1', 'BG001CT', 'SC001'),
    ('DH001', 2, '2026-11-29 17:48+07:00', '2026-11-29 17:53+07:00', 90000, 'DA_CHOT', 'PC001', 'A2', 'BG001CT', 'SC001'),
    ('DH003', 1, '2026-11-29 21:00+07:00', '2026-11-29 21:05+07:00', 90000, 'DA_GIAI_PHONG', 'PC001', 'A1', 'BG001CT', 'SC002'),
    ('DH004', 1, '2026-11-29 17:20+07:00', '2026-11-29 17:25+07:00', 90000, 'DA_GIAI_PHONG', 'PC001', 'A1', 'BG001CT', 'SC001'),
    ('DH005', 1, '2026-11-29 18:00+07:00', '2026-11-29 18:05+07:00', 90000, 'DA_CHOT', 'PC002', 'A1', 'BG001CT', 'SC003'),
    ('DH006', 1, '2026-11-30 18:20+07:00', '2026-11-30 18:25+07:00', 85000, 'DA_CHOT', 'PC003', 'A1', 'BG003', 'SC004'),
    ('DH006', 2, '2026-11-30 18:20+07:00', '2026-11-30 18:25+07:00', 85000, 'DA_CHOT', 'PC003', 'A2', 'BG003', 'SC004'),
    ('DH007', 1, '2024-03-05 17:30+07:00', '2024-03-05 17:35+07:00', 85000, 'DA_CHOT', 'PC003', 'A1', 'BG003', 'SC005'),
    ('DH008', 1, '2025-08-25 16:15+07:00', '2025-08-25 16:20+07:00', 120000, 'DA_GIAI_PHONG', 'PC001', 'B1', 'BG002', 'SC006'),
    ('DH009', 1, '2024-06-18 15:15+07:00', '2024-06-18 15:20+07:00', 130000, 'DA_CHOT', 'PC004', 'A1', 'BG005', 'SC007'),
    ('DH010', 1, '2025-02-18 19:00+07:00', '2025-02-18 19:05+07:00', 90000, 'DA_CHOT', 'PC002', 'A2', 'BG001', 'SC010'),
    ('DH011', 1, '2026-12-05 18:30+07:00', '2026-12-05 18:35+07:00', 120000, 'DANG_GIU', 'PC001', 'B1', 'BG002CT', 'SC008'),
    ('DH012', 1, '2026-12-05 18:30+07:00', '2026-12-05 18:35+07:00', 110000, 'DANG_GIU', 'PC003', 'B1', 'BG004CT', 'SC009');

-- Bảng Gồm sản phẩm
INSERT INTO cinema.gom_san_pham
    (ma_don, ma_san_pham, so_luong, don_gia_tai_dat) VALUES
    ('DH001', 'SP001', 1, 45000),
    ('DH002', 'SP003', 1, 50000),
    ('DH003', 'SP002', 2, 25000),
    ('DH005', 'SP004', 1, 35000),
    ('DH006', 'SP005', 1, 90000),
    ('DH008', 'SP002', 1, 25000),
    ('DH011', 'SP001', 1, 45000),
    ('DH012', 'SP004', 1, 37000);

-- Bảng Vé
INSERT INTO cinema.ve
    (ma_ve, ma_qr, thoi_diem_phat_hanh, trang_thai, thoi_diem_soat, ma_don, so_thu_tu, ma_nhan_vien_soat_ve) VALUES
    ('VE001', 'QR-DH001-01', '2026-11-29 17:52+07', 'DA_SU_DUNG', '2026-11-29 17:58+07', 'DH001', 1, 'TK103'),
    ('VE002', 'QR-DH001-02', '2026-11-29 17:52+07', 'DA_SU_DUNG', '2026-11-29 17:59+07', 'DH001', 2, 'TK103'),
    ('VE003', 'QR-DH005-01', '2026-11-29 18:10+07', 'DA_SU_DUNG', '2026-11-29 18:25+07', 'DH005', 1, NULL),
    ('VE004', 'QR-DH006-01', '2026-11-30 18:30+07', 'CHUA_SU_DUNG', NULL, 'DH006', 1, NULL),
    ('VE005', 'QR-DH006-02', '2026-11-30 18:30+07', 'CHUA_SU_DUNG', NULL, 'DH006', 2, NULL),
    ('VE006', 'QR-DH007-01', '2024-03-05 17:40+07', 'DA_SU_DUNG', '2024-03-05 18:25+07', 'DH007', 1, NULL),
    ('VE007', 'QR-DH008-01', '2025-08-25 16:20+07', 'DA_HUY', '2025-08-25 16:55+07', 'DH008', 1, NULL),
    ('VE008', 'QR-DH009-01', '2024-06-18 15:25+07', 'DA_SU_DUNG', '2024-06-18 15:55+07', 'DH009', 1, NULL),
    ('VE009', 'QR-DH010-01', '2025-02-18 19:10+07', 'DA_SU_DUNG', '2025-02-18 19:55+07', 'DH010', 1, NULL);

-- Bảng Thanh toán
INSERT INTO cinema.thanh_toan
    (ma_thanh_toan, phuong_thuc, so_tien, thoi_diem_tao, thoi_diem_xac_nhan, ma_giao_dich_ngoai, trang_thai, so_tien_hoan, thoi_diem_hoan, ma_don) VALUES
    ('TT001', 'THE', 189000, '2026-11-29 17:49+07', NULL, NULL, 'THAT_BAI', NULL, NULL, 'DH001'),
    ('TT002', 'THE', 189000, '2026-11-29 17:50+07', '2026-11-29 17:51+07', 'GD-DEMO-002', 'THANH_CONG', NULL, NULL, 'DH001'),
    ('TT003', 'VI_DIEN_TU', 50000, '2026-11-29 17:31+07', '2026-11-29 17:32+07', 'GD-DEMO-003', 'THANH_CONG', NULL, NULL, 'DH002'),
    ('TT004', 'THE', 140000, '2026-11-29 21:02+07', NULL, NULL, 'THAT_BAI', NULL, NULL, 'DH003'),
    ('TT005', 'THE', 90000, '2026-11-29 17:22+07', NULL, NULL, 'THAT_BAI', NULL, NULL, 'DH004'),
    ('TT006', 'VI_DIEN_TU', 125000, '2026-11-29 18:02+07:00', '2026-11-29 18:03+07:00', 'GD-DEMO-006', 'THANH_CONG', NULL, NULL, 'DH005'),
    ('TT007', 'VI_DIEN_TU', 240000, '2026-11-30 18:22+07:00', '2026-11-30 18:23+07:00', 'GD-DEMO-007', 'THANH_CONG', NULL, NULL, 'DH006'),
    ('TT008', 'TIEN_MAT', 85000, '2024-03-05 17:32+07:00', '2024-03-05 17:33+07:00', 'GD-DEMO-008', 'THANH_CONG', NULL, NULL, 'DH007'),
    ('TT009', 'VI_DIEN_TU', 145000, '2025-08-25 16:18+07', '2025-08-25 16:19+07', 'GD-DEMO-009', 'DA_HOAN_TIEN', 145000, '2025-08-30 11:00+07', 'DH008'),
    ('TT010', 'THE', 130000, '2024-06-18 15:17+07:00', '2024-06-18 15:18+07:00', 'GD-DEMO-010', 'THANH_CONG', NULL, NULL, 'DH009'),
    ('TT011', 'THE', 90000, '2025-02-18 19:02+07:00', '2025-02-18 19:03+07:00', 'GD-DEMO-011', 'THANH_CONG', NULL, NULL, 'DH010');

-- Bảng Đánh giá
INSERT INTO cinema.danh_gia
    (ma_danh_gia, diem, noi_dung, thoi_diem_gui, ma_tai_khoan_khach_hang, ma_phim) VALUES
    ('DG001', 5, 'Hài hước, nhiều tình huống thú vị.', '2026-11-30 10:00+07', 'TK001', 'PH001'),
    ('DG002', 4, 'Phim giàu cảm xúc về tình cảm gia đình.', '2026-11-30 12:00+07', 'TK005', 'PH002'),
    ('DG003', 5, 'Câu chuyện đầy cảm xúc.', '2024-03-06 11:00+07', 'TK001', 'PH006'),
    ('DG004', 4, 'Hình ảnh hoạt hình đẹp và giàu ý nghĩa.', '2024-06-19 10:00+07', 'TK003', 'PH007');

-- Bảng Áp dụng phim
INSERT INTO cinema.ap_dung_phim
    (ma_khuyen_mai, ma_phim) VALUES
    ('KM001', 'PH001'),
    ('KM001', 'PH002'),
    ('KM003', 'PH001'),
    ('KM003', 'PH002');

-- Bảng Áp dụng chi nhánh
INSERT INTO cinema.ap_dung_chi_nhanh
    (ma_khuyen_mai, ma_chi_nhanh) VALUES
    ('KM001', 'CN001'),
    ('KM002', 'CN001'),
    ('KM003', 'CN002'),
    ('KM003', 'CN003');

-- Bảng Lịch sử điểm
INSERT INTO cinema.lich_su_diem
    (ma_giao_dich_diem, loai_giao_dich, so_diem_thay_doi, thoi_diem, ma_the, ma_don) VALUES
    ('LS001', 'TICH_DIEM', 18, '2026-11-29 17:51+07', 'THE001', 'DH001'),
    ('LS002', 'TICH_DIEM', 5, '2026-11-29 17:32+07', 'THE002', 'DH002');

COMMIT;
