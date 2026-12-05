-- 1.1.b. Chạy sau 1.1.a.Create_table.sql.
-- Mục 1.1: CHECK theo từng quy tắc, chỉ sử dụng dữ liệu trong cùng một dòng.
ALTER TABLE cinema.phim
    ADD CONSTRAINT ck_phim_thoi_luong CHECK (thoi_luong_phut > 0),
    ADD CONSTRAINT ck_phim_ky_chieu CHECK (ngay_ket_thuc_duoc_chieu >= ngay_bat_dau_duoc_chieu),
    ADD CONSTRAINT ck_phim_do_tuoi CHECK (tuoi_toi_thieu >= 0);
ALTER TABLE cinema.phong_chieu
    ADD CONSTRAINT ck_phong_chieu_suc_chua CHECK (suc_chua_thiet_ke > 0);
ALTER TABLE cinema.ghe
    ADD CONSTRAINT ck_ghe_vi_tri CHECK (vi_tri_trong_hang > 0);
ALTER TABLE cinema.suat_chieu
    ADD CONSTRAINT ck_suat_chieu_thoi_luong CHECK (thoi_luong_ap_dung > 0),
    ADD CONSTRAINT ck_suat_chieu_trang_thai CHECK (trang_thai IN ('DA_LEN_LICH','DA_KET_THUC','DA_HUY'));
ALTER TABLE cinema.bang_gia
    ADD CONSTRAINT ck_bang_gia_don_gia CHECK (don_gia > 0),
    ADD CONSTRAINT ck_bang_gia_khung_gio CHECK (gio_den > gio_tu),
    ADD CONSTRAINT ck_bang_gia_hieu_luc CHECK (hieu_luc_den >= hieu_luc_tu);
ALTER TABLE cinema.nhan_vien
    ADD CONSTRAINT ck_nhan_vien_luong CHECK (luong >= 0),
    ADD CONSTRAINT ck_nhan_vien_khong_tu_quan_ly CHECK (ma_quan_ly <> ma_tai_khoan),
    ADD CONSTRAINT ck_nhan_vien_cccd CHECK (cccd ~ '^[0-9]{12}$');
ALTER TABLE cinema.ca_truc
    ADD CONSTRAINT ck_ca_truc_thoi_gian CHECK (ket_thuc > bat_dau);
ALTER TABLE cinema.khuyen_mai
    ADD CONSTRAINT ck_khuyen_mai_thoi_gian CHECK (ket_thuc > bat_dau),
    ADD CONSTRAINT ck_khuyen_mai_don_toi_thieu CHECK (gia_tri_don_toi_thieu >= 0),
    ADD CONSTRAINT ck_khuyen_mai_gioi_han CHECK (gioi_han_luot_dung >= 0);
ALTER TABLE cinema.chi_nhanh_ban_san_pham
    ADD CONSTRAINT ck_ban_san_pham_gia CHECK (gia_ban > 0),
    ADD CONSTRAINT ck_ban_san_pham_ton CHECK (so_luong_ton >= 0);
ALTER TABLE cinema.voucher
    ADD CONSTRAINT ck_voucher_kieu_giam CHECK (kieu_giam IN ('PHAN_TRAM','SO_TIEN')),
    ADD CONSTRAINT ck_voucher_gia_tri CHECK (gia_tri_giam > 0),
    ADD CONSTRAINT ck_voucher_ti_le CHECK (kieu_giam <> 'PHAN_TRAM' OR gia_tri_giam <= 100),
    ADD CONSTRAINT ck_voucher_muc_giam CHECK (muc_giam_toi_da > 0);
ALTER TABLE cinema.coupon
    ADD CONSTRAINT ck_coupon_so_qua CHECK (so_luong_qua_tang > 0);
ALTER TABLE cinema.don_hang
    ADD CONSTRAINT ck_don_hang_han CHECK (
        han_thanh_toan > thoi_diem_tao AND han_thanh_toan <= thoi_diem_tao + interval '5 minutes'
    ),
    ADD CONSTRAINT ck_don_hang_tien_giam CHECK (tien_giam_ap_dung >= 0);
ALTER TABLE cinema.dat_ghe
    ADD CONSTRAINT ck_dat_ghe_so_thu_tu CHECK (so_thu_tu > 0),
    ADD CONSTRAINT ck_dat_ghe_han_giu CHECK (
        han_giu >= thoi_diem_giu AND han_giu <= thoi_diem_giu + interval '5 minutes'
    ),
    ADD CONSTRAINT ck_dat_ghe_gia_ve CHECK (don_gia_ve > 0),
    ADD CONSTRAINT ck_dat_ghe_trang_thai CHECK (trang_thai IN ('DANG_GIU','DA_CHOT','DA_GIAI_PHONG'));
ALTER TABLE cinema.gom_san_pham
    ADD CONSTRAINT ck_gom_san_pham_so_luong CHECK (so_luong > 0),
    ADD CONSTRAINT ck_gom_san_pham_gia CHECK (don_gia_tai_dat > 0);
ALTER TABLE cinema.thanh_toan
    ADD CONSTRAINT ck_thanh_toan_so_tien CHECK (so_tien >= 0),
    ADD CONSTRAINT ck_thanh_toan_xac_nhan CHECK (
        (trang_thai IN ('THANH_CONG','DA_HOAN_TIEN')) = (thoi_diem_xac_nhan IS NOT NULL)
        AND (thoi_diem_xac_nhan IS NULL OR thoi_diem_xac_nhan >= thoi_diem_tao)
    ),
    ADD CONSTRAINT ck_thanh_toan_hoan CHECK (
        CASE WHEN trang_thai = 'DA_HOAN_TIEN' THEN
            so_tien_hoan IS NOT NULL AND so_tien_hoan = so_tien
            AND thoi_diem_hoan IS NOT NULL AND thoi_diem_hoan >= thoi_diem_xac_nhan
        ELSE thoi_diem_hoan IS NULL AND COALESCE(so_tien_hoan,0) = 0 END
    );
ALTER TABLE cinema.danh_gia
    ADD CONSTRAINT ck_danh_gia_diem CHECK (diem BETWEEN 1 AND 5);
ALTER TABLE cinema.lich_su_diem
    ADD CONSTRAINT ck_lich_su_diem_loai_va_dau CHECK (
        (loai_giao_dich = 'TICH_DIEM' AND so_diem_thay_doi > 0)
        OR (loai_giao_dich = 'THU_HOI_DIEM' AND so_diem_thay_doi < 0)
    );

-- Các ràng buộc không phù hợp với CHECK: khóa tham chiếu ghép, khóa loại trừ, chỉ mục duy nhất.
ALTER TABLE cinema.suat_chieu
    ADD CONSTRAINT uq_suat_chieu_suat_phong UNIQUE (ma_suat, ma_phong),
    ADD CONSTRAINT fk_suat_chieu_dinh_dang_phim FOREIGN KEY (ma_phim, dinh_dang)
        REFERENCES cinema.dinh_dang_co_the_co(ma_phim, dinh_dang_co_the_co) ON UPDATE CASCADE ON DELETE NO ACTION,
    ADD CONSTRAINT fk_suat_chieu_dinh_dang_phong FOREIGN KEY (ma_phong, dinh_dang)
        REFERENCES cinema.dinh_dang_ho_tro(ma_phong, dinh_dang_ho_tro) ON UPDATE CASCADE ON DELETE NO ACTION;
ALTER TABLE cinema.don_hang
    ADD CONSTRAINT uq_don_hang_don_suat UNIQUE (ma_don, ma_suat);
ALTER TABLE cinema.dat_ghe
    ADD CONSTRAINT fk_dat_ghe_don_suat FOREIGN KEY (ma_don, ma_suat)
        REFERENCES cinema.don_hang(ma_don, ma_suat) ON UPDATE CASCADE ON DELETE NO ACTION,
    ADD CONSTRAINT fk_dat_ghe_suat_phong FOREIGN KEY (ma_suat, ma_phong)
        REFERENCES cinema.suat_chieu(ma_suat, ma_phong) ON DELETE NO ACTION;

-- Nửa mở: suất tiếp theo bắt đầu đúng khi kết thúc 15 phút vệ sinh thì hợp lệ.
-- Dùng mốc UTC để tạo biểu thức bất biến, không phụ thuộc TimeZone của phiên.
ALTER TABLE cinema.suat_chieu
    ADD CONSTRAINT ex_suat_chieu_phong_khoang
    EXCLUDE USING gist (
        ma_phong WITH =,
        tsrange(
            thoi_diem_bat_dau AT TIME ZONE 'UTC',
            (thoi_diem_bat_dau AT TIME ZONE 'UTC') + make_interval(mins => thoi_luong_ap_dung + 15),
            '[)'
        ) WITH &&
    ) WHERE (trang_thai <> 'DA_HUY');

-- Giữ ghế là khoảng nửa mở có hạn. Ghế đã chốt tiếp tục chiếm trong suất đó.
-- Giữ hết hạn tự hết hiệu lực khi xét khoảng mới, không cần now() trong chỉ mục.
ALTER TABLE cinema.dat_ghe
    ADD CONSTRAINT ex_dat_ghe_khoang_hieu_luc
    EXCLUDE USING gist (
        ma_suat WITH =, ma_phong WITH =, so_ghe WITH =,
        (tstzrange(thoi_diem_giu,
            CASE WHEN trang_thai = 'DA_CHOT' THEN NULL::timestamptz ELSE han_giu END,
            '[)')) WITH &&
    ) WHERE (trang_thai IN ('DANG_GIU','DA_CHOT'));

CREATE UNIQUE INDEX ux_thanh_toan_mot_lan_thu
    ON cinema.thanh_toan(ma_don) WHERE trang_thai = 'THANH_CONG';
ALTER TABLE cinema.lich_su_diem
    ADD CONSTRAINT uq_lich_su_diem_don_loai UNIQUE (ma_don, loai_giao_dich);

-- Hai thuộc tính dẫn xuất: tính từ nguồn, không tạo cột bộ đếm.
CREATE VIEW cinema.v_diem_thanh_vien AS
SELECT t.ma_the, coalesce(sum(l.so_diem_thay_doi), 0) AS diem_tich_luy
FROM cinema.the_thanh_vien t
LEFT JOIN cinema.lich_su_diem l USING (ma_the)
GROUP BY t.ma_the;

-- Theo quy ước BTL1: đếm đơn đang DA_XAC_NHAN, không đếm đơn đang giữ hay đã hủy.
CREATE VIEW cinema.v_luot_khuyen_mai AS
SELECT k.ma_khuyen_mai, count(d.ma_don) AS so_luot_da_dung
FROM cinema.khuyen_mai k
LEFT JOIN cinema.don_hang d ON d.ma_khuyen_mai = k.ma_khuyen_mai
                          AND d.trang_thai = 'DA_XAC_NHAN'
GROUP BY k.ma_khuyen_mai;
