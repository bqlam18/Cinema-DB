-- Nâng một bản sao đã có 30 bảng gốc hoặc 35 bảng v8 trước khi chỉnh.
-- Chỉ chạy một lần; lỗi ở bất kỳ bước nào thì toàn bộ migration rollback.
BEGIN;
SET LOCAL search_path TO cinema, public;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';
DO $guard$
BEGIN
    IF to_regclass('cinema.suat_chieu') IS NULL THEN
        RAISE EXCEPTION 'Không có cấu trúc cũ. Dùng 01_tao_bang_v8.sql cho DB trống.';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = 'cinema.suat_chieu'::regclass AND conname = 'ex_suat_chieu_phong_khoang') THEN
        RAISE EXCEPTION 'DB đã có ràng buộc của bản v8 đã đồng bộ.';
    END IF;
END
$guard$;

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;
ALTER TABLE cinema.suat_chieu ADD COLUMN IF NOT EXISTS long_tieng varchar(50);
ALTER TABLE cinema.dat_ghe ADD COLUMN ma_suat varchar(20);
UPDATE cinema.dat_ghe g SET ma_suat = d.ma_suat
FROM cinema.don_hang d WHERE d.ma_don = g.ma_don;
ALTER TABLE cinema.dat_ghe ALTER COLUMN ma_suat SET NOT NULL;

COMMENT ON COLUMN cinema.suat_chieu.long_tieng IS 'Ngôn ngữ lồng tiếng, NULL nếu chiếu bản gốc.';
COMMENT ON COLUMN cinema.dat_ghe.ma_suat IS 'Cột kỹ thuật cho ràng buộc loại trừ; khóa ngoại ghép bảo đảm trùng mã suất của đơn.';

CREATE TABLE IF NOT EXISTS cinema.phim_dinh_dang (
    ma_phim varchar(20),
    dinh_dang varchar(30),
    CONSTRAINT pk_phim_dinh_dang PRIMARY KEY (ma_phim, dinh_dang),
    CONSTRAINT fk_phim_dinh_dang_1 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim(ma_phim) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.phim_dinh_dang IS 'Định dạng phát hành của phim (thuộc tính đa trị, EERD v8).';

CREATE TABLE IF NOT EXISTS cinema.suat_chieu_phu_de (
    ma_suat varchar(20),
    ngon_ngu_phu_de varchar(50),
    CONSTRAINT pk_suat_chieu_phu_de PRIMARY KEY (ma_suat, ngon_ngu_phu_de),
    CONSTRAINT fk_suat_chieu_phu_de_1 FOREIGN KEY (ma_suat)
        REFERENCES cinema.suat_chieu(ma_suat) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.suat_chieu_phu_de IS 'Danh sách ngôn ngữ phụ đề của suất (thuộc tính đa trị).';

CREATE TABLE IF NOT EXISTS cinema.khuyen_mai_ap_dung_phim (
    ma_khuyen_mai varchar(20),
    ma_phim varchar(20),
    CONSTRAINT pk_khuyen_mai_ap_dung_phim PRIMARY KEY (ma_khuyen_mai, ma_phim),
    CONSTRAINT fk_khuyen_mai_ap_dung_phim_1 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai(ma_khuyen_mai) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_khuyen_mai_ap_dung_phim_2 FOREIGN KEY (ma_phim)
        REFERENCES cinema.phim(ma_phim) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.khuyen_mai_ap_dung_phim IS 'Danh sách giới hạn phim; không có dòng nghĩa là không giới hạn phim.';

CREATE TABLE IF NOT EXISTS cinema.khuyen_mai_ap_dung_chi_nhanh (
    ma_khuyen_mai varchar(20),
    ma_chi_nhanh varchar(20),
    CONSTRAINT pk_khuyen_mai_ap_dung_chi_nhanh PRIMARY KEY (ma_khuyen_mai, ma_chi_nhanh),
    CONSTRAINT fk_khuyen_mai_ap_dung_chi_nhanh_1 FOREIGN KEY (ma_khuyen_mai)
        REFERENCES cinema.khuyen_mai(ma_khuyen_mai) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_khuyen_mai_ap_dung_chi_nhanh_2 FOREIGN KEY (ma_chi_nhanh)
        REFERENCES cinema.chi_nhanh(ma_chi_nhanh) ON UPDATE CASCADE ON DELETE NO ACTION
);
COMMENT ON TABLE cinema.khuyen_mai_ap_dung_chi_nhanh IS 'Danh sách rạp được phép; chưa chọn rạp thì mã không áp dụng.';

CREATE TABLE IF NOT EXISTS cinema.lich_su_diem (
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

-- Bản v8 cũ dùng tên PostgreSQL tự đặt cho 5 bảng mới. Đổi tên để cùng tài liệu.
DO $norm$
DECLARE r record;
BEGIN
    FOR r IN SELECT * FROM (VALUES
        ('phim_dinh_dang','phim_dinh_dang_pkey','pk_phim_dinh_dang'),
        ('phim_dinh_dang','phim_dinh_dang_ma_phim_fkey','fk_phim_dinh_dang_1'),
        ('suat_chieu_phu_de','suat_chieu_phu_de_pkey','pk_suat_chieu_phu_de'),
        ('suat_chieu_phu_de','suat_chieu_phu_de_ma_suat_fkey','fk_suat_chieu_phu_de_1'),
        ('khuyen_mai_ap_dung_phim','khuyen_mai_ap_dung_phim_pkey','pk_khuyen_mai_ap_dung_phim'),
        ('khuyen_mai_ap_dung_phim','khuyen_mai_ap_dung_phim_ma_khuyen_mai_fkey','fk_khuyen_mai_ap_dung_phim_1'),
        ('khuyen_mai_ap_dung_phim','khuyen_mai_ap_dung_phim_ma_phim_fkey','fk_khuyen_mai_ap_dung_phim_2'),
        ('khuyen_mai_ap_dung_chi_nhanh','khuyen_mai_ap_dung_chi_nhanh_pkey','pk_khuyen_mai_ap_dung_chi_nhanh'),
        ('khuyen_mai_ap_dung_chi_nhanh','khuyen_mai_ap_dung_chi_nhanh_ma_khuyen_mai_fkey','fk_khuyen_mai_ap_dung_chi_nhanh_1'),
        ('khuyen_mai_ap_dung_chi_nhanh','khuyen_mai_ap_dung_chi_nhanh_ma_chi_nhanh_fkey','fk_khuyen_mai_ap_dung_chi_nhanh_2'),
        ('lich_su_diem','lich_su_diem_pkey','pk_lich_su_diem'),
        ('lich_su_diem','lich_su_diem_ma_the_fkey','fk_lich_su_diem_1'),
        ('lich_su_diem','lich_su_diem_ma_don_fkey','fk_lich_su_diem_2')
    ) AS x(bang, cu, moi)
    LOOP
        IF EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = to_regclass('cinema.' || r.bang) AND conname = r.cu) THEN
            EXECUTE format('ALTER TABLE cinema.%I RENAME CONSTRAINT %I TO %I', r.bang, r.cu, r.moi);
        END IF;
    END LOOP;
END
$norm$;
ALTER TABLE cinema.lich_su_diem DROP CONSTRAINT IF EXISTS lich_su_diem_so_diem_thay_doi_check;

-- Giữ thông tin các định dạng đã được lên lịch. Không suy diễn khả năng mới của phòng.
INSERT INTO cinema.phim_dinh_dang (ma_phim, dinh_dang)
SELECT DISTINCT ma_phim, dinh_dang FROM cinema.suat_chieu ON CONFLICT DO NOTHING;

-- Lưu nguyên văn mọi giá trị ngôn ngữ cũ trước khi bỏ cột cũ khỏi mapping.
-- Chỉ chuyển diễn giải rõ ràng; 'Tiếng Việt' không tự động nghĩa là lồng tiếng.
DO $ngon_ngu$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns
               WHERE table_schema='cinema' AND table_name='suat_chieu' AND column_name='ngon_ngu_trinh_chieu') THEN
        CREATE SCHEMA IF NOT EXISTS cinema_legacy;
        CREATE TABLE cinema_legacy.suat_chieu_ngon_ngu_cu AS
        SELECT ma_suat, ngon_ngu_trinh_chieu
        FROM cinema.suat_chieu WHERE ngon_ngu_trinh_chieu IS NOT NULL;

        INSERT INTO cinema.suat_chieu_phu_de (ma_suat, ngon_ngu_phu_de)
        SELECT ma_suat,
               CASE WHEN lower(btrim(ngon_ngu)) = 'việt' THEN 'Tiếng Việt' ELSE btrim(ngon_ngu) END
        FROM (
            SELECT ma_suat, substring(btrim(ngon_ngu_trinh_chieu) FROM '(?i)^phụ đề[[:space:]]+(.+)$') AS ngon_ngu
            FROM cinema.suat_chieu
        ) cu WHERE NULLIF(btrim(ngon_ngu),'') IS NOT NULL
        ON CONFLICT DO NOTHING;

        UPDATE cinema.suat_chieu
        SET long_tieng = btrim(substring(btrim(ngon_ngu_trinh_chieu) FROM '(?i)^lồng tiếng[[:space:]]+(.+)$'))
        WHERE long_tieng IS NULL AND ngon_ngu_trinh_chieu ~* '^lồng tiếng[[:space:]]+[^[:space:]]';
        ALTER TABLE cinema.suat_chieu DROP COLUMN ngon_ngu_trinh_chieu;
    END IF;
END
$ngon_ngu$;

ALTER TABLE cinema.phim ALTER COLUMN trang_thai SET NOT NULL;
ALTER TABLE cinema.the_loai ALTER COLUMN ten_the_loai SET NOT NULL;
ALTER TABLE cinema.vi_tri_cong_viec ALTER COLUMN ten_vi_tri SET NOT NULL;
ALTER TABLE cinema.khuyen_mai ALTER COLUMN ten SET NOT NULL;
ALTER TABLE cinema.ghe ALTER COLUMN loai_ghe SET NOT NULL;
ALTER TABLE cinema.ghe ALTER COLUMN tinh_trang_vat_ly SET NOT NULL;
ALTER TABLE cinema.suat_chieu ALTER COLUMN trang_thai SET NOT NULL;
ALTER TABLE cinema.the_thanh_vien ALTER COLUMN trang_thai SET NOT NULL;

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
    ADD CONSTRAINT ck_dat_ghe_so_dong CHECK (so_dong > 0),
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
        REFERENCES cinema.phim_dinh_dang(ma_phim, dinh_dang) ON UPDATE CASCADE ON DELETE NO ACTION,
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
CREATE OR REPLACE VIEW cinema.v_diem_thanh_vien AS
SELECT t.ma_the, coalesce(sum(l.so_diem_thay_doi), 0) AS diem_tich_luy
FROM cinema.the_thanh_vien t
LEFT JOIN cinema.lich_su_diem l USING (ma_the)
GROUP BY t.ma_the;

-- Theo quy ước BTL1: đếm đơn đang DA_XAC_NHAN, không đếm đơn đang giữ hay đã hủy.
CREATE OR REPLACE VIEW cinema.v_luot_khuyen_mai AS
SELECT k.ma_khuyen_mai, count(d.ma_don) AS so_luot_da_dung
FROM cinema.khuyen_mai k
LEFT JOIN cinema.don_hang d ON d.ma_khuyen_mai = k.ma_khuyen_mai
                          AND d.trang_thai = 'DA_XAC_NHAN'
GROUP BY k.ma_khuyen_mai;

-- Không ghi đè dữ liệu nghiệp vụ, không áp phạm vi mã cũ hoặc tích lại điểm.
COMMIT;
