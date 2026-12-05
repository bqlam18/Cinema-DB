-- CHECK 08 của Trang. Có thể cài lại trên database đã có dữ liệu.
DO $install_check$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'cinema.ve'::regclass AND conname = 'ck_ve_trang_thai_soat'
    ) THEN
        ALTER TABLE cinema.ve
            ADD CONSTRAINT ck_ve_trang_thai_soat CHECK (
                (trang_thai <> 'DA_SU_DUNG' OR thoi_diem_soat IS NOT NULL)
                AND (trang_thai <> 'CHUA_SU_DUNG' OR thoi_diem_soat IS NULL)
                AND (thoi_diem_soat IS NULL OR thoi_diem_soat >= thoi_diem_phat_hanh)
            );
    END IF;
END;
$install_check$;
