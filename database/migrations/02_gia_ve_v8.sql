-- Hàm phụ trợ bán vé trích từ bộ v8.
BEGIN;

-- 2.4.2: Tìm đúng một bảng giá cho ghế tại suất. Ngày lễ là cờ do quản trị cung cấp.
-- Giá trả về là giá catalog: chỉ dùng khi tạo dòng đặt mới, không tính lại đơn cũ.
CREATE OR REPLACE FUNCTION cinema.fn_tim_gia_ve(
    p_ma_suat text, p_so_ghe text, p_ngay_le boolean DEFAULT false
)
RETURNS TABLE (ma_gia varchar(20), don_gia numeric)
LANGUAGE plpgsql STABLE AS $$
DECLARE
    v_suat record;
    v_ngay date;
    v_gio time;
    v_nhom_ngay text;
    r record;
BEGIN
    SELECT s.dinh_dang,s.trang_thai AS tt_suat,p.ma_chi_nhanh,g.loai_ghe,g.tinh_trang_vat_ly,
           s.thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh' AS lich_vn
    INTO v_suat
    FROM cinema.suat_chieu s JOIN cinema.phong_chieu p USING (ma_phong)
    JOIN cinema.ghe g ON g.ma_phong=p.ma_phong AND g.so_ghe=p_so_ghe
    WHERE s.ma_suat=p_ma_suat;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE='P0002', MESSAGE='Không tìm thấy suất hoặc ghế trong phòng.';
    END IF;
    IF v_suat.tt_suat='DA_HUY' OR v_suat.tinh_trang_vat_ly <> 'SU_DUNG_DUOC' THEN
        RAISE EXCEPTION USING ERRCODE='P2004', MESSAGE='Suất hoặc ghế không đủ điều kiện áp giá.';
    END IF;
    v_ngay := v_suat.lich_vn::date;
    v_gio := v_suat.lich_vn::time;
    IF p_ngay_le THEN v_nhom_ngay := 'NGAY_LE';
    ELSIF extract(isodow FROM v_ngay) >= 6 THEN v_nhom_ngay := 'CUOI_TUAN';
    ELSE v_nhom_ngay := 'NGAY_THUONG';
    END IF;
    FOR r IN
        SELECT b.ma_gia,b.don_gia FROM cinema.bang_gia b
        WHERE b.ma_chi_nhanh=v_suat.ma_chi_nhanh AND b.loai_ghe=v_suat.loai_ghe
          AND b.dinh_dang=v_suat.dinh_dang AND b.nhom_ngay=v_nhom_ngay
          AND v_ngay BETWEEN b.hieu_luc_tu AND b.hieu_luc_den
          AND b.gio_tu <= v_gio AND v_gio < b.gio_den
    LOOP
        IF ma_gia IS NOT NULL THEN
            RAISE EXCEPTION USING ERRCODE='P2004', MESSAGE='Có nhiều bảng giá cùng áp dụng.';
        END IF;
        ma_gia := r.ma_gia;
        don_gia := r.don_gia;
    END LOOP;
    IF ma_gia IS NULL THEN
        RAISE EXCEPTION USING ERRCODE='P2004', MESSAGE='Chưa có bảng giá áp dụng.';
    END IF;
    RETURN NEXT;
END
$$;

CREATE OR REPLACE FUNCTION cinema_web.gia_ve_hien_thi(p_ma_suat text, p_so_ghe text)
RETURNS numeric LANGUAGE plpgsql STABLE AS $$
BEGIN
    RETURN (SELECT g.don_gia FROM cinema.fn_tim_gia_ve(p_ma_suat, p_so_ghe) g);
EXCEPTION WHEN SQLSTATE 'P2004' THEN
    RETURN NULL;
END;
$$;

COMMIT;
