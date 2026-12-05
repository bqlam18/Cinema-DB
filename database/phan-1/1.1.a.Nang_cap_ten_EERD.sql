-- Đổi tên tại chỗ theo EERD_V8. Chạy kèm bộ routine mới qua app.manage install.
DO $doi_ten$
BEGIN
    IF to_regclass('cinema.phim_dinh_dang') IS NOT NULL THEN
        ALTER TABLE cinema.phim_dinh_dang RENAME TO dinh_dang_co_the_co;
        ALTER TABLE cinema.dinh_dang_co_the_co RENAME COLUMN dinh_dang TO dinh_dang_co_the_co;
        ALTER TABLE cinema.dinh_dang_co_the_co RENAME CONSTRAINT pk_phim_dinh_dang TO pk_dinh_dang_co_the_co;
        ALTER TABLE cinema.dinh_dang_co_the_co RENAME CONSTRAINT fk_phim_dinh_dang_1 TO fk_dinh_dang_co_the_co_1;
    END IF;

    IF to_regclass('cinema.suat_chieu_phu_de') IS NOT NULL THEN
        ALTER TABLE cinema.suat_chieu_phu_de RENAME TO phu_de;
        ALTER TABLE cinema.phu_de RENAME COLUMN ngon_ngu_phu_de TO phu_de;
        ALTER TABLE cinema.phu_de RENAME CONSTRAINT pk_suat_chieu_phu_de TO pk_phu_de;
        ALTER TABLE cinema.phu_de RENAME CONSTRAINT fk_suat_chieu_phu_de_1 TO fk_phu_de_1;
    END IF;

    IF to_regclass('cinema.khuyen_mai_ap_dung_phim') IS NOT NULL THEN
        ALTER TABLE cinema.khuyen_mai_ap_dung_phim RENAME TO ap_dung_phim;
        ALTER TABLE cinema.ap_dung_phim RENAME CONSTRAINT pk_khuyen_mai_ap_dung_phim TO pk_ap_dung_phim;
        ALTER TABLE cinema.ap_dung_phim RENAME CONSTRAINT fk_khuyen_mai_ap_dung_phim_1 TO fk_ap_dung_phim_1;
        ALTER TABLE cinema.ap_dung_phim RENAME CONSTRAINT fk_khuyen_mai_ap_dung_phim_2 TO fk_ap_dung_phim_2;
    END IF;

    IF to_regclass('cinema.khuyen_mai_ap_dung_chi_nhanh') IS NOT NULL THEN
        ALTER TABLE cinema.khuyen_mai_ap_dung_chi_nhanh RENAME TO ap_dung_chi_nhanh;
        ALTER TABLE cinema.ap_dung_chi_nhanh RENAME CONSTRAINT pk_khuyen_mai_ap_dung_chi_nhanh TO pk_ap_dung_chi_nhanh;
        ALTER TABLE cinema.ap_dung_chi_nhanh RENAME CONSTRAINT fk_khuyen_mai_ap_dung_chi_nhanh_1 TO fk_ap_dung_chi_nhanh_1;
        ALTER TABLE cinema.ap_dung_chi_nhanh RENAME CONSTRAINT fk_khuyen_mai_ap_dung_chi_nhanh_2 TO fk_ap_dung_chi_nhanh_2;
    END IF;

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'cinema' AND table_name = 'dat_ghe' AND column_name = 'so_dong'
    ) THEN
        ALTER TABLE cinema.dat_ghe RENAME COLUMN so_dong TO so_thu_tu;
        IF EXISTS (
            SELECT 1 FROM pg_constraint
            WHERE conrelid = 'cinema.dat_ghe'::regclass AND conname = 'ck_dat_ghe_so_dong'
        ) THEN
            ALTER TABLE cinema.dat_ghe RENAME CONSTRAINT ck_dat_ghe_so_dong TO ck_dat_ghe_so_thu_tu;
        END IF;
    END IF;

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'cinema' AND table_name = 've' AND column_name = 'so_dong'
    ) THEN
        ALTER TABLE cinema.ve RENAME COLUMN so_dong TO so_thu_tu;
    END IF;
END;
$doi_ten$;
