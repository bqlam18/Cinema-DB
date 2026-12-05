-- Dữ liệu mẫu CineL09. Chạy một lần sau Phần 1.1.b, trước khi cài Phần 2.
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
     'HOAT_DONG', '0900000011', '2024-02-01 08:00+07'),
    ('TK002', 'Trần Thị', 'Bình', 'DEMO_HASH_KH002', 'binh@example.com',
     'HOAT_DONG', '0900000012', '2024-02-01 08:00+07'),
    ('TK003', 'Lê Minh', 'Chi', 'DEMO_HASH_KH003', 'chi@example.com',
     'HOAT_DONG', '0900000013', '2024-02-01 08:00+07'),
    ('TK101', 'Phạm Văn', 'Dũng', 'DEMO_HASH_NV101', 'dung@example.com',
     'HOAT_DONG', '0900000021', '2026-10-01 08:00+07'),
    ('TK102', 'Võ Thị', 'Hà', 'DEMO_HASH_NV102', 'ha@example.com',
     'HOAT_DONG', '0900000022', '2026-10-01 08:00+07'),
    ('TK103', 'Đặng Minh', 'Khang', 'DEMO_HASH_NV103', 'khang@example.com',
     'HOAT_DONG', '0900000023', '2026-10-01 08:00+07'),
    ('TK201', 'Bùi Thị', 'Lan', 'DEMO_HASH_NV201', 'lan@example.com',
     'HOAT_DONG', '0900000031', '2024-03-01 08:00+07');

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

INSERT INTO dinh_dang_co_the_co VALUES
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
    ('TK201', '000000000201', '2024-03-01', 15000000, 'QUAN_LY', 'CN002', NULL);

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
    (ma_don, so_thu_tu, thoi_diem_giu, han_giu, don_gia_ve, trang_thai,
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
     ma_don, so_thu_tu, ma_nhan_vien_soat_ve)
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

INSERT INTO cinema.phu_de VALUES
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
INSERT INTO cinema.ap_dung_phim VALUES ('KM001','PH001'), ('KM005','PH001');
INSERT INTO cinema.ap_dung_chi_nhanh VALUES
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
 (ma_don,so_thu_tu,thoi_diem_giu,han_giu,don_gia_ve,trang_thai,ma_phong,so_ghe,ma_gia,ma_suat)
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
-- Dữ liệu mở rộng của Trang. Các ca tháng 12 dùng mã riêng để demo cùng ca tháng 11.
INSERT INTO phim
    (ma_phim, ten_phim, tom_tat, thoi_luong_phut, ngay_khoi_chieu,
     ngay_bat_dau_duoc_chieu, ngay_ket_thuc_duoc_chieu, ngon_ngu_goc, tuoi_toi_thieu, trang_thai)
VALUES
    ('PH004', 'Running Man Việt Nam 2026: Về Nhà', 'Phim điện ảnh từ chương trình truyền hình Running Man Việt Nam.', 181,
     '2026-11-27', '2026-11-27', '2027-02-28', 'Tiếng Việt', 0, 'DANG_CHIEU'),
    ('PH005', 'Ngày Con Còn Mẹ', 'Phim tâm lý gia đình về tình mẹ con và sự tha thứ.', 113,
     '2026-11-11', '2026-11-11', '2027-01-15', 'Tiếng Việt', 16, 'DANG_CHIEU'),
    ('PH006', 'Mai', 'Phim tâm lý tình cảm Việt Nam.', 131,
     '2024-02-10', '2024-02-10', '2024-05-31', 'Tiếng Việt', 18, 'NGUNG_CHIEU'),
    ('PH007', 'Inside Out 2', 'Phim hoạt hình về thế giới cảm xúc của Riley.', 96,
     '2024-06-14', '2024-06-14', '2024-12-31', 'Tiếng Anh', 0, 'NGUNG_CHIEU'),
    ('PH008', 'Ne Zha 2', 'Phim hoạt hình thần thoại Trung Quốc.', 128,
     '2025-02-08', '2025-02-08', '2025-12-31', 'Tiếng Trung', 13, 'NGUNG_CHIEU'),
    ('PH009', 'Đào, Phở và Piano', 'Phim điện ảnh lịch sử về Hà Nội thời chiến.', 130,
     '2024-02-09', '2024-02-09', '2024-05-31', 'Tiếng Việt', 16, 'NGUNG_CHIEU'),
    ('PH010', 'The Marvels', 'Phim siêu anh hùng thuộc vũ trụ Marvel.', 105,
     '2023-11-10', '2023-11-10', '2024-03-01', 'Tiếng Anh', 13, 'NGUNG_CHIEU'),
    ('PH011', 'Mưa Đỏ', 'Phim lịch sử và chiến tranh Việt Nam.', 124,
     '2025-08-22', '2025-08-22', '2025-12-31', 'Tiếng Việt', 16, 'NGUNG_CHIEU');

INSERT INTO the_loai VALUES
    ('TL004','Lịch sử'), ('TL005','Hoạt hình'), ('TL006','Hành động'), ('TL008','Hài'), ('TL009','Tâm lý');

INSERT INTO dao_dien VALUES
    ('PH005','Vũ Ngọc Đãng'), ('PH011','Đặng Thái Huyền'), ('PH006','Trấn Thành'),
    ('PH007','Kelsey Mann'), ('PH008','Yang Yu'), ('PH009','Phi Tiến Sơn'), ('PH010','Nia DaCosta');

INSERT INTO dien_vien VALUES
    ('PH005','Hồng Đào','Vai diễn trong phim'), ('PH005','Phương Anh Đào','Vai diễn trong phim'),
    ('PH011','Đỗ Nhật Hoàng','Vai diễn trong phim'), ('PH006','Phương Anh Đào','Vai diễn trong phim'),
    ('PH006','Tuấn Trần','Vai diễn trong phim'), ('PH007','Amy Poehler','Lồng tiếng'),
    ('PH007','Maya Hawke','Lồng tiếng'), ('PH010','Brie Larson','Carol Danvers');

INSERT INTO thuoc_the_loai VALUES
    ('PH004','TL008'), ('PH004','TL001'), ('PH005','TL009'), ('PH005','TL003'), ('PH011','TL004'),
    ('PH006','TL009'), ('PH007','TL005'), ('PH007','TL003'), ('PH008','TL005'),
    ('PH008','TL001'), ('PH009','TL004'), ('PH010','TL006');

INSERT INTO dinh_dang_co_the_co VALUES
    ('PH004','2D'), ('PH005','2D'), ('PH006','2D'), ('PH007','2D'), ('PH008','2D'),
    ('PH009','2D'), ('PH010','2D'), ('PH011','2D'), ('PH007','3D'), ('PH010','3D');

INSERT INTO phong_chieu VALUES
    ('PT001','Phòng 3',12,'HOAT_DONG','CN001'), ('PT002','Phòng 4',12,'HOAT_DONG','CN001'),
    ('PT003','Phòng 3',12,'HOAT_DONG','CN002'), ('PT004','Phòng 3',12,'HOAT_DONG','CN003');

INSERT INTO dinh_dang_ho_tro VALUES
    ('PT001','2D'), ('PT002','2D'), ('PT003','2D'), ('PT004','2D'), ('PT004','3D');

INSERT INTO ghe (ma_phong, so_ghe, hang_ghe, vi_tri_trong_hang, loai_ghe, tinh_trang_vat_ly)
SELECT r.ma_phong, h.hang || v.vi_tri, h.hang, v.vi_tri, h.loai,
       CASE WHEN v.vi_tri = 6 AND (r.ma_phong, h.hang) IN (('PT001','B'), ('PT004','A'))
            THEN 'BAO_TRI' ELSE 'SU_DUNG_DUOC' END
FROM phong_chieu r
CROSS JOIN (VALUES ('A','THUONG'), ('B','VIP')) h(hang, loai)
CROSS JOIN generate_series(1, 6) v(vi_tri)
WHERE r.ma_phong IN ('PT001','PT002','PT003','PT004');

INSERT INTO suat_chieu (ma_suat, thoi_diem_bat_dau, thoi_luong_ap_dung, dinh_dang, long_tieng, trang_thai, ma_phim, ma_phong)
VALUES
    ('ST001','2026-12-01 18:00+07',181,'2D',NULL,'DA_KET_THUC','PH004','PT001'),
    ('ST002','2026-12-01 21:30+07',113,'2D',NULL,'DA_KET_THUC','PH005','PT001'),
    ('ST003','2026-12-01 18:30+07',113,'2D',NULL,'DA_KET_THUC','PH005','PT002'),
    ('ST004','2026-12-02 19:00+07',181,'2D',NULL,'DA_KET_THUC','PH004','PT003'),
    ('ST005','2024-03-05 18:30+07',131,'2D',NULL,'DA_KET_THUC','PH006','PT003'),
    ('ST006','2025-08-25 17:00+07',124,'2D',NULL,'DA_KET_THUC','PH011','PT001'),
    ('ST007','2024-06-18 16:00+07',96,'3D','Tiếng Việt','DA_KET_THUC','PH007','PT004'),
    ('ST008','2026-12-12 19:00+07',181,'2D',NULL,'DA_LEN_LICH','PH004','PT001'),
    ('ST009','2026-12-12 19:00+07',113,'2D',NULL,'DA_LEN_LICH','PH005','PT003'),
    ('ST010','2025-02-18 20:00+07',128,'2D',NULL,'DA_KET_THUC','PH008','PT002');

INSERT INTO phu_de VALUES ('ST007','Tiếng Việt'), ('ST010','Tiếng Việt');

INSERT INTO bang_gia (ma_gia, loai_ghe, dinh_dang, nhom_ngay, gio_tu, gio_den,
     hieu_luc_tu, hieu_luc_den, don_gia, ma_chi_nhanh)
VALUES
    ('BT007','THUONG','2D','NGAY_THUONG','18:30','18:31','2024-03-05','2024-03-05',85000,'CN002'),
    ('BT008','VIP','2D','NGAY_THUONG','17:00','17:01','2025-08-25','2025-08-25',120000,'CN001'),
    ('BT009','THUONG','3D','NGAY_THUONG','16:00','16:01','2024-06-18','2024-06-18',130000,'CN003'),
    ('BT010','THUONG','2D','NGAY_THUONG','20:00','20:01','2025-02-18','2025-02-18',90000,'CN001'),
    ('BT011','VIP','2D','CUOI_TUAN','19:00','19:01','2026-12-12','2026-12-12',120000,'CN001'),
    ('BT012','VIP','2D','CUOI_TUAN','19:00','19:01','2026-12-12','2026-12-12',110000,'CN002'),
    ('BT111','THUONG','2D','CUOI_TUAN','19:00','19:01','2026-12-12','2026-12-12',90000,'CN001'),
    ('BT112','THUONG','2D','CUOI_TUAN','19:00','19:01','2026-12-12','2026-12-12',85000,'CN002');

INSERT INTO san_pham (ma_san_pham, ten_san_pham, loai_san_pham, mo_ta, trang_thai) VALUES
    ('SP005','Combo bắp và nước lớn','COMBO','Bắp rang lớn và nước ngọt','DANG_BAN'),
    ('SP006','Bắp rang bơ lớn','BAP_RANG','Bắp rang bơ size lớn','DANG_BAN'),
    ('SP007','Nước ngọt 500 ml','NUOC_UONG','Nước ngọt đóng chai','DANG_BAN');

INSERT INTO chi_nhanh_ban_san_pham (ma_chi_nhanh, ma_san_pham, gia_ban, so_luong_ton, trang_thai_ban) VALUES
    ('CN001','SP005',90000,40,'DANG_BAN'), ('CN002','SP005',92000,40,'DANG_BAN'),
    ('CN001','SP006',65000,20,'DANG_BAN'), ('CN001','SP007',35000,40,'DANG_BAN'),
    ('CN002','SP007',37000,40,'DANG_BAN'), ('CN003','SP007',35000,40,'DANG_BAN');

INSERT INTO tai_khoan (ma_tai_khoan, ho, ten, mat_khau_bam, email, trang_thai, sdt, thoi_diem_tao) VALUES
    ('TK004','Phạm','Bảo','HASH_DEMO_TK004','bao.pham@example.com','HOAT_DONG','0900000014','2025-02-01 09:00+07'),
    ('TK005','Đỗ','Nhung','HASH_DEMO_TK005','nhung.do@example.com','HOAT_DONG','0900000015','2026-10-01 09:00+07'),
    ('TK006','Võ','Khánh','HASH_DEMO_TK006','khanh.vo@example.com','HOAT_DONG','0900000016','2026-10-01 09:00+07');

INSERT INTO khach_hang VALUES
    ('TK004','2002-04-10','NAM'), ('TK005','2000-07-15','NU'), ('TK006','1998-09-20','NAM');

INSERT INTO the_thanh_vien VALUES
    ('THE003','2026-10-03','HOAT_DONG','TK003'), ('THE004','2026-10-04','HOAT_DONG','TK005');

INSERT INTO khuyen_mai
    (ma_khuyen_mai, ma_nhap, ten, mo_ta, bat_dau, ket_thuc, gia_tri_don_toi_thieu, gioi_han_luot_dung, trang_thai)
VALUES
    ('KMT001','VE2D20','Giảm 20% đơn mua vé 2D','Giảm 20% tạm tính, tối đa 50.000 đồng.',
     '2026-12-01 00:00+07','2027-02-01 00:00+07',100000,100,'HOAT_DONG'),
    ('KMT002','TANGNUOCTRANG','Tặng nước suối','Tặng một chai nước suối cho đơn từ 50.000 đồng.',
     '2026-12-01 00:00+07','2027-02-01 00:00+07',50000,80,'HOAT_DONG'),
    ('KMT003','GIAM20000','Giảm 20.000 đồng','Áp dụng từ 150.000 đồng.',
     '2026-12-01 00:00+07','2027-02-01 00:00+07',150000,60,'HOAT_DONG');

INSERT INTO voucher VALUES ('KMT001','PHAN_TRAM',20,50000), ('KMT003','SO_TIEN',20000,NULL);
INSERT INTO coupon VALUES ('KMT002',1,'SP002');
INSERT INTO ap_dung_phim VALUES ('KMT001','PH004'), ('KMT001','PH005'), ('KMT003','PH004'), ('KMT003','PH005');
INSERT INTO ap_dung_chi_nhanh VALUES
    ('KMT001','CN001'), ('KMT002','CN001'), ('KMT003','CN002'), ('KMT003','CN003');

-- Đơn và ghế dùng chung hạn 5 phút. Các khoản thu xác nhận trước khi hết hạn.
INSERT INTO don_hang
    (ma_don, email, sdt, thoi_diem_tao, trang_thai, han_thanh_toan, kenh_dat, tien_giam_ap_dung,
     ma_tai_khoan_khach_hang, ma_suat, ma_nhan_vien_lap, ma_khuyen_mai, ma_chi_nhanh)
SELECT d.ma_don, t.email, t.sdt, d.bat_dau, d.trang_thai, d.bat_dau + interval '5 minutes',
       d.kenh_dat, d.giam, d.ma_khach, d.ma_suat, d.ma_nhan_vien, d.ma_khuyen_mai, d.ma_chi_nhanh
FROM (VALUES
    ('DHT001',TIMESTAMPTZ '2026-12-01 17:48+07','DA_XAC_NHAN','TAI_QUAY',45000,'TK001','ST001','TK102','KMT001','CN001'),
    ('DHT002','2026-12-01 17:30+07','DA_XAC_NHAN','ONLINE',0,'TK002',NULL,NULL,NULL,'CN001'),
    ('DHT003','2026-12-01 21:00+07','HET_HAN','ONLINE',0,'TK003','ST002',NULL,NULL,'CN001'),
    ('DHT004','2026-12-01 17:20+07','HET_HAN','ONLINE',0,'TK004','ST001',NULL,NULL,'CN001'),
    ('DHT005','2026-12-01 18:00+07','DA_XAC_NHAN','ONLINE',0,'TK005','ST003',NULL,NULL,'CN001'),
    ('DHT006','2026-12-02 18:20+07','DA_XAC_NHAN','ONLINE',20000,'TK006','ST004',NULL,'KMT003','CN002'),
    ('DHT007','2024-03-05 17:30+07','DA_XAC_NHAN','TAI_QUAY',0,'TK001','ST005','TK201',NULL,'CN002'),
    ('DHT008','2025-08-25 16:15+07','DA_HUY','ONLINE',0,'TK002','ST006',NULL,NULL,'CN001'),
    ('DHT009','2024-06-18 15:15+07','DA_XAC_NHAN','ONLINE',0,'TK003','ST007',NULL,NULL,'CN003'),
    ('DHT010','2025-02-18 19:00+07','DA_XAC_NHAN','ONLINE',0,'TK004','ST010',NULL,NULL,'CN001'),
    ('DHT011','2026-12-12 18:30+07','CHO_THANH_TOAN','ONLINE',0,'TK005','ST008',NULL,NULL,'CN001'),
    ('DHT012','2026-12-12 18:30+07','CHO_THANH_TOAN','ONLINE',0,'TK006','ST009',NULL,NULL,'CN002')
) d(ma_don, bat_dau, trang_thai, kenh_dat, giam, ma_khach, ma_suat, ma_nhan_vien, ma_khuyen_mai, ma_chi_nhanh)
JOIN tai_khoan t ON t.ma_tai_khoan = d.ma_khach;

INSERT INTO dat_ghe
    (ma_don, so_thu_tu, thoi_diem_giu, han_giu, don_gia_ve, trang_thai, ma_phong, so_ghe, ma_gia, ma_suat)
SELECT d.ma_don, g.so_thu_tu, d.thoi_diem_tao, d.han_thanh_toan, b.don_gia,
       g.trang_thai, s.ma_phong, g.so_ghe, b.ma_gia, s.ma_suat
FROM (VALUES
    ('DHT001',1,'DA_CHOT','A1','BG001'), ('DHT001',2,'DA_CHOT','A2','BG001'),
    ('DHT003',1,'DA_GIAI_PHONG','A1','BG001'), ('DHT004',1,'DA_GIAI_PHONG','A1','BG001'),
    ('DHT005',1,'DA_CHOT','A1','BG001'),
    ('DHT006',1,'DA_CHOT','A1','BG002'), ('DHT006',2,'DA_CHOT','A2','BG002'),
    ('DHT007',1,'DA_CHOT','A1','BT007'), ('DHT008',1,'DA_GIAI_PHONG','B1','BT008'),
    ('DHT009',1,'DA_CHOT','A1','BT009'), ('DHT010',1,'DA_CHOT','A2','BT010'),
    ('DHT011',1,'DANG_GIU','B1','BT011'), ('DHT012',1,'DANG_GIU','B1','BT012')
) g(ma_don, so_thu_tu, trang_thai, so_ghe, ma_gia)
JOIN don_hang d USING (ma_don)
JOIN suat_chieu s USING (ma_suat)
JOIN bang_gia b USING (ma_gia);

INSERT INTO gom_san_pham VALUES
    ('DHT001','SP001',1,45000), ('DHT002','SP003',1,50000), ('DHT003','SP002',2,25000),
    ('DHT005','SP007',1,35000), ('DHT006','SP005',1,90000), ('DHT008','SP002',1,25000),
    ('DHT011','SP001',1,45000), ('DHT012','SP007',1,37000);

INSERT INTO thanh_toan
    (ma_thanh_toan, phuong_thuc, so_tien, thoi_diem_tao, thoi_diem_xac_nhan, ma_giao_dich_ngoai,
     trang_thai, so_tien_hoan, thoi_diem_hoan, ma_don)
SELECT t.ma_thanh_toan, t.phuong_thuc, t.so_tien,
       d.thoi_diem_tao + CASE WHEN t.trang_thai = 'THAT_BAI' THEN interval '1 minute' ELSE interval '2 minutes' END,
       CASE WHEN t.trang_thai <> 'THAT_BAI' THEN d.thoi_diem_tao + interval '3 minutes' END,
       CASE WHEN t.trang_thai <> 'THAT_BAI' THEN 'GD-DEMO-' || t.ma_thanh_toan END,
       t.trang_thai, CASE WHEN t.trang_thai = 'DA_HOAN_TIEN' THEN t.so_tien END,
       CASE WHEN t.trang_thai = 'DA_HOAN_TIEN' THEN d.thoi_diem_tao + interval '5 days' END, d.ma_don
FROM (VALUES
    ('TTT001','DHT001','THE',180000,'THAT_BAI'), ('TTT002','DHT001','THE',180000,'THANH_CONG'),
    ('TTT003','DHT002','VI_DIEN_TU',50000,'THANH_CONG'), ('TTT004','DHT003','THE',140000,'THAT_BAI'),
    ('TTT005','DHT004','THE',90000,'THAT_BAI'), ('TTT006','DHT005','VI_DIEN_TU',125000,'THANH_CONG'),
    ('TTT007','DHT006','VI_DIEN_TU',240000,'THANH_CONG'), ('TTT008','DHT007','TIEN_MAT',85000,'THANH_CONG'),
    ('TTT009','DHT008','VI_DIEN_TU',145000,'DA_HOAN_TIEN'),
    ('TTT010','DHT009','THE',130000,'THANH_CONG'), ('TTT011','DHT010','THE',90000,'THANH_CONG')
) t(ma_thanh_toan, ma_don, phuong_thuc, so_tien, trang_thai)
JOIN don_hang d USING (ma_don);

INSERT INTO ve
    (ma_ve, ma_qr, thoi_diem_phat_hanh, trang_thai, thoi_diem_soat, ma_don, so_thu_tu, ma_nhan_vien_soat_ve)
VALUES
    ('VET001','QR-DHT001-01','2026-12-01 17:52+07','DA_SU_DUNG','2026-12-01 17:58+07','DHT001',1,'TK103'),
    ('VET002','QR-DHT001-02','2026-12-01 17:52+07','DA_SU_DUNG','2026-12-01 17:59+07','DHT001',2,'TK103'),
    ('VET003','QR-DHT005-01','2026-12-01 18:10+07','DA_SU_DUNG','2026-12-01 18:25+07','DHT005',1,'TK103'),
    ('VET004','QR-DHT006-01','2026-12-02 18:30+07','CHUA_SU_DUNG',NULL,'DHT006',1,NULL),
    ('VET005','QR-DHT006-02','2026-12-02 18:30+07','CHUA_SU_DUNG',NULL,'DHT006',2,NULL),
    ('VET006','QR-DHT007-01','2024-03-05 17:40+07','DA_SU_DUNG','2024-03-05 18:25+07','DHT007',1,NULL),
    ('VET007','QR-DHT008-01','2025-08-25 16:20+07','DA_HUY','2025-08-25 16:55+07','DHT008',1,NULL),
    ('VET008','QR-DHT009-01','2024-06-18 15:25+07','DA_SU_DUNG','2024-06-18 15:55+07','DHT009',1,NULL),
    ('VET009','QR-DHT010-01','2025-02-18 19:10+07','DA_SU_DUNG','2025-02-18 19:55+07','DHT010',1,NULL);

INSERT INTO danh_gia
    (ma_danh_gia, diem, noi_dung, thoi_diem_gui, ma_tai_khoan_khach_hang, ma_phim)
VALUES
    ('DGT001',5,'Hài hước, nhiều tình huống thú vị.','2026-12-02 10:00+07','TK001','PH004'),
    ('DGT002',4,'Phim giàu cảm xúc về tình cảm gia đình.','2026-12-02 12:00+07','TK005','PH005'),
    ('DGT003',5,'Câu chuyện đầy cảm xúc.','2024-03-06 11:00+07','TK001','PH006'),
    ('DGT004',4,'Hình ảnh hoạt hình đẹp và giàu ý nghĩa.','2024-06-19 10:00+07','TK003','PH007');

INSERT INTO lich_su_diem (ma_giao_dich_diem, ma_the, ma_don, loai_giao_dich, thoi_diem, so_diem_thay_doi)
SELECT 'LD' || tt.ma_thanh_toan, t.ma_the, tt.ma_don, 'TICH_DIEM', tt.thoi_diem_xac_nhan,
       floor(tt.so_tien / 10000)::integer
FROM thanh_toan tt JOIN don_hang d USING (ma_don)
JOIN the_thanh_vien t USING (ma_tai_khoan_khach_hang)
WHERE tt.ma_thanh_toan LIKE 'TTT%' AND tt.trang_thai = 'THANH_CONG' AND tt.so_tien >= 10000
  AND t.trang_thai = 'HOAT_DONG' AND t.ngay_cap <= tt.thoi_diem_xac_nhan::date;

COMMIT;
