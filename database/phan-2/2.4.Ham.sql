-- 2.4. Hai hàm của Trang.

-- 2.4.a. Tổng tiền đơn với giá dòng đã lưu, bao gồm giảm giá đã áp dụng.
CREATE OR REPLACE FUNCTION cinema.fn_tinh_tong_tien_don(
    p_ma_don varchar,
    p_luc timestamptz DEFAULT statement_timestamp()
)
RETURNS TABLE (tien_ve numeric, tien_san_pham numeric, tam_tinh numeric, tien_giam numeric, tong_phai_tra numeric)
LANGUAGE plpgsql STABLE
AS $$
DECLARE
    v_don cinema.don_hang%ROWTYPE;
    r_ghe record;
    r_sp record;
BEGIN
    IF NULLIF(btrim(p_ma_don), '') IS NULL OR p_luc IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Cần mã đơn và thời điểm kiểm tra.';
    END IF;
    SELECT * INTO v_don FROM cinema.don_hang AS dh WHERE dh.ma_don = btrim(p_ma_don);
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Không tìm thấy đơn hàng.';
    END IF;
    IF v_don.trang_thai NOT IN ('DA_XAC_NHAN', 'CHO_THANH_TOAN')
       OR (v_don.trang_thai = 'CHO_THANH_TOAN' AND (p_luc < v_don.thoi_diem_tao OR p_luc >= v_don.han_thanh_toan)) THEN
        RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Chỉ tính đơn đã xác nhận hoặc đang chờ còn hạn.';
    END IF;

    tien_ve := 0;
    tien_san_pham := 0;
    FOR r_ghe IN
        SELECT dg.don_gia_ve, dg.trang_thai, dg.thoi_diem_giu, dg.han_giu
        FROM cinema.dat_ghe AS dg WHERE dg.ma_don = v_don.ma_don ORDER BY dg.so_thu_tu
    LOOP
        IF v_don.trang_thai = 'DA_XAC_NHAN' AND r_ghe.trang_thai = 'DA_CHOT' THEN
            tien_ve := tien_ve + r_ghe.don_gia_ve;
        ELSIF v_don.trang_thai = 'CHO_THANH_TOAN' AND r_ghe.trang_thai = 'DANG_GIU'
              AND r_ghe.thoi_diem_giu <= p_luc AND p_luc < r_ghe.han_giu THEN
            tien_ve := tien_ve + r_ghe.don_gia_ve;
        END IF;
    END LOOP;
    FOR r_sp IN
        SELECT gsp.so_luong, gsp.don_gia_tai_dat FROM cinema.gom_san_pham AS gsp WHERE gsp.ma_don = v_don.ma_don
    LOOP
        tien_san_pham := tien_san_pham + r_sp.so_luong * r_sp.don_gia_tai_dat;
    END LOOP;

    tam_tinh := tien_ve + tien_san_pham;
    tien_giam := coalesce(v_don.tien_giam_ap_dung, 0);
    IF tien_giam > tam_tinh THEN
        tien_giam := tam_tinh;
    ELSIF tien_giam < 0 THEN
        tien_giam := 0;
    END IF;
    tong_phai_tra := tam_tinh - tien_giam;
    RETURN NEXT;
END;
$$;

-- 2.4.b. Sơ đồ ghế của Trang. Dùng ma_suat trên dat_ghe theo khóa ghép v8.
CREATE OR REPLACE FUNCTION cinema.fn_so_do_ghe_suat_chieu(
    p_ma_suat varchar,
    p_luc timestamptz DEFAULT statement_timestamp()
)
RETURNS TABLE (so_ghe varchar, hang_ghe varchar, vi_tri_trong_hang smallint, loai_ghe varchar, trang_thai_ghe varchar)
LANGUAGE plpgsql STABLE
AS $$
DECLARE
    v_ma_suat cinema.suat_chieu.ma_suat%TYPE;
    v_ma_phong cinema.suat_chieu.ma_phong%TYPE;
    r_ghe record;
BEGIN
    IF NULLIF(btrim(p_ma_suat), '') IS NULL OR p_luc IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Cần mã suất và thời điểm kiểm tra.';
    END IF;
    SELECT sc.ma_suat, sc.ma_phong INTO v_ma_suat, v_ma_phong
    FROM cinema.suat_chieu AS sc WHERE sc.ma_suat = btrim(p_ma_suat);
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Không tìm thấy suất chiếu.';
    END IF;

    FOR r_ghe IN
        SELECT g.so_ghe, g.hang_ghe, g.vi_tri_trong_hang, g.loai_ghe, g.tinh_trang_vat_ly
        FROM cinema.ghe AS g WHERE g.ma_phong = v_ma_phong ORDER BY g.hang_ghe, g.vi_tri_trong_hang
    LOOP
        so_ghe := r_ghe.so_ghe;
        hang_ghe := r_ghe.hang_ghe;
        vi_tri_trong_hang := r_ghe.vi_tri_trong_hang;
        loai_ghe := r_ghe.loai_ghe;

        IF r_ghe.tinh_trang_vat_ly IS DISTINCT FROM 'SU_DUNG_DUOC' THEN
            trang_thai_ghe := 'KHONG_KHA_DUNG';
        ELSIF EXISTS (
            SELECT 1 FROM cinema.dat_ghe AS dg JOIN cinema.don_hang AS dh ON dh.ma_don = dg.ma_don
            WHERE dg.ma_suat = v_ma_suat AND dg.ma_phong = v_ma_phong AND dg.so_ghe = r_ghe.so_ghe
              AND dg.trang_thai = 'DA_CHOT' AND dh.trang_thai = 'DA_XAC_NHAN'
        ) THEN
            trang_thai_ghe := 'DA_BAN';
        ELSIF EXISTS (
            SELECT 1 FROM cinema.dat_ghe AS dg JOIN cinema.don_hang AS dh ON dh.ma_don = dg.ma_don
            WHERE dg.ma_suat = v_ma_suat AND dg.ma_phong = v_ma_phong AND dg.so_ghe = r_ghe.so_ghe
              AND dg.trang_thai = 'DANG_GIU' AND dh.trang_thai = 'CHO_THANH_TOAN'
              AND dg.thoi_diem_giu <= p_luc AND p_luc < dg.han_giu
              AND dh.thoi_diem_tao <= p_luc AND p_luc < dh.han_thanh_toan
        ) THEN
            trang_thai_ghe := 'DANG_GIU';
        ELSE
            trang_thai_ghe := 'TRONG';
        END IF;

        RETURN NEXT;
    END LOOP;
END;
$$;
