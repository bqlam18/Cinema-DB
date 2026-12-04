-- L09 Nhóm 8 — EERD v8 đã đồng bộ. Chạy một lần trên DB chưa có schema cinema.
CREATE SCHEMA cinema;
SET search_path TO cinema, public;
SET TIME ZONE 'Asia/Ho_Chi_Minh';
-- GiST dùng so sánh bằng cho mã phòng, mã suất và số ghế.
CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;

-- Thứ tự thực thi 01; quan hệ 01 trong báo cáo: PHIM
CREATE TABLE cinema.phim (
    ma_phim varchar(20),
    ten_phim varchar(200) NOT NULL,
    tom_tat text,
    thoi_luong_phut integer NOT NULL,
    ngay_khoi_chieu date,
    ngay_bat_dau_duoc_chieu date NOT NULL,
    ngay_ket_thuc_duoc_chieu date NOT NULL,
    ngon_ngu_goc varchar(50),
    tuoi_toi_thieu smallint,
    poster_url text,
    trang_thai varchar(30) NOT NULL,
    trailer_url text,
    CONSTRAINT pk_phim PRIMARY KEY (ma_phim)
);
COMMENT ON TABLE cinema.phim IS 'Quan hệ 01: PHIM - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 02; quan hệ 04 trong báo cáo: THỂ LOẠI
CREATE TABLE cinema.the_loai (
    ma_the_loai varchar(20),
    ten_the_loai varchar(100) NOT NULL,
    CONSTRAINT pk_the_loai PRIMARY KEY (ma_the_loai)
);
COMMENT ON TABLE cinema.the_loai IS 'Quan hệ 04: THỂ LOẠI - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 03; quan hệ 06 trong báo cáo: CHI NHÁNH
CREATE TABLE cinema.chi_nhanh (
    ma_chi_nhanh varchar(20),
    ten_chi_nhanh varchar(150) NOT NULL,
    so_nha_duong varchar(200),
    phuong_xa varchar(100),
    tinh_thanh varchar(100),
    sdt varchar(20),
    trang_thai varchar(30) NOT NULL,
    CONSTRAINT pk_chi_nhanh PRIMARY KEY (ma_chi_nhanh)
);
COMMENT ON TABLE cinema.chi_nhanh IS 'Quan hệ 06: CHI NHÁNH - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 04; quan hệ 12 trong báo cáo: TÀI KHOẢN
CREATE TABLE cinema.tai_khoan (
    ma_tai_khoan varchar(20),
    ho varchar(100) NOT NULL,
    ten varchar(50) NOT NULL,
    mat_khau_bam text NOT NULL,
    email varchar(254) NOT NULL,
    trang_thai varchar(30) NOT NULL,
    sdt varchar(20),
    thoi_diem_tao timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_tai_khoan PRIMARY KEY (ma_tai_khoan),
    CONSTRAINT uq_tai_khoan_1 UNIQUE (email)
);
COMMENT ON TABLE cinema.tai_khoan IS 'Quan hệ 12: TÀI KHOẢN - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 05; quan hệ 17 trong báo cáo: VỊ TRÍ CÔNG VIỆC
CREATE TABLE cinema.vi_tri_cong_viec (
    ma_vi_tri varchar(20),
    ten_vi_tri varchar(100) NOT NULL,
    mo_ta text,
    CONSTRAINT pk_vi_tri_cong_viec PRIMARY KEY (ma_vi_tri)
);
COMMENT ON TABLE cinema.vi_tri_cong_viec IS 'Quan hệ 17: VỊ TRÍ CÔNG VIỆC - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 06; quan hệ 20 trong báo cáo: SẢN PHẨM
CREATE TABLE cinema.san_pham (
    ma_san_pham varchar(20),
    ten_san_pham varchar(150) NOT NULL,
    loai_san_pham varchar(30) NOT NULL,
    mo_ta text,
    trang_thai varchar(30) NOT NULL,
    CONSTRAINT pk_san_pham PRIMARY KEY (ma_san_pham)
);
COMMENT ON TABLE cinema.san_pham IS 'Quan hệ 20: SẢN PHẨM - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 07; quan hệ 22 trong báo cáo: KHUYẾN MÃI
CREATE TABLE cinema.khuyen_mai (
    ma_khuyen_mai varchar(20),
    ma_nhap varchar(50) NOT NULL,
    ten varchar(150) NOT NULL,
    mo_ta text,
    bat_dau timestamptz NOT NULL,
    ket_thuc timestamptz NOT NULL,
    gia_tri_don_toi_thieu numeric(14,2),
    gioi_han_luot_dung integer,
    trang_thai varchar(30) NOT NULL,
    CONSTRAINT pk_khuyen_mai PRIMARY KEY (ma_khuyen_mai),
    CONSTRAINT uq_khuyen_mai_1 UNIQUE (ma_nhap)
);
COMMENT ON TABLE cinema.khuyen_mai IS 'Quan hệ 22: KHUYẾN MÃI - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 08; quan hệ 02 trong báo cáo: ĐẠO DIỄN
CREATE TABLE cinema.dao_dien (
    ma_phim varchar(20),
    dao_dien varchar(150),
    CONSTRAINT pk_dao_dien PRIMARY KEY (ma_phim, dao_dien),
    CONSTRAINT fk_dao_dien_1 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim (ma_phim)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.dao_dien IS 'Quan hệ 02: ĐẠO DIỄN - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 09; quan hệ 03 trong báo cáo: DIỄN VIÊN
CREATE TABLE cinema.dien_vien (
    ma_phim varchar(20),
    ho_ten varchar(150),
    vai_dien varchar(150),
    CONSTRAINT pk_dien_vien PRIMARY KEY (ma_phim, ho_ten, vai_dien),
    CONSTRAINT fk_dien_vien_1 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim (ma_phim)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.dien_vien IS 'Quan hệ 03: DIỄN VIÊN - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 10; quan hệ 05 trong báo cáo: THUỘC THỂ LOẠI
CREATE TABLE cinema.thuoc_the_loai (
    ma_phim varchar(20),
    ma_the_loai varchar(20),
    CONSTRAINT pk_thuoc_the_loai PRIMARY KEY (ma_phim, ma_the_loai),
    CONSTRAINT fk_thuoc_the_loai_1 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim (ma_phim)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_thuoc_the_loai_2 FOREIGN KEY (ma_the_loai)
        REFERENCES cinema.the_loai (ma_the_loai)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.thuoc_the_loai IS 'Quan hệ 05: THUỘC THỂ LOẠI - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 11; quan hệ 07 trong báo cáo: PHÒNG CHIẾU
CREATE TABLE cinema.phong_chieu (
    ma_phong varchar(20),
    ten_phong varchar(100) NOT NULL,
    suc_chua_thiet_ke integer NOT NULL,
    trang_thai varchar(30) NOT NULL,
    ma_chi_nhanh varchar(20) NOT NULL,
    CONSTRAINT pk_phong_chieu PRIMARY KEY (ma_phong),
    CONSTRAINT uq_phong_chieu_1 UNIQUE (ma_chi_nhanh, ten_phong),
    CONSTRAINT fk_phong_chieu_1 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh (ma_chi_nhanh)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.phong_chieu IS 'Quan hệ 07: PHÒNG CHIẾU - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 12; quan hệ 08 trong báo cáo: ĐỊNH DẠNG HỖ TRỢ
CREATE TABLE cinema.dinh_dang_ho_tro (
    ma_phong varchar(20),
    dinh_dang_ho_tro varchar(30),
    CONSTRAINT pk_dinh_dang_ho_tro PRIMARY KEY (ma_phong, dinh_dang_ho_tro),
    CONSTRAINT fk_dinh_dang_ho_tro_1 FOREIGN KEY (ma_phong)
        REFERENCES cinema.phong_chieu (ma_phong)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.dinh_dang_ho_tro IS 'Quan hệ 08: ĐỊNH DẠNG HỖ TRỢ - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 13; quan hệ 09 trong báo cáo: GHẾ
CREATE TABLE cinema.ghe (
    ma_phong varchar(20),
    so_ghe varchar(10),
    hang_ghe varchar(10),
    vi_tri_trong_hang smallint,
    loai_ghe varchar(30) NOT NULL,
    tinh_trang_vat_ly varchar(30) NOT NULL,
    CONSTRAINT pk_ghe PRIMARY KEY (ma_phong, so_ghe),
    CONSTRAINT fk_ghe_1 FOREIGN KEY (ma_phong)
        REFERENCES cinema.phong_chieu (ma_phong)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.ghe IS 'Quan hệ 09: GHẾ - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 14; quan hệ 10 trong báo cáo: SUẤT CHIẾU
CREATE TABLE cinema.suat_chieu (
    ma_suat varchar(20),
    thoi_diem_bat_dau timestamptz NOT NULL,
    thoi_luong_ap_dung integer NOT NULL,
    dinh_dang varchar(30) NOT NULL,
    long_tieng varchar(50),
    trang_thai varchar(30) NOT NULL,
    ma_phim varchar(20) NOT NULL,
    ma_phong varchar(20) NOT NULL,
    CONSTRAINT pk_suat_chieu PRIMARY KEY (ma_suat),
    CONSTRAINT fk_suat_chieu_1 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim (ma_phim)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_suat_chieu_2 FOREIGN KEY (ma_phong)
        REFERENCES cinema.phong_chieu (ma_phong)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.suat_chieu IS 'Quan hệ 10: SUẤT CHIẾU - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 15; quan hệ 11 trong báo cáo: BẢNG GIÁ
CREATE TABLE cinema.bang_gia (
    ma_gia varchar(20),
    loai_ghe varchar(30) NOT NULL,
    dinh_dang varchar(30) NOT NULL,
    nhom_ngay varchar(30) NOT NULL,
    gio_tu time NOT NULL,
    gio_den time NOT NULL,
    hieu_luc_tu date NOT NULL,
    hieu_luc_den date NOT NULL,
    don_gia numeric(14,2) NOT NULL,
    ma_chi_nhanh varchar(20) NOT NULL,
    CONSTRAINT pk_bang_gia PRIMARY KEY (ma_gia),
    CONSTRAINT fk_bang_gia_1 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh (ma_chi_nhanh)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.bang_gia IS 'Quan hệ 11: BẢNG GIÁ - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 16; quan hệ 13 trong báo cáo: KHÁCH HÀNG
CREATE TABLE cinema.khach_hang (
    ma_tai_khoan varchar(20),
    ngay_sinh date,
    gioi_tinh varchar(20),
    CONSTRAINT pk_khach_hang PRIMARY KEY (ma_tai_khoan),
    CONSTRAINT fk_khach_hang_1 FOREIGN KEY (ma_tai_khoan)
        REFERENCES cinema.tai_khoan (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.khach_hang IS 'Quan hệ 13: KHÁCH HÀNG - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 17; quan hệ 14 trong báo cáo: ĐỊA CHỈ LIÊN HỆ
CREATE TABLE cinema.dia_chi_lien_he (
    ma_tai_khoan_khach_hang varchar(20),
    so_nha_duong varchar(200),
    phuong_xa varchar(100),
    tinh_thanh varchar(100),
    CONSTRAINT pk_dia_chi_lien_he PRIMARY KEY (ma_tai_khoan_khach_hang, so_nha_duong, phuong_xa, tinh_thanh),
    CONSTRAINT fk_dia_chi_lien_he_1 FOREIGN KEY (ma_tai_khoan_khach_hang)
        REFERENCES cinema.khach_hang (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.dia_chi_lien_he IS 'Quan hệ 14: ĐỊA CHỈ LIÊN HỆ - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 18; quan hệ 15 trong báo cáo: THẺ THÀNH VIÊN
CREATE TABLE cinema.the_thanh_vien (
    ma_the varchar(20),
    ngay_cap date NOT NULL,
    trang_thai varchar(30) NOT NULL,
    ma_tai_khoan_khach_hang varchar(20) NOT NULL,
    CONSTRAINT pk_the_thanh_vien PRIMARY KEY (ma_the),
    CONSTRAINT uq_the_thanh_vien_1 UNIQUE (ma_tai_khoan_khach_hang),
    CONSTRAINT fk_the_thanh_vien_1 FOREIGN KEY (ma_tai_khoan_khach_hang)
        REFERENCES cinema.khach_hang (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.the_thanh_vien IS 'Quan hệ 15: THẺ THÀNH VIÊN - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 19; quan hệ 16 trong báo cáo: NHÂN VIÊN
CREATE TABLE cinema.nhan_vien (
    ma_tai_khoan varchar(20),
    cccd varchar(12) NOT NULL,
    ngay_vao_lam date NOT NULL,
    luong numeric(14,2),
    vai_tro varchar(50) NOT NULL,
    ma_chi_nhanh varchar(20) NOT NULL,
    ma_quan_ly varchar(20),
    CONSTRAINT pk_nhan_vien PRIMARY KEY (ma_tai_khoan),
    CONSTRAINT uq_nhan_vien_1 UNIQUE (cccd),
    CONSTRAINT fk_nhan_vien_1 FOREIGN KEY (ma_tai_khoan)
        REFERENCES cinema.tai_khoan (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_nhan_vien_2 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh (ma_chi_nhanh)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_nhan_vien_3 FOREIGN KEY (ma_quan_ly)
        REFERENCES cinema.nhan_vien (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.nhan_vien IS 'Quan hệ 16: NHÂN VIÊN - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 20; quan hệ 18 trong báo cáo: CA TRỰC
CREATE TABLE cinema.ca_truc (
    ma_ca varchar(20),
    bat_dau timestamptz NOT NULL,
    ket_thuc timestamptz NOT NULL,
    trang_thai varchar(30) NOT NULL,
    ma_chi_nhanh varchar(20) NOT NULL,
    CONSTRAINT pk_ca_truc PRIMARY KEY (ma_ca),
    CONSTRAINT fk_ca_truc_1 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh (ma_chi_nhanh)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.ca_truc IS 'Quan hệ 18: CA TRỰC - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 21; quan hệ 19 trong báo cáo: PHÂN CÔNG
CREATE TABLE cinema.phan_cong (
    ma_tai_khoan_nhan_vien varchar(20),
    ma_ca varchar(20),
    ma_vi_tri varchar(20) NOT NULL,
    thoi_diem_phan_cong timestamptz,
    CONSTRAINT pk_phan_cong PRIMARY KEY (ma_tai_khoan_nhan_vien, ma_ca),
    CONSTRAINT fk_phan_cong_1 FOREIGN KEY (ma_tai_khoan_nhan_vien)
        REFERENCES cinema.nhan_vien (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_phan_cong_2 FOREIGN KEY (ma_ca)
        REFERENCES cinema.ca_truc (ma_ca)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_phan_cong_3 FOREIGN KEY (ma_vi_tri)
        REFERENCES cinema.vi_tri_cong_viec (ma_vi_tri)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.phan_cong IS 'Quan hệ 19: PHÂN CÔNG - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 22; quan hệ 21 trong báo cáo: CHI NHÁNH BÁN SẢN PHẨM
CREATE TABLE cinema.chi_nhanh_ban_san_pham (
    ma_chi_nhanh varchar(20),
    ma_san_pham varchar(20),
    gia_ban numeric(14,2) NOT NULL,
    so_luong_ton integer NOT NULL,
    trang_thai_ban varchar(30) NOT NULL,
    CONSTRAINT pk_chi_nhanh_ban_san_pham PRIMARY KEY (ma_chi_nhanh, ma_san_pham),
    CONSTRAINT fk_chi_nhanh_ban_san_pham_1 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh (ma_chi_nhanh)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_chi_nhanh_ban_san_pham_2 FOREIGN KEY (ma_san_pham)
        REFERENCES cinema.san_pham (ma_san_pham)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.chi_nhanh_ban_san_pham IS 'Quan hệ 21: CHI NHÁNH BÁN SẢN PHẨM - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 23; quan hệ 23 trong báo cáo: VOUCHER
CREATE TABLE cinema.voucher (
    ma_khuyen_mai varchar(20),
    kieu_giam varchar(30) NOT NULL,
    gia_tri_giam numeric(14,2) NOT NULL,
    muc_giam_toi_da numeric(14,2),
    CONSTRAINT pk_voucher PRIMARY KEY (ma_khuyen_mai),
    CONSTRAINT fk_voucher_1 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai (ma_khuyen_mai)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.voucher IS 'Quan hệ 23: VOUCHER - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 24; quan hệ 24 trong báo cáo: COUPON
CREATE TABLE cinema.coupon (
    ma_khuyen_mai varchar(20),
    so_luong_qua_tang integer NOT NULL,
    ma_san_pham varchar(20) NOT NULL,
    CONSTRAINT pk_coupon PRIMARY KEY (ma_khuyen_mai),
    CONSTRAINT fk_coupon_1 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai (ma_khuyen_mai)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_coupon_2 FOREIGN KEY (ma_san_pham)
        REFERENCES cinema.san_pham (ma_san_pham)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.coupon IS 'Quan hệ 24: COUPON - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 25; quan hệ 25 trong báo cáo: ĐƠN HÀNG
CREATE TABLE cinema.don_hang (
    ma_don varchar(20),
    email varchar(254),
    sdt varchar(20),
    thoi_diem_tao timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    trang_thai varchar(30) NOT NULL,
    han_thanh_toan timestamptz NOT NULL,
    kenh_dat varchar(30) NOT NULL,
    tien_giam_ap_dung numeric(14,2),
    ma_tai_khoan_khach_hang varchar(20) NOT NULL,
    ma_suat varchar(20),
    ma_nhan_vien_lap varchar(20),
    ma_khuyen_mai varchar(20),
    ma_chi_nhanh varchar(20) NOT NULL,
    CONSTRAINT pk_don_hang PRIMARY KEY (ma_don),
    CONSTRAINT fk_don_hang_1 FOREIGN KEY (ma_tai_khoan_khach_hang)
        REFERENCES cinema.khach_hang (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_don_hang_2 FOREIGN KEY (ma_suat)
        REFERENCES cinema.suat_chieu (ma_suat)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_don_hang_3 FOREIGN KEY (ma_nhan_vien_lap)
        REFERENCES cinema.nhan_vien (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_don_hang_4 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai (ma_khuyen_mai)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_don_hang_5 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh (ma_chi_nhanh)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.don_hang IS 'Quan hệ 25: ĐƠN HÀNG - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 26; quan hệ 26 trong báo cáo: ĐẶT GHẾ
CREATE TABLE cinema.dat_ghe (
    ma_don varchar(20),
    so_dong integer,
    thoi_diem_giu timestamptz NOT NULL,
    han_giu timestamptz NOT NULL,
    don_gia_ve numeric(14,2) NOT NULL,
    trang_thai varchar(30) NOT NULL,
    ma_phong varchar(20) NOT NULL,
    so_ghe varchar(10) NOT NULL,
    ma_gia varchar(20) NOT NULL,
    ma_suat varchar(20) NOT NULL, -- bản sao vật lý từ đơn để kiểm tra trùng ghế theo suất
    CONSTRAINT pk_dat_ghe PRIMARY KEY (ma_don, so_dong),
    CONSTRAINT fk_dat_ghe_1 FOREIGN KEY (ma_don)
        REFERENCES cinema.don_hang (ma_don)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_dat_ghe_2 FOREIGN KEY (ma_phong, so_ghe)
        REFERENCES cinema.ghe (ma_phong, so_ghe)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_dat_ghe_3 FOREIGN KEY (ma_gia)
        REFERENCES cinema.bang_gia (ma_gia)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.dat_ghe IS 'Quan hệ 26: ĐẶT GHẾ - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 27; quan hệ 27 trong báo cáo: GỒM SẢN PHẨM
CREATE TABLE cinema.gom_san_pham (
    ma_don varchar(20),
    ma_san_pham varchar(20),
    so_luong integer NOT NULL,
    don_gia_tai_dat numeric(14,2) NOT NULL,
    CONSTRAINT pk_gom_san_pham PRIMARY KEY (ma_don, ma_san_pham),
    CONSTRAINT fk_gom_san_pham_1 FOREIGN KEY (ma_don)
        REFERENCES cinema.don_hang (ma_don)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_gom_san_pham_2 FOREIGN KEY (ma_san_pham)
        REFERENCES cinema.san_pham (ma_san_pham)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.gom_san_pham IS 'Quan hệ 27: GỒM SẢN PHẨM - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 28; quan hệ 28 trong báo cáo: VÉ
CREATE TABLE cinema.ve (
    ma_ve varchar(20),
    ma_qr varchar(200) NOT NULL,
    thoi_diem_phat_hanh timestamptz NOT NULL,
    trang_thai varchar(30) NOT NULL,
    thoi_diem_soat timestamptz,
    ma_don varchar(20) NOT NULL,
    so_dong integer NOT NULL,
    ma_nhan_vien_soat_ve varchar(20),
    CONSTRAINT pk_ve PRIMARY KEY (ma_ve),
    CONSTRAINT uq_ve_1 UNIQUE (ma_qr),
    CONSTRAINT uq_ve_2 UNIQUE (ma_don, so_dong),
    CONSTRAINT fk_ve_1 FOREIGN KEY (ma_don, so_dong)
        REFERENCES cinema.dat_ghe (ma_don, so_dong)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_ve_2 FOREIGN KEY (ma_nhan_vien_soat_ve)
        REFERENCES cinema.nhan_vien (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.ve IS 'Quan hệ 28: VÉ - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 29; quan hệ 29 trong báo cáo: THANH TOÁN
CREATE TABLE cinema.thanh_toan (
    ma_thanh_toan varchar(20),
    phuong_thuc varchar(30) NOT NULL,
    so_tien numeric(14,2) NOT NULL,
    thoi_diem_tao timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    thoi_diem_xac_nhan timestamptz,
    ma_giao_dich_ngoai varchar(100),
    trang_thai varchar(30) NOT NULL,
    so_tien_hoan numeric(14,2),
    thoi_diem_hoan timestamptz,
    ma_don varchar(20) NOT NULL,
    CONSTRAINT pk_thanh_toan PRIMARY KEY (ma_thanh_toan),
    CONSTRAINT uq_thanh_toan_1 UNIQUE (ma_giao_dich_ngoai),
    CONSTRAINT fk_thanh_toan_1 FOREIGN KEY (ma_don)
        REFERENCES cinema.don_hang (ma_don)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.thanh_toan IS 'Quan hệ 29: THANH TOÁN - L09 Nhóm 8, BTL1 mục 3.1';

-- Thứ tự thực thi 30; quan hệ 30 trong báo cáo: ĐÁNH GIÁ
CREATE TABLE cinema.danh_gia (
    ma_danh_gia varchar(20),
    diem smallint NOT NULL,
    noi_dung text,
    thoi_diem_gui timestamptz NOT NULL,
    ma_tai_khoan_khach_hang varchar(20) NOT NULL,
    ma_phim varchar(20) NOT NULL,
    CONSTRAINT pk_danh_gia PRIMARY KEY (ma_danh_gia),
    CONSTRAINT uq_danh_gia_1 UNIQUE (ma_tai_khoan_khach_hang, ma_phim),
    CONSTRAINT fk_danh_gia_1 FOREIGN KEY (ma_tai_khoan_khach_hang)
        REFERENCES cinema.khach_hang (ma_tai_khoan)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_danh_gia_2 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim (ma_phim)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.danh_gia IS 'Quan hệ 30: ĐÁNH GIÁ - L09 Nhóm 8, BTL1 mục 3.1';

COMMENT ON COLUMN cinema.suat_chieu.long_tieng IS 'Ngôn ngữ lồng tiếng, NULL nếu chiếu bản gốc.';
COMMENT ON COLUMN cinema.dat_ghe.ma_suat IS 'Cột kỹ thuật cho ràng buộc loại trừ; khóa ngoại ghép bảo đảm trùng mã suất của đơn.';

CREATE TABLE cinema.phim_dinh_dang (
    ma_phim varchar(20),
    dinh_dang varchar(30),
    CONSTRAINT pk_phim_dinh_dang PRIMARY KEY (ma_phim, dinh_dang),
    CONSTRAINT fk_phim_dinh_dang_1 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim(ma_phim) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.phim_dinh_dang IS 'Định dạng phát hành của phim (thuộc tính đa trị, EERD v8).';

CREATE TABLE cinema.suat_chieu_phu_de (
    ma_suat varchar(20),
    ngon_ngu_phu_de varchar(50),
    CONSTRAINT pk_suat_chieu_phu_de PRIMARY KEY (ma_suat, ngon_ngu_phu_de),
    CONSTRAINT fk_suat_chieu_phu_de_1 FOREIGN KEY (ma_suat)
        REFERENCES cinema.suat_chieu(ma_suat) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.suat_chieu_phu_de IS 'Danh sách ngôn ngữ phụ đề của suất (thuộc tính đa trị).';

CREATE TABLE cinema.khuyen_mai_ap_dung_phim (
    ma_khuyen_mai varchar(20),
    ma_phim varchar(20),
    CONSTRAINT pk_khuyen_mai_ap_dung_phim PRIMARY KEY (ma_khuyen_mai, ma_phim),
    CONSTRAINT fk_khuyen_mai_ap_dung_phim_1 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai(ma_khuyen_mai) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_khuyen_mai_ap_dung_phim_2 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim(ma_phim) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.khuyen_mai_ap_dung_phim IS 'Danh sách giới hạn phim; không có dòng nghĩa là không giới hạn phim.';

CREATE TABLE cinema.khuyen_mai_ap_dung_chi_nhanh (
    ma_khuyen_mai varchar(20),
    ma_chi_nhanh varchar(20),
    CONSTRAINT pk_khuyen_mai_ap_dung_chi_nhanh PRIMARY KEY (ma_khuyen_mai, ma_chi_nhanh),
    CONSTRAINT fk_khuyen_mai_ap_dung_chi_nhanh_1 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai(ma_khuyen_mai) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_khuyen_mai_ap_dung_chi_nhanh_2 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh(ma_chi_nhanh) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.khuyen_mai_ap_dung_chi_nhanh IS 'Danh sách rạp được phép; chưa chọn rạp thì mã không áp dụng.';

CREATE TABLE cinema.lich_su_diem (
    ma_giao_dich_diem varchar(20),
    ma_the varchar(20) NOT NULL,
    ma_don varchar(20) NOT NULL,
    loai_giao_dich varchar(30) NOT NULL,
    thoi_diem timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    so_diem_thay_doi integer NOT NULL,
    CONSTRAINT pk_lich_su_diem PRIMARY KEY (ma_giao_dich_diem),
    CONSTRAINT fk_lich_su_diem_1 FOREIGN KEY (ma_the)
        REFERENCES cinema.the_thanh_vien(ma_the) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_lich_su_diem_2 FOREIGN KEY (ma_don)
        REFERENCES cinema.don_hang(ma_don) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.lich_su_diem IS 'Nhật ký tích và thu hồi điểm theo đơn của chủ thẻ.';
