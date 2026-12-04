-- BTL2 mục 2.3 và 2.4. Các ví dụ gọi có trong 11_demo_phan_2.sql.
BEGIN;

-- 2.3.1: Thống kê khoản thu chưa hoàn theo thời điểm xác nhận thanh toán.
-- Ngày cuối được tính hết theo giờ Việt Nam; OUT jsonb phù hợp để API nhận một dòng.
CREATE OR REPLACE PROCEDURE cinema.sp_thong_ke_khoan_thu(
    IN p_tu_ngay date, IN p_den_ngay date, IN p_ma_chi_nhanh text, OUT ket_qua jsonb
)
LANGUAGE plpgsql AS $$
DECLARE
    v_tu timestamptz;
    v_den timestamptz;
    v_tong numeric := 0;
    v_dem bigint := 0;
    v_binh_quan numeric := NULL;
    v_items jsonb := '[]'::jsonb;
    r record;
BEGIN
    IF p_tu_ngay IS NULL OR p_den_ngay IS NULL OR NOT isfinite(p_tu_ngay)
       OR NOT isfinite(p_den_ngay) OR p_den_ngay < p_tu_ngay THEN
        RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Khoảng ngày thống kê không hợp lệ.';
    END IF;
    IF p_ma_chi_nhanh IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM cinema.chi_nhanh c WHERE c.ma_chi_nhanh=p_ma_chi_nhanh AND c.trang_thai='HOAT_DONG'
    ) THEN
        RAISE EXCEPTION USING ERRCODE='P0002', MESSAGE='Chi nhánh thống kê không tồn tại hoặc đã ngừng hoạt động.';
    END IF;

    v_tu := p_tu_ngay::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';
    v_den := (p_den_ngay+1)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';

    FOR r IN
        WITH thu_theo_rap AS (
            SELECT d.ma_chi_nhanh, sum(t.so_tien) AS tong, count(*) AS so_giao_dich
            FROM cinema.thanh_toan t JOIN cinema.don_hang d USING (ma_don)
            WHERE t.thoi_diem_xac_nhan >= v_tu AND t.thoi_diem_xac_nhan < v_den
              AND d.trang_thai = 'DA_XAC_NHAN' AND t.trang_thai = 'THANH_CONG'
              AND t.thoi_diem_hoan IS NULL AND coalesce(t.so_tien_hoan,0)=0
              AND (p_ma_chi_nhanh IS NULL OR d.ma_chi_nhanh=p_ma_chi_nhanh)
            GROUP BY d.ma_chi_nhanh
        )
        SELECT c.ma_chi_nhanh,c.ten_chi_nhanh,coalesce(t.tong,0) AS tong,
               coalesce(t.so_giao_dich,0) AS so_giao_dich, avg(coalesce(t.tong,0)) OVER () AS binh_quan
        FROM cinema.chi_nhanh c LEFT JOIN thu_theo_rap t USING (ma_chi_nhanh)
        WHERE c.trang_thai='HOAT_DONG' AND (p_ma_chi_nhanh IS NULL OR c.ma_chi_nhanh=p_ma_chi_nhanh)
        ORDER BY c.ma_chi_nhanh
    LOOP
        IF p_ma_chi_nhanh IS NULL THEN
            v_binh_quan := r.binh_quan;
        END IF;
        v_tong := v_tong + r.tong;
        v_dem := v_dem + r.so_giao_dich;
        v_items := v_items || jsonb_build_array(jsonb_build_object(
            'maChiNhanh',r.ma_chi_nhanh,'tenChiNhanh',r.ten_chi_nhanh,'tongThu',round(r.tong,2)::text,
            'soGiaoDich',r.so_giao_dich,'vuotBinhQuan',r.tong > v_binh_quan
        ));
    END LOOP;
    ket_qua := jsonb_build_object(
        'tuNgay',p_tu_ngay,'denNgay',p_den_ngay,'tongThu',round(v_tong,2)::text,
        'soGiaoDich',v_dem,'binhQuanMoiRap',round(v_binh_quan,2)::text,'items',v_items
    );
END
$$;

-- 2.3.2: Thống kê vé của các suất đã kết thúc trong một kỳ (kể cả suất chưa bán vé).
CREATE OR REPLACE PROCEDURE cinema.sp_thong_ke_soat_ve(
    IN p_ma_chi_nhanh text, IN p_tu_ngay date, IN p_den_ngay date, OUT ket_qua jsonb
)
LANGUAGE plpgsql AS $$
DECLARE
    v_tu timestamptz;
    v_den timestamptz;
    v_tong bigint := 0;
    v_da_soat bigint := 0;
    v_items jsonb := '[]'::jsonb;
    r record;
BEGIN
    IF p_tu_ngay IS NULL OR p_den_ngay IS NULL OR NOT isfinite(p_tu_ngay)
       OR NOT isfinite(p_den_ngay) OR p_den_ngay < p_tu_ngay THEN
        RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Khoảng ngày thống kê không hợp lệ.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM cinema.chi_nhanh c WHERE c.ma_chi_nhanh=p_ma_chi_nhanh) THEN
        RAISE EXCEPTION USING ERRCODE='P0002', MESSAGE='Không tìm thấy chi nhánh để thống kê vé.';
    END IF;
    v_tu := p_tu_ngay::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';
    v_den := (p_den_ngay+1)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';

    FOR r IN
        SELECT s.ma_suat,f.ten_phim,s.thoi_diem_bat_dau,count(v.ma_ve) AS phat_hanh,
               count(v.ma_ve) FILTER (WHERE v.trang_thai='DA_SU_DUNG') AS da_soat
        FROM cinema.suat_chieu s JOIN cinema.phong_chieu p USING (ma_phong)
        JOIN cinema.phim f USING (ma_phim)
        LEFT JOIN cinema.don_hang d ON d.ma_suat=s.ma_suat AND d.trang_thai='DA_XAC_NHAN'
        LEFT JOIN cinema.ve v ON v.ma_don=d.ma_don AND v.trang_thai <> 'DA_HUY'
        WHERE p.ma_chi_nhanh=p_ma_chi_nhanh AND s.trang_thai='DA_KET_THUC'
          AND s.thoi_diem_bat_dau >= v_tu AND s.thoi_diem_bat_dau < v_den
        GROUP BY s.ma_suat,f.ten_phim
        ORDER BY s.thoi_diem_bat_dau,s.ma_suat
    LOOP
        v_tong := v_tong + r.phat_hanh;
        v_da_soat := v_da_soat + r.da_soat;
        v_items := v_items || jsonb_build_array(jsonb_build_object(
            'maSuat',r.ma_suat,'tenPhim',r.ten_phim,'gioChieu',r.thoi_diem_bat_dau,
            'soVePhatHanh',r.phat_hanh,'soVeDaSoat',r.da_soat,
            'tiLeSoat',CASE WHEN r.phat_hanh=0 THEN NULL ELSE round(100.0*r.da_soat/r.phat_hanh,2) END
        ));
    END LOOP;
    ket_qua := jsonb_build_object('maChiNhanh',p_ma_chi_nhanh,'soVePhatHanh',v_tong,
                                   'soVeDaSoat',v_da_soat,'items',v_items);
END
$$;

-- 2.4.1: Tạm tính từ giá chốt trên từng dòng. Trả dự kiến hoặc tổng của đơn đã xác nhận.
CREATE OR REPLACE FUNCTION cinema.fn_tam_tinh_don(
    p_ma_don text, p_luc timestamptz DEFAULT statement_timestamp()
)
RETURNS TABLE (tien_ve numeric, tien_san_pham numeric, tam_tinh numeric)
LANGUAGE plpgsql STABLE AS $$
DECLARE
    v_don cinema.don_hang%ROWTYPE;
    r record;
BEGIN
    SELECT * INTO v_don FROM cinema.don_hang d WHERE d.ma_don=p_ma_don;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE='P0002', MESSAGE='Không tìm thấy đơn.';
    END IF;
    IF v_don.trang_thai NOT IN ('CHO_THANH_TOAN','DA_XAC_NHAN')
       OR (v_don.trang_thai='CHO_THANH_TOAN' AND
           (p_luc IS NULL OR p_luc < v_don.thoi_diem_tao OR p_luc >= v_don.han_thanh_toan)) THEN
        RAISE EXCEPTION USING ERRCODE='P2002', MESSAGE='Chỉ tính đơn đã xác nhận hoặc đang chờ còn hạn.';
    END IF;

    tien_ve := 0;
    tien_san_pham := 0;
    FOR r IN SELECT dg.don_gia_ve,dg.trang_thai,dg.thoi_diem_giu,dg.han_giu
             FROM cinema.dat_ghe dg WHERE dg.ma_don=p_ma_don
    LOOP
        IF (v_don.trang_thai='DA_XAC_NHAN' AND r.trang_thai='DA_CHOT')
           OR (v_don.trang_thai='CHO_THANH_TOAN' AND r.trang_thai='DANG_GIU'
               AND r.thoi_diem_giu <= p_luc AND p_luc < r.han_giu) THEN
            tien_ve := tien_ve + r.don_gia_ve;
        END IF;
    END LOOP;
    FOR r IN SELECT h.so_luong,h.don_gia_tai_dat FROM cinema.gom_san_pham h WHERE h.ma_don=p_ma_don
    LOOP
        tien_san_pham := tien_san_pham + r.so_luong*r.don_gia_tai_dat;
    END LOOP;
    tam_tinh := tien_ve + tien_san_pham;
    RETURN NEXT;
END
$$;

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

COMMIT;
