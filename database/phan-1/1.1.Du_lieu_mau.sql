-- Seed hợp nhất: chạy một lần sau 01_tao_bang_v8.sql, trước 09 và 10.
-- Các ca ngày 11/2026 dùng đồng hồ kiểm thử cố định trong 05.
BEGIN;
SET search_path TO cinema, public;
SET TIME ZONE 'Asia/Ho_Chi_Minh';

INSERT INTO phim
    (ma_phim, ten_phim, tom_tat, thoi_luong_phut, ngay_khoi_chieu,
     ngay_bat_dau_duoc_chieu, ngay_ket_thuc_duoc_chieu, ngon_ngu_goc,
     tuoi_toi_thieu, trang_thai)
VALUES
    ('PH001', 'Hành trình bình minh', 'Phim phiêu lưu giả định.', 120,
     '2026-10-01', '2026-10-01', '2026-12-31', 'Tiếng Việt', 13, 'DANG_CHIEU'),
    ('PH002', 'Thành phố tương lai', 'Phim khoa học viễn tưởng giả định.', 105,
     '2026-10-01', '2026-10-01', '2026-12-31', 'Tiếng Anh', 16, 'DANG_CHIEU'),
    ('PH003', 'Ngày vui của chúng mình', 'Phim gia đình giả định.', 100,
     '2026-10-01', '2026-10-01', '2026-12-31', 'Tiếng Việt', 0, 'DANG_CHIEU');

INSERT INTO the_loai (ma_the_loai, ten_the_loai) VALUES
    ('TL001', 'Phiêu lưu'), ('TL002', 'Khoa học viễn tưởng'), ('TL003', 'Gia đình');

INSERT INTO chi_nhanh
    (ma_chi_nhanh, ten_chi_nhanh, so_nha_duong, phuong_xa, tinh_thanh, sdt, trang_thai)
VALUES
    ('CN001', 'Rạp Minh Họa 1', '10 Đường Minh Họa', 'Phường A',
     'TP. Hồ Chí Minh', '0900000001', 'HOAT_DONG'),
    ('CN002', 'Rạp Minh Họa 2', '20 Đường Minh Họa', 'Phường B',
     'TP. Hồ Chí Minh', '0900000002', 'HOAT_DONG');

INSERT INTO tai_khoan
    (ma_tai_khoan, ho, ten, mat_khau_bam, email, trang_thai, sdt, thoi_diem_tao)
VALUES
    ('TK001', 'Nguyễn Văn', 'An', 'DEMO_HASH_KH001', 'an@example.com',
     'HOAT_DONG', '0900000011', '2026-10-01 08:00+07'),
    ('TK002', 'Trần Thị', 'Bình', 'DEMO_HASH_KH002', 'binh@example.com',
     'HOAT_DONG', '0900000012', '2026-10-01 08:00+07'),
    ('TK003', 'Lê Minh', 'Chi', 'DEMO_HASH_KH003', 'chi@example.com',
     'HOAT_DONG', '0900000013', '2026-10-01 08:00+07'),
    ('TK101', 'Phạm Văn', 'Dũng', 'DEMO_HASH_NV101', 'dung@example.com',
     'HOAT_DONG', '0900000021', '2026-10-01 08:00+07'),
    ('TK102', 'Võ Thị', 'Hà', 'DEMO_HASH_NV102', 'ha@example.com',
     'HOAT_DONG', '0900000022', '2026-10-01 08:00+07'),
    ('TK103', 'Đặng Minh', 'Khang', 'DEMO_HASH_NV103', 'khang@example.com',
     'HOAT_DONG', '0900000023', '2026-10-01 08:00+07'),
    ('TK201', 'Bùi Thị', 'Lan', 'DEMO_HASH_NV201', 'lan@example.com',
     'HOAT_DONG', '0900000031', '2026-10-01 08:00+07');

INSERT INTO vi_tri_cong_viec (ma_vi_tri, ten_vi_tri, mo_ta) VALUES
    ('VT001', 'Quản lý ca', 'Điều phối nhân viên và hoạt động ca.'),
    ('VT002', 'Bán hàng tại quầy', 'Lập đơn và hỗ trợ thanh toán.'),
    ('VT003', 'Soát vé', 'Kiểm tra vé và độ tuổi tại cổng.');

INSERT INTO san_pham (ma_san_pham, ten_san_pham, loai_san_pham, mo_ta, trang_thai) VALUES
    ('SP001', 'Bắp rang nhỏ', 'BAP_RANG', 'Một phần bắp rang nhỏ.', 'DANG_BAN'),
    ('SP002', 'Nước uống nhỏ', 'NUOC_UONG', 'Một ly nước nhỏ.', 'DANG_BAN'),
    ('SP003', 'Combo một người', 'COMBO', 'Combo bán như một sản phẩm độc lập.', 'DANG_BAN'),
    ('SP004', 'Móc khóa phim', 'MERCHANDISE', 'Sản phẩm lưu niệm minh họa.', 'DANG_BAN');

INSERT INTO khuyen_mai
    (ma_khuyen_mai, ma_nhap, ten, mo_ta, bat_dau, ket_thuc,
     gia_tri_don_toi_thieu, gioi_han_luot_dung, trang_thai)
VALUES
    ('KM001', 'GIAM10', 'Giảm 10 phần trăm', 'Voucher giả định.',
     '2026-10-01 00:00+07', '2026-12-01 00:00+07', 100000, 100, 'HOAT_DONG'),
    ('KM002', 'TANGNUOC', 'Tặng một nước nhỏ', 'Coupon giả định.',
     '2026-10-01 00:00+07', '2026-12-01 00:00+07', 50000, 100, 'HOAT_DONG');

INSERT INTO dao_dien (ma_phim, dao_dien) VALUES
    ('PH001', 'Nguyễn Hải'), ('PH001', 'Trần Minh'),
    ('PH002', 'Alex Demo'), ('PH003', 'Lê Phương');

INSERT INTO dien_vien (ma_phim, ho_ten, vai_dien) VALUES
    ('PH001', 'Diễn viên A', 'Nhân vật An'),
    ('PH001', 'Diễn viên B', 'Nhân vật Bình'),
    ('PH002', 'Diễn viên C', 'Nhà khoa học'),
    ('PH003', 'Diễn viên D', 'Người cha');

INSERT INTO thuoc_the_loai (ma_phim, ma_the_loai) VALUES
    ('PH001', 'TL001'), ('PH001', 'TL003'),
    ('PH002', 'TL002'), ('PH003', 'TL003');

INSERT INTO phong_chieu
    (ma_phong, ten_phong, suc_chua_thiet_ke, trang_thai, ma_chi_nhanh)
VALUES
    ('PC001', 'Phòng 1', 3, 'HOAT_DONG', 'CN001'),
    ('PC002', 'Phòng 1', 3, 'HOAT_DONG', 'CN002');

INSERT INTO dinh_dang_ho_tro (ma_phong, dinh_dang_ho_tro) VALUES
    ('PC001', '2D'), ('PC002', '2D'), ('PC002', '3D');

INSERT INTO ghe
    (ma_phong, so_ghe, hang_ghe, vi_tri_trong_hang, loai_ghe, tinh_trang_vat_ly)
VALUES
    ('PC001', 'A1', 'A', 1, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A2', 'A', 2, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC001', 'A3', 'A', 3, 'THUONG', 'BAO_TRI'),
    ('PC002', 'A1', 'A', 1, 'THUONG', 'SU_DUNG_DUOC'),
    ('PC002', 'A2', 'A', 2, 'VIP', 'SU_DUNG_DUOC'),
    ('PC002', 'A3', 'A', 3, 'DOI', 'SU_DUNG_DUOC');

INSERT INTO phim_dinh_dang VALUES
    ('PH001','2D'), ('PH001','3D'), ('PH002','2D'), ('PH002','3D'), ('PH003','2D');

INSERT INTO suat_chieu
    (ma_suat, thoi_diem_bat_dau, thoi_luong_ap_dung, dinh_dang,
     long_tieng, trang_thai, ma_phim, ma_phong)
VALUES
    ('SC001', '2026-11-02 18:00+07', 120, '2D', NULL,
     'DA_KET_THUC', 'PH001', 'PC001'),
    ('SC002', '2026-11-02 20:15+07', 100, '2D', NULL,
     'DA_KET_THUC', 'PH003', 'PC001'),
    ('SC003', '2026-11-02 18:30+07', 105, '2D', NULL,
     'DA_KET_THUC', 'PH002', 'PC002'),
    ('SC008', '2026-12-05 18:00+07', 105, '3D', NULL,
     'DA_KET_THUC', 'PH002', 'PC002');

INSERT INTO bang_gia
    (ma_gia, loai_ghe, dinh_dang, nhom_ngay, gio_tu, gio_den,
     hieu_luc_tu, hieu_luc_den, don_gia, ma_chi_nhanh)
VALUES
    ('BG001', 'THUONG', '2D', 'NGAY_THUONG', '09:00', '23:59',
     '2026-10-01', '2026-12-31', 90000, 'CN001'),
    ('BG002', 'THUONG', '2D', 'NGAY_THUONG', '09:00', '23:59',
     '2026-10-01', '2026-12-31', 85000, 'CN002'),
    ('BG004', 'VIP', '3D', 'CUOI_TUAN', '09:00', '24:00',
     '2026-10-01', '2026-12-31', 120000, 'CN002'),
    ('BG005', 'DOI', '3D', 'CUOI_TUAN', '09:00', '24:00',
     '2026-10-01', '2026-12-31', 170000, 'CN002'),
    ('BG006', 'THUONG', '3D', 'CUOI_TUAN', '09:00', '24:00',
     '2026-10-01', '2026-12-31', 105000, 'CN002');

INSERT INTO khach_hang (ma_tai_khoan, ngay_sinh, gioi_tinh) VALUES
    ('TK001', '2000-01-15', 'NAM'),
    ('TK002', '2001-03-20', 'NU'),
    ('TK003', NULL, NULL);

INSERT INTO dia_chi_lien_he
    (ma_tai_khoan_khach_hang, so_nha_duong, phuong_xa, tinh_thanh)
VALUES
    ('TK001', '1 Đường Mẫu', 'Phường A', 'TP. Hồ Chí Minh'),
    ('TK001', '2 Đường Mẫu', 'Phường B', 'TP. Hồ Chí Minh'),
    ('TK002', '3 Đường Mẫu', 'Phường A', 'TP. Hồ Chí Minh');

INSERT INTO the_thanh_vien
    (ma_the, ngay_cap, trang_thai, ma_tai_khoan_khach_hang)
VALUES
    ('THE001', '2026-10-01', 'HOAT_DONG', 'TK001'),
    ('THE002', '2026-10-01', 'HOAT_DONG', 'TK002');

-- Người quản lý được thêm trước cấp dưới do có FK tự tham chiếu.
INSERT INTO nhan_vien
    (ma_tai_khoan, cccd, ngay_vao_lam, luong, vai_tro, ma_chi_nhanh, ma_quan_ly)
VALUES
    ('TK101', '000000000101', '2026-01-01', 15000000, 'QUAN_LY', 'CN001', NULL),
    ('TK201', '000000000201', '2026-01-01', 15000000, 'QUAN_LY', 'CN002', NULL);

INSERT INTO nhan_vien
    (ma_tai_khoan, cccd, ngay_vao_lam, luong, vai_tro, ma_chi_nhanh, ma_quan_ly)
VALUES
    ('TK102', '000000000102', '2026-02-01', 8000000, 'NHAN_VIEN_QUAY', 'CN001', 'TK101'),
    ('TK103', '000000000103', '2026-02-01', 8000000, 'NHAN_VIEN_SOAT_VE', 'CN001', 'TK101');

INSERT INTO ca_truc (ma_ca, bat_dau, ket_thuc, trang_thai, ma_chi_nhanh) VALUES
    ('CA001', '2026-11-02 16:00+07', '2026-11-02 20:00+07', 'DA_KET_THUC', 'CN001'),
    ('CA002', '2026-11-02 20:00+07', '2026-11-02 23:00+07', 'DA_KET_THUC', 'CN001'),
    ('CA003', '2026-11-02 16:00+07', '2026-11-02 23:00+07', 'DA_KET_THUC', 'CN002'),
    ('CA004', '2026-12-05 16:00+07', '2026-12-05 23:00+07', 'DA_KET_THUC', 'CN002');

INSERT INTO phan_cong
    (ma_tai_khoan_nhan_vien, ma_ca, ma_vi_tri, thoi_diem_phan_cong)
VALUES
    ('TK101', 'CA001', 'VT001', '2026-11-01 08:00+07'),
    ('TK102', 'CA001', 'VT002', '2026-11-01 08:00+07'),
    ('TK103', 'CA001', 'VT003', '2026-11-01 08:00+07'),
    ('TK102', 'CA002', 'VT002', '2026-11-01 08:00+07'),
    ('TK201', 'CA003', 'VT001', '2026-11-01 08:00+07'),
    ('TK201', 'CA004', 'VT003', '2026-12-04 08:00+07');

-- Tồn kho dưới đây là số dư mẫu sau các giao dịch đã xác nhận.
INSERT INTO chi_nhanh_ban_san_pham
    (ma_chi_nhanh, ma_san_pham, gia_ban, so_luong_ton, trang_thai_ban)
VALUES
    ('CN001', 'SP001', 30000, 99, 'DANG_BAN'),
    ('CN001', 'SP002', 25000, 100, 'DANG_BAN'),
    ('CN001', 'SP003', 50000, 100, 'DANG_BAN'),
    ('CN001', 'SP004', 80000, 30, 'DANG_BAN'),
    ('CN002', 'SP001', 32000, 100, 'DANG_BAN'),
    ('CN002', 'SP002', 26000, 99, 'DANG_BAN'),
    ('CN002', 'SP003', 50000, 99, 'DANG_BAN');

INSERT INTO voucher (ma_khuyen_mai, kieu_giam, gia_tri_giam, muc_giam_toi_da) VALUES
    ('KM001', 'PHAN_TRAM', 10, 50000);
INSERT INTO coupon (ma_khuyen_mai, so_luong_qua_tang, ma_san_pham) VALUES
    ('KM002', 1, 'SP002');

INSERT INTO don_hang
    (ma_don, email, sdt, thoi_diem_tao, trang_thai, han_thanh_toan,
     kenh_dat, tien_giam_ap_dung, ma_tai_khoan_khach_hang, ma_suat,
     ma_nhan_vien_lap, ma_khuyen_mai, ma_chi_nhanh)
VALUES
    ('DH001', 'an@example.com', '0900000011', '2026-11-02 17:50+07',
     'DA_XAC_NHAN', '2026-11-02 17:55+07', 'TAI_QUAY', 21000,
     'TK001', 'SC001', 'TK102', 'KM001', 'CN001'),
    ('DH002', 'binh@example.com', '0900000012', '2026-11-02 16:00+07',
     'DA_XAC_NHAN', '2026-11-02 16:05+07', 'ONLINE', 0,
     'TK002', NULL, NULL, 'KM002', 'CN002'),
    ('DH003', 'chi@example.com', '0900000013', '2026-11-02 19:50+07',
     'HET_HAN', '2026-11-02 19:55+07', 'ONLINE', 0,
     'TK003', 'SC002', NULL, NULL, 'CN001'),
    ('DH004', 'an@example.com', '0900000011', '2026-11-02 17:35+07',
     'HET_HAN', '2026-11-02 17:40+07', 'ONLINE', 0,
     'TK001', 'SC001', NULL, NULL, 'CN001'),
    ('DH005', 'chi@example.com', '0900000013', '2026-12-05 17:45+07',
     'DA_XAC_NHAN', '2026-12-05 17:50+07', 'ONLINE', 0,
     'TK003', 'SC008', NULL, NULL, 'CN002'),
    ('DH006', 'binh@example.com', '0900000012', '2026-11-08 16:00+07',
     'DA_HUY', '2026-11-08 16:05+07', 'ONLINE', 0,
     'TK002', NULL, NULL, NULL, 'CN002');

INSERT INTO dat_ghe
    (ma_don, so_dong, thoi_diem_giu, han_giu, don_gia_ve, trang_thai,
     ma_phong, so_ghe, ma_gia, ma_suat)
VALUES
    ('DH001', 1, '2026-11-02 17:50+07', '2026-11-02 17:55+07',
     90000, 'DA_CHOT', 'PC001', 'A1', 'BG001', 'SC001'),
    ('DH001', 2, '2026-11-02 17:50+07', '2026-11-02 17:55+07',
     90000, 'DA_CHOT', 'PC001', 'A2', 'BG001', 'SC001'),
    ('DH003', 1, '2026-11-02 19:50+07', '2026-11-02 19:55+07',
     90000, 'DA_GIAI_PHONG', 'PC001', 'A1', 'BG001', 'SC002'),
    ('DH004', 1, '2026-11-02 17:35+07', '2026-11-02 17:40+07',
     90000, 'DA_GIAI_PHONG', 'PC001', 'A1', 'BG001', 'SC001'),
    ('DH005', 1, '2026-12-05 17:45+07', '2026-12-05 17:50+07',
     120000, 'DA_CHOT', 'PC002', 'A2', 'BG004', 'SC008'),
    ('DH005', 2, '2026-12-05 17:45+07', '2026-12-05 17:50+07',
     170000, 'DA_CHOT', 'PC002', 'A3', 'BG005', 'SC008');

INSERT INTO gom_san_pham (ma_don, ma_san_pham, so_luong, don_gia_tai_dat) VALUES
    ('DH001', 'SP001', 1, 30000),
    ('DH002', 'SP003', 1, 50000),
    ('DH003', 'SP002', 2, 25000),
    ('DH006', 'SP003', 1, 50000);

INSERT INTO ve
    (ma_ve, ma_qr, thoi_diem_phat_hanh, trang_thai, thoi_diem_soat,
     ma_don, so_dong, ma_nhan_vien_soat_ve)
VALUES
    ('VE001', 'QR-DEMO-DH001-1', '2026-11-02 17:52:01+07',
     'DA_SU_DUNG', '2026-11-02 17:58+07', 'DH001', 1, 'TK103'),
    ('VE002', 'QR-DEMO-DH001-2', '2026-11-02 17:52:01+07',
     'CHUA_SU_DUNG', NULL, 'DH001', 2, NULL),
    ('VE003', 'QR-DEMO-DH005-1', '2026-12-05 17:47:01+07',
     'DA_SU_DUNG', '2026-12-05 17:57+07', 'DH005', 1, 'TK201'),
    ('VE004', 'QR-DEMO-DH005-2', '2026-12-05 17:47:01+07',
     'CHUA_SU_DUNG', NULL, 'DH005', 2, NULL);

INSERT INTO thanh_toan
    (ma_thanh_toan, phuong_thuc, so_tien, thoi_diem_tao, thoi_diem_xac_nhan,
     ma_giao_dich_ngoai, trang_thai, so_tien_hoan, thoi_diem_hoan, ma_don)
VALUES
    ('TT001', 'THE', 189000, '2026-11-02 17:50:30+07',
     NULL, NULL, 'THAT_BAI', NULL, NULL, 'DH001'),
    ('TT002', 'THE', 189000, '2026-11-02 17:51+07',
     '2026-11-02 17:52+07', 'GD-DEMO-001', 'THANH_CONG', NULL, NULL, 'DH001'),
    ('TT003', 'VI_DIEN_TU', 50000, '2026-11-02 16:01+07',
     '2026-11-02 16:02+07', 'GD-DEMO-002', 'THANH_CONG', NULL, NULL, 'DH002'),
    ('TT004', 'THE', 140000, '2026-11-02 19:51+07',
     NULL, NULL, 'THAT_BAI', NULL, NULL, 'DH003'),
    ('TT005', 'THE', 90000, '2026-11-02 17:38+07',
     NULL, NULL, 'THAT_BAI', NULL, NULL, 'DH004'),
    ('TT006', 'THE', 290000, '2026-12-05 17:46+07',
     '2026-12-05 17:47+07', 'GD-DEMO-005', 'THANH_CONG', NULL, NULL, 'DH005'),
    ('TT007', 'VI_DIEN_TU', 50000, '2026-11-08 16:01+07',
     '2026-11-08 16:02+07', 'GD-DEMO-006', 'DA_HOAN_TIEN', 50000, '2026-11-08 16:10+07', 'DH006');

INSERT INTO danh_gia
    (ma_danh_gia, diem, noi_dung, thoi_diem_gui, ma_tai_khoan_khach_hang, ma_phim)
VALUES
    ('DG001', 5, 'Nội dung đánh giá minh họa sau khi vé được sử dụng.',
     '2026-11-02 20:05+07', 'TK001', 'PH001'),
    ('DG002', 4, 'Hiệu ứng 3D rõ; đã soát vé VE003.',
     '2026-12-05 20:00+07', 'TK003', 'PH002');

-- Bộ ca kiểm thử phạm vi khuyến mãi.

INSERT INTO cinema.chi_nhanh (ma_chi_nhanh,ten_chi_nhanh,tinh_thanh,trang_thai)
VALUES ('CN003','Rạp Minh Họa 3 - chi nhánh mới','TP. Hồ Chí Minh','HOAT_DONG');
INSERT INTO cinema.phong_chieu VALUES ('PC003','Phòng 1',2,'HOAT_DONG','CN003');
INSERT INTO cinema.dinh_dang_ho_tro VALUES ('PC003','2D');
INSERT INTO cinema.ghe VALUES
 ('PC003','A1','A',1,'THUONG','SU_DUNG_DUOC'), ('PC003','A2','A',2,'THUONG','SU_DUNG_DUOC');
INSERT INTO cinema.bang_gia
 (ma_gia,loai_ghe,dinh_dang,nhom_ngay,gio_tu,gio_den,hieu_luc_tu,hieu_luc_den,don_gia,ma_chi_nhanh)
VALUES ('BG003','THUONG','2D','NGAY_THUONG','09:00','23:59','2026-11-09','2026-12-31',90000,'CN003');
INSERT INTO cinema.chi_nhanh_ban_san_pham
 (ma_chi_nhanh,ma_san_pham,gia_ban,so_luong_ton,trang_thai_ban)
VALUES ('CN003','SP001',30000,80,'DANG_BAN');

INSERT INTO cinema.suat_chieu
 (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong,long_tieng)
VALUES
 ('SC004','2026-11-09 18:00+07',120,'2D','DA_LEN_LICH','PH001','PC001',NULL),
 ('SC005','2026-11-09 20:15+07',105,'2D','DA_LEN_LICH','PH002','PC001','Tiếng Việt'),
 ('SC006','2026-11-09 18:00+07',120,'2D','DA_LEN_LICH','PH001','PC003',NULL),
 ('SC007','2026-11-10 18:00+07',100,'2D','DA_LEN_LICH','PH003','PC001',NULL);

INSERT INTO cinema.suat_chieu_phu_de VALUES
 ('SC003','Tiếng Việt'), ('SC005','Tiếng Việt'), ('SC005','Tiếng Anh'), ('SC008','Tiếng Việt');

INSERT INTO cinema.khuyen_mai
 (ma_khuyen_mai,ma_nhap,ten,bat_dau,ket_thuc,gia_tri_don_toi_thieu,gioi_han_luot_dung,trang_thai)
VALUES
 ('KM003','HETLUOT','Mã không còn lượt','2026-11-01 00:00+07','2026-12-01 00:00+07',0,0,'HOAT_DONG'),
 ('KM004','MAHETHAN','Mã hết thời gian','2026-10-01 00:00+07','2026-11-01 00:00+07',0,10,'HOAT_DONG'),
 ('KM005','DON300K','Mã dành cho đơn từ 300.000','2026-11-01 00:00+07','2026-12-01 00:00+07',300000,10,'HOAT_DONG'),
 ('KM006','QUAHET','Coupon yêu cầu nhiều quà hơn tồn','2026-11-01 00:00+07','2026-12-01 00:00+07',0,10,'HOAT_DONG'),
 ('KM007','CHUACAUHINH','Mã chưa chọn chi nhánh','2026-11-01 00:00+07','2026-12-01 00:00+07',0,NULL,'HOAT_DONG');
INSERT INTO cinema.voucher VALUES
 ('KM003','SO_TIEN',10000,NULL), ('KM004','SO_TIEN',10000,NULL),
 ('KM005','SO_TIEN',10000,NULL), ('KM007','SO_TIEN',10000,NULL);
INSERT INTO cinema.coupon VALUES ('KM006',1000,'SP002');
INSERT INTO cinema.khuyen_mai_ap_dung_phim VALUES ('KM001','PH001'), ('KM005','PH001');
INSERT INTO cinema.khuyen_mai_ap_dung_chi_nhanh VALUES
 ('KM001','CN001'), ('KM002','CN002'), ('KM003','CN001'), ('KM004','CN001'),
 ('KM005','CN001'), ('KM006','CN002');

INSERT INTO cinema.don_hang
 (ma_don,email,sdt,thoi_diem_tao,han_thanh_toan,kenh_dat,trang_thai,tien_giam_ap_dung,ma_tai_khoan_khach_hang,ma_suat,ma_chi_nhanh)
VALUES
 ('DHV801','an@example.com','0900000011','2026-11-09 16:00+07','2026-11-09 16:05+07','ONLINE','CHO_THANH_TOAN',0,'TK001','SC004','CN001'),
 ('DHV802','binh@example.com','0900000012','2026-11-09 16:00+07','2026-11-09 16:05+07','ONLINE','CHO_THANH_TOAN',0,'TK002','SC005','CN001'),
 ('DHV803','an@example.com','0900000011','2026-11-09 16:00+07','2026-11-09 16:05+07','ONLINE','CHO_THANH_TOAN',0,'TK001','SC006','CN003'),
 ('DHV804','binh@example.com','0900000012','2026-11-09 16:00+07','2026-11-09 16:05+07','ONLINE','CHO_THANH_TOAN',0,'TK002',NULL,'CN002'),
 ('DHV805','an@example.com','0900000011','2026-11-09 16:00+07','2026-11-09 16:05+07','ONLINE','CHO_THANH_TOAN',0,'TK001',NULL,'CN001');

INSERT INTO cinema.dat_ghe
 (ma_don,so_dong,thoi_diem_giu,han_giu,don_gia_ve,trang_thai,ma_phong,so_ghe,ma_gia,ma_suat)
VALUES
 ('DHV801',1,'2026-11-09 16:00+07','2026-11-09 16:05+07',90000,'DANG_GIU','PC001','A1','BG001','SC004'),
 ('DHV802',1,'2026-11-09 16:00+07','2026-11-09 16:05+07',90000,'DANG_GIU','PC001','A1','BG001','SC005'),
 ('DHV803',1,'2026-11-09 16:00+07','2026-11-09 16:05+07',90000,'DANG_GIU','PC003','A1','BG003','SC006');
INSERT INTO cinema.gom_san_pham VALUES
 ('DHV801','SP001',1,30000), ('DHV802','SP001',1,30000),
 ('DHV803','SP001',1,30000), ('DHV804','SP003',1,50000), ('DHV805','SP003',2,50000);

-- 1 điểm mỗi 10.000đ đã thu. DS điểm là lịch sử đã ghi nhận; DH006 thu hồi đủ sau hoàn toàn bộ.
INSERT INTO cinema.lich_su_diem (ma_giao_dich_diem,ma_the,ma_don,loai_giao_dich,thoi_diem,so_diem_thay_doi)
VALUES
 ('DIEM001','THE001','DH001','TICH_DIEM','2026-11-02 17:52:05+07',18),
 ('DIEM002','THE002','DH002','TICH_DIEM','2026-11-02 16:02:05+07',5),
 ('DIEM003','THE002','DH006','TICH_DIEM','2026-11-08 16:02:05+07',5),
 ('DIEM004','THE002','DH006','THU_HOI_DIEM','2026-11-08 16:10:01+07',-5);
COMMIT;
