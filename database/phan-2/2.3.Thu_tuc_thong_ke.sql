-- 2.3. Hai thủ tục thống kê của Hậu v2. Bỏ chữ ký bản tích hợp cũ khi nâng cấp.
DROP PROCEDURE IF EXISTS cinema.sp_thong_ke_doanh_thu_phim(date, date, integer, varchar);
DROP PROCEDURE IF EXISTS cinema.sp_thong_ke_doanh_thu_chi_nhanh(date, date, numeric, varchar, varchar);

-- 2.3.a. Tiền vé trước ưu đãi và số vé theo phim, lọc theo ngày chiếu tại Việt Nam.
CREATE OR REPLACE PROCEDURE cinema.sp_thong_ke_doanh_thu_phim(
    IN p_tu_ngay date,
    IN p_den_ngay date,
    IN p_so_ve_toi_thieu integer,
    IN p_trang_thai varchar,
    OUT p_tong_ve integer,
    OUT p_tong_doanh_thu numeric,
    IN p_nguong_ban_chay integer DEFAULT 2
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_tu timestamptz;
    v_den timestamptz;
    v_rec record;
    v_xep_loai varchar;
BEGIN
    IF p_tu_ngay IS NULL OR p_den_ngay IS NULL OR NOT isfinite(p_tu_ngay)
       OR NOT isfinite(p_den_ngay) OR p_den_ngay < p_tu_ngay THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Khoảng ngày thống kê không hợp lệ.';
    END IF;
    IF p_so_ve_toi_thieu IS NULL OR p_so_ve_toi_thieu < 0 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số vé tối thiểu phải từ 0 trở lên.';
    END IF;
    IF p_trang_thai NOT IN ('SAP_CHIEU', 'DANG_CHIEU', 'NGUNG_CHIEU') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Trạng thái phim không hợp lệ.';
    END IF;
    IF p_nguong_ban_chay IS NULL OR p_nguong_ban_chay <= 0 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Ngưỡng bán chạy phải lớn hơn 0.';
    END IF;

    v_tu := p_tu_ngay::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';
    v_den := (p_den_ngay + 1)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';
    p_tong_ve := 0;
    p_tong_doanh_thu := 0;

    FOR v_rec IN
        SELECT p.ma_phim, p.ten_phim, count(DISTINCT sc.ma_suat) AS so_suat,
               count(dg.so_thu_tu) AS so_ve, coalesce(sum(dg.don_gia_ve), 0) AS doanh_thu_ve
        FROM cinema.phim AS p
        LEFT JOIN cinema.suat_chieu AS sc
          ON sc.ma_phim = p.ma_phim AND sc.trang_thai <> 'DA_HUY'
         AND sc.thoi_diem_bat_dau >= v_tu AND sc.thoi_diem_bat_dau < v_den
        LEFT JOIN cinema.don_hang AS dh ON dh.ma_suat = sc.ma_suat AND dh.trang_thai = 'DA_XAC_NHAN'
        LEFT JOIN cinema.dat_ghe AS dg ON dg.ma_don = dh.ma_don AND dg.trang_thai = 'DA_CHOT'
        WHERE p_trang_thai IS NULL OR p.trang_thai = p_trang_thai
        GROUP BY p.ma_phim, p.ten_phim
        HAVING count(dg.so_thu_tu) >= p_so_ve_toi_thieu
        ORDER BY doanh_thu_ve DESC, p.ma_phim
    LOOP
        p_tong_ve := p_tong_ve + v_rec.so_ve;
        p_tong_doanh_thu := p_tong_doanh_thu + v_rec.doanh_thu_ve;
        IF v_rec.so_ve = 0 THEN
            v_xep_loai := 'Chưa có vé';
        ELSIF v_rec.so_ve >= p_nguong_ban_chay THEN
            v_xep_loai := 'Bán chạy';
        ELSE
            v_xep_loai := 'Có doanh thu';
        END IF;
        RAISE NOTICE '% (%) | Suất: % | Vé: % | Tiền vé: % đồng | %',
            v_rec.ma_phim, v_rec.ten_phim, v_rec.so_suat, v_rec.so_ve, v_rec.doanh_thu_ve, v_xep_loai;
    END LOOP;
END;
$$;

-- 2.3.b. Khoản thu của chi nhánh theo ngày xác nhận thanh toán và JSONB cho BE.
CREATE OR REPLACE PROCEDURE cinema.sp_thong_ke_doanh_thu_chi_nhanh(
    IN p_tu_ngay date,
    IN p_den_ngay date,
    IN p_doanh_thu_toi_thieu numeric,
    IN p_trang_thai_cn varchar,
    IN p_ma_chi_nhanh varchar,
    OUT p_tong_don integer,
    OUT p_tong_doanh_thu numeric,
    OUT ket_qua jsonb,
    IN p_nguong_doanh_thu_tot numeric DEFAULT 100000
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_tu timestamptz;
    v_den timestamptz;
    v_rec record;
    v_xep_loai varchar;
    v_binh_quan numeric;
    v_items jsonb := '[]'::jsonb;
BEGIN
    IF p_tu_ngay IS NULL OR p_den_ngay IS NULL OR NOT isfinite(p_tu_ngay)
       OR NOT isfinite(p_den_ngay) OR p_den_ngay < p_tu_ngay THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Khoảng ngày thống kê không hợp lệ.';
    END IF;
    IF p_doanh_thu_toi_thieu IS NULL OR p_doanh_thu_toi_thieu < 0 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Khoản thu tối thiểu phải từ 0 trở lên.';
    END IF;
    IF p_nguong_doanh_thu_tot IS NULL OR p_nguong_doanh_thu_tot <= 0 OR p_nguong_doanh_thu_tot >= 'Infinity'::numeric THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Ngưỡng khoản thu tốt phải là số hữu hạn lớn hơn 0.';
    END IF;
    IF p_ma_chi_nhanh IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM cinema.chi_nhanh AS cn
        WHERE cn.ma_chi_nhanh = p_ma_chi_nhanh
          AND (p_trang_thai_cn IS NULL OR cn.trang_thai = p_trang_thai_cn)
    ) THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Không tìm thấy chi nhánh trong phạm vi thống kê.';
    END IF;

    v_tu := p_tu_ngay::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';
    v_den := (p_den_ngay + 1)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh';
    p_tong_don := 0;
    p_tong_doanh_thu := 0;

    FOR v_rec IN
        WITH thu_theo_rap AS (
            SELECT dh.ma_chi_nhanh, count(*) AS so_don,
                   coalesce(sum(dh.tien_giam_ap_dung), 0) AS tong_giam, sum(tt.so_tien) AS doanh_thu
            FROM cinema.don_hang AS dh
            JOIN cinema.thanh_toan AS tt ON tt.ma_don = dh.ma_don
            WHERE dh.trang_thai = 'DA_XAC_NHAN' AND tt.trang_thai = 'THANH_CONG'
              AND tt.thoi_diem_hoan IS NULL AND coalesce(tt.so_tien_hoan, 0) = 0
              AND tt.thoi_diem_xac_nhan >= v_tu AND tt.thoi_diem_xac_nhan < v_den
              AND (p_ma_chi_nhanh IS NULL OR dh.ma_chi_nhanh = p_ma_chi_nhanh)
            GROUP BY dh.ma_chi_nhanh
        ), rap AS (
            SELECT cn.ma_chi_nhanh, cn.ten_chi_nhanh, coalesce(t.so_don, 0) AS so_don,
                   coalesce(t.tong_giam, 0) AS tong_giam, coalesce(t.doanh_thu, 0) AS doanh_thu,
                   avg(coalesce(t.doanh_thu, 0)) OVER () AS binh_quan
            FROM cinema.chi_nhanh AS cn
            LEFT JOIN thu_theo_rap AS t USING (ma_chi_nhanh)
            WHERE (p_trang_thai_cn IS NULL OR cn.trang_thai = p_trang_thai_cn)
              AND (p_ma_chi_nhanh IS NULL OR cn.ma_chi_nhanh = p_ma_chi_nhanh)
        )
        SELECT * FROM rap WHERE doanh_thu >= p_doanh_thu_toi_thieu
        ORDER BY doanh_thu DESC, ma_chi_nhanh
    LOOP
        p_tong_don := p_tong_don + v_rec.so_don;
        p_tong_doanh_thu := p_tong_doanh_thu + v_rec.doanh_thu;
        IF p_ma_chi_nhanh IS NULL THEN
            v_binh_quan := v_rec.binh_quan;
        END IF;
        IF v_rec.doanh_thu = 0 THEN
            v_xep_loai := 'Chưa phát sinh khoản thu';
        ELSIF v_rec.doanh_thu >= p_nguong_doanh_thu_tot THEN
            v_xep_loai := 'Khoản thu tốt';
        ELSE
            v_xep_loai := 'Có khoản thu';
        END IF;
        v_items := v_items || jsonb_build_array(jsonb_build_object(
            'maChiNhanh', v_rec.ma_chi_nhanh, 'tenChiNhanh', v_rec.ten_chi_nhanh,
            'tongThu', round(v_rec.doanh_thu, 2)::text, 'soGiaoDich', v_rec.so_don,
            'vuotBinhQuan', v_rec.doanh_thu > v_binh_quan, 'xepLoai', v_xep_loai
        ));
        RAISE NOTICE '% (%) | Số đơn: % | Đã giảm: % đồng | Thực thu: % đồng | %',
            v_rec.ma_chi_nhanh, v_rec.ten_chi_nhanh, v_rec.so_don, v_rec.tong_giam, v_rec.doanh_thu, v_xep_loai;
    END LOOP;

    ket_qua := jsonb_build_object(
        'tuNgay', p_tu_ngay, 'denNgay', p_den_ngay, 'tongThu', round(p_tong_doanh_thu, 2)::text,
        'soGiaoDich', p_tong_don, 'binhQuanMoiRap', round(v_binh_quan, 2)::text, 'items', v_items
    );
END;
$$;
