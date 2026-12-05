-- 2.1. Thủ tục của Hậu v2, áp dụng trên schema CineL09.

-- 2.1.a. Tạo phim. Giữ thứ tự và giá trị mặc định của bản Hậu.
CREATE OR REPLACE PROCEDURE cinema.sp_them_phim(
    p_ma_phim varchar,
    p_ten_phim varchar,
    p_thoi_luong_phut integer,
    p_ngay_bat_dau_duoc_chieu date,
    p_ngay_ket_thuc_duoc_chieu date,
    p_tom_tat text DEFAULT NULL,
    p_ngay_khoi_chieu date DEFAULT NULL,
    p_ngon_ngu_goc varchar DEFAULT NULL,
    p_tuoi_toi_thieu integer DEFAULT NULL,
    p_poster_url text DEFAULT NULL,
    p_trang_thai varchar DEFAULT 'SAP_CHIEU',
    p_trailer_url text DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NULLIF(btrim(p_ma_phim), '') IS NULL OR length(btrim(p_ma_phim)) > 20 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Nhập mã phim, tối đa 20 ký tự.';
    END IF;
    IF NULLIF(btrim(p_ten_phim), '') IS NULL OR length(btrim(p_ten_phim)) > 200 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Nhập tên phim, tối đa 200 ký tự.';
    END IF;
    IF p_thoi_luong_phut IS NULL OR p_thoi_luong_phut NOT BETWEEN 45 AND 300 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Thời lượng phải từ 45 đến 300 phút.';
    END IF;
    IF p_ngay_bat_dau_duoc_chieu IS NULL OR p_ngay_ket_thuc_duoc_chieu IS NULL
       OR p_ngay_ket_thuc_duoc_chieu < p_ngay_bat_dau_duoc_chieu THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Kỳ chiếu của phim không hợp lệ.';
    END IF;
    IF p_ngay_ket_thuc_duoc_chieu < p_ngay_khoi_chieu THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Ngày kết thúc phải bằng hoặc sau ngày khởi chiếu.';
    END IF;
    IF p_tuoi_toi_thieu NOT IN (0, 13, 16, 18) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Tuổi tối thiểu chỉ chấp nhận 0, 13, 16 hoặc 18.';
    END IF;
    IF p_trang_thai IS NULL OR p_trang_thai NOT IN ('SAP_CHIEU', 'DANG_CHIEU', 'NGUNG_CHIEU') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Trạng thái phim không hợp lệ.';
    END IF;

    INSERT INTO cinema.phim (
        ma_phim, ten_phim, tom_tat, thoi_luong_phut, ngay_khoi_chieu,
        ngay_bat_dau_duoc_chieu, ngay_ket_thuc_duoc_chieu, ngon_ngu_goc,
        tuoi_toi_thieu, poster_url, trang_thai, trailer_url
    ) VALUES (
        btrim(p_ma_phim), btrim(p_ten_phim), p_tom_tat, p_thoi_luong_phut, p_ngay_khoi_chieu,
        p_ngay_bat_dau_duoc_chieu, p_ngay_ket_thuc_duoc_chieu, p_ngon_ngu_goc,
        p_tuoi_toi_thieu, p_poster_url, p_trang_thai, p_trailer_url
    );
    RAISE NOTICE 'Đã thêm phim %.', btrim(p_ma_phim);
EXCEPTION WHEN unique_violation THEN
    RAISE EXCEPTION USING ERRCODE = '23505', MESSAGE = 'Mã phim đã tồn tại.';
END;
$$;

-- 2.1.b. Cập nhật theo tham số tùy chọn của Hậu. Chế độ ghi đầy đủ cho phép xóa trường nullable.
CREATE OR REPLACE PROCEDURE cinema.sp_cap_nhat_phim(
    p_ma_phim varchar,
    p_ten_phim varchar DEFAULT NULL,
    p_thoi_luong_phut integer DEFAULT NULL,
    p_ngay_bat_dau_duoc_chieu date DEFAULT NULL,
    p_ngay_ket_thuc_duoc_chieu date DEFAULT NULL,
    p_tom_tat text DEFAULT NULL,
    p_ngay_khoi_chieu date DEFAULT NULL,
    p_ngon_ngu_goc varchar DEFAULT NULL,
    p_tuoi_toi_thieu integer DEFAULT NULL,
    p_poster_url text DEFAULT NULL,
    p_trang_thai varchar DEFAULT NULL,
    p_trailer_url text DEFAULT NULL,
    p_ghi_day_du boolean DEFAULT false
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_phim cinema.phim%ROWTYPE;
    v_ngay_bd date;
    v_ngay_kt date;
    v_ngay_kc date;
BEGIN
    IF NULLIF(btrim(p_ma_phim), '') IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Nhập mã phim cần sửa.';
    END IF;
    SELECT * INTO v_phim FROM cinema.phim WHERE ma_phim = btrim(p_ma_phim) FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Không tìm thấy phim để sửa.';
    END IF;
    IF btrim(p_ten_phim) = '' OR length(btrim(p_ten_phim)) > 200 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Nhập tên phim, tối đa 200 ký tự.';
    END IF;
    IF p_thoi_luong_phut NOT BETWEEN 45 AND 300 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Thời lượng phải từ 45 đến 300 phút.';
    END IF;
    IF p_tuoi_toi_thieu NOT IN (0, 13, 16, 18) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Tuổi tối thiểu chỉ chấp nhận 0, 13, 16 hoặc 18.';
    END IF;
    IF p_trang_thai NOT IN ('SAP_CHIEU', 'DANG_CHIEU', 'NGUNG_CHIEU') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Trạng thái phim không hợp lệ.';
    END IF;

    v_ngay_bd := coalesce(p_ngay_bat_dau_duoc_chieu, v_phim.ngay_bat_dau_duoc_chieu);
    v_ngay_kt := coalesce(p_ngay_ket_thuc_duoc_chieu, v_phim.ngay_ket_thuc_duoc_chieu);
    v_ngay_kc := CASE WHEN p_ghi_day_du THEN p_ngay_khoi_chieu ELSE coalesce(p_ngay_khoi_chieu, v_phim.ngay_khoi_chieu) END;
    IF v_ngay_kt < v_ngay_bd OR v_ngay_kt < v_ngay_kc THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Ngày kết thúc phải bằng hoặc sau ngày bắt đầu và ngày khởi chiếu.';
    END IF;
    IF (v_ngay_bd, v_ngay_kt) IS DISTINCT FROM (v_phim.ngay_bat_dau_duoc_chieu, v_phim.ngay_ket_thuc_duoc_chieu)
       AND EXISTS (
        SELECT 1 FROM cinema.suat_chieu AS s
        WHERE s.ma_phim = v_phim.ma_phim
          AND s.trang_thai <> 'DA_HUY'
          AND (
              s.thoi_diem_bat_dau < (v_ngay_bd::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh')
              OR s.thoi_diem_bat_dau + make_interval(mins => s.thoi_luong_ap_dung)
                   > ((v_ngay_kt + 1)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh')
          )
    ) THEN
        RAISE EXCEPTION USING ERRCODE = 'P2003', MESSAGE = 'Khoảng ngày mới loại một suất đã có của phim.';
    END IF;

    UPDATE cinema.phim SET
        ten_phim = coalesce(btrim(p_ten_phim), v_phim.ten_phim),
        tom_tat = CASE WHEN p_ghi_day_du THEN p_tom_tat ELSE coalesce(p_tom_tat, v_phim.tom_tat) END,
        thoi_luong_phut = coalesce(p_thoi_luong_phut, v_phim.thoi_luong_phut),
        ngay_khoi_chieu = v_ngay_kc,
        ngay_bat_dau_duoc_chieu = v_ngay_bd,
        ngay_ket_thuc_duoc_chieu = v_ngay_kt,
        ngon_ngu_goc = CASE WHEN p_ghi_day_du THEN p_ngon_ngu_goc ELSE coalesce(p_ngon_ngu_goc, v_phim.ngon_ngu_goc) END,
        tuoi_toi_thieu = CASE WHEN p_ghi_day_du THEN p_tuoi_toi_thieu ELSE coalesce(p_tuoi_toi_thieu, v_phim.tuoi_toi_thieu) END,
        poster_url = CASE WHEN p_ghi_day_du THEN p_poster_url ELSE coalesce(p_poster_url, v_phim.poster_url) END,
        trang_thai = coalesce(p_trang_thai, v_phim.trang_thai),
        trailer_url = CASE WHEN p_ghi_day_du THEN p_trailer_url ELSE coalesce(p_trailer_url, v_phim.trailer_url) END
    WHERE ma_phim = v_phim.ma_phim;
    RAISE NOTICE 'Đã cập nhật phim %.', v_phim.ma_phim;
END;
$$;

-- 2.1.c. Xóa phim. Bảng liên quan chỉ được đọc, để ba thủ tục 2.1 chỉ ghi bảng PHIM.
CREATE OR REPLACE PROCEDURE cinema.sp_xoa_phim(p_ma_phim varchar)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NULLIF(btrim(p_ma_phim), '') IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Nhập mã phim cần xóa.';
    END IF;
    PERFORM 1 FROM cinema.phim WHERE ma_phim = btrim(p_ma_phim) FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'Không tìm thấy phim để xóa.';
    END IF;
    IF EXISTS (SELECT 1 FROM cinema.suat_chieu WHERE ma_phim = btrim(p_ma_phim))
       OR EXISTS (SELECT 1 FROM cinema.danh_gia WHERE ma_phim = btrim(p_ma_phim)) THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Phim có suất chiếu hoặc đánh giá. Có thể chuyển sang ngừng chiếu.';
    END IF;
    IF EXISTS (SELECT 1 FROM cinema.phim_dinh_dang WHERE ma_phim = btrim(p_ma_phim))
       OR EXISTS (SELECT 1 FROM cinema.khuyen_mai_ap_dung_phim WHERE ma_phim = btrim(p_ma_phim)) THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Phim đang được gắn định dạng hoặc khuyến mãi. Có thể chuyển sang ngừng chiếu.';
    END IF;
    BEGIN
        DELETE FROM cinema.phim WHERE ma_phim = btrim(p_ma_phim);
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Phim còn dữ liệu tham chiếu. Có thể chuyển sang ngừng chiếu.';
    END;
    RAISE NOTICE 'Đã xóa phim %.', btrim(p_ma_phim);
END;
$$;
