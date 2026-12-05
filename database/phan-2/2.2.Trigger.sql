-- 2.2. Hai trigger của Kỳ, đồng bộ với schema CineL09. Cài sau dữ liệu mẫu.
DROP TRIGGER IF EXISTS trg_suat_chieu_bao_ve_lich_su ON cinema.suat_chieu;
DROP TRIGGER IF EXISTS trg_don_hang_ghi_diem ON cinema.don_hang;
DROP FUNCTION IF EXISTS cinema.tg_suat_chieu_bao_ve_lich_su();
DROP FUNCTION IF EXISTS cinema.tg_don_hang_ghi_diem();

-- 2.2.a. Bảo vệ lịch sử và kiểm tra kỳ chiếu, định dạng của suất.
CREATE OR REPLACE FUNCTION cinema.fn_kiem_tra_suat_chieu()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, cinema
AS $function$
DECLARE
    v_ngay_bat_dau date;
    v_ngay_ket_thuc date;
    v_doi_lich boolean;
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.trang_thai IN ('DA_KET_THUC', 'DA_HUY') THEN
            RAISE EXCEPTION USING ERRCODE = 'P2001', MESSAGE = 'Không xóa lịch sử của suất đã kết thúc hoặc đã hủy.';
        END IF;
        IF EXISTS (SELECT 1 FROM cinema.don_hang WHERE ma_suat = OLD.ma_suat) THEN
            RAISE EXCEPTION USING ERRCODE = 'P2001', MESSAGE = 'Không xóa suất đã có đơn hàng.';
        END IF;
        RETURN OLD;
    END IF;

    IF TG_OP = 'INSERT' AND NEW.trang_thai IS DISTINCT FROM 'DA_LEN_LICH' THEN
        RAISE EXCEPTION USING ERRCODE = 'P2001', MESSAGE = 'Suất mới phải ở trạng thái đã lên lịch.';
    END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW IS NOT DISTINCT FROM OLD THEN
            RETURN NEW;
        END IF;
        IF OLD.trang_thai IN ('DA_KET_THUC', 'DA_HUY') THEN
            RAISE EXCEPTION USING ERRCODE = 'P2001', MESSAGE = 'Không sửa suất đã kết thúc hoặc đã hủy.';
        END IF;

        v_doi_lich := (NEW.ma_suat, NEW.ma_phim, NEW.ma_phong, NEW.thoi_diem_bat_dau,
                       NEW.thoi_luong_ap_dung, NEW.dinh_dang, NEW.long_tieng)
          IS DISTINCT FROM (OLD.ma_suat, OLD.ma_phim, OLD.ma_phong, OLD.thoi_diem_bat_dau,
                            OLD.thoi_luong_ap_dung, OLD.dinh_dang, OLD.long_tieng);
        IF (v_doi_lich OR NEW.trang_thai = 'DA_HUY')
           AND EXISTS (SELECT 1 FROM cinema.don_hang WHERE ma_suat = OLD.ma_suat) THEN
            RAISE EXCEPTION USING ERRCODE = 'P2001', MESSAGE = 'Không đổi lịch hoặc hủy suất đã có đơn hàng.';
        END IF;
        IF NOT v_doi_lich THEN
            RETURN NEW;
        END IF;
    END IF;

    SELECT p.ngay_bat_dau_duoc_chieu, p.ngay_ket_thuc_duoc_chieu
    INTO v_ngay_bat_dau, v_ngay_ket_thuc
    FROM cinema.phim AS p
    WHERE p.ma_phim = NEW.ma_phim
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Không tìm thấy phim được chọn cho suất chiếu.';
    END IF;
    IF NEW.thoi_diem_bat_dau < (v_ngay_bat_dau::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh')
       OR NEW.thoi_diem_bat_dau + make_interval(mins => NEW.thoi_luong_ap_dung)
          > ((v_ngay_ket_thuc + 1)::timestamp AT TIME ZONE 'Asia/Ho_Chi_Minh') THEN
        RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = 'Suất chiếu phải nằm trọn trong kỳ chiếu tại Việt Nam.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM cinema.dinh_dang_ho_tro AS d
        WHERE d.ma_phong = NEW.ma_phong AND d.dinh_dang_ho_tro = NEW.dinh_dang
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '23514',
            MESSAGE = format('Phòng %s không hỗ trợ định dạng %s.', NEW.ma_phong, NEW.dinh_dang);
    END IF;
    -- EXCLUDE ex_suat_chieu_phong_khoang giữ khoảng vệ sinh 15 phút kể cả khi ghi đồng thời.
    RETURN NEW;
END;
$function$;

CREATE OR REPLACE TRIGGER trg_kiem_tra_suat_chieu
BEFORE INSERT OR UPDATE OR DELETE ON cinema.suat_chieu
FOR EACH ROW EXECUTE FUNCTION cinema.fn_kiem_tra_suat_chieu();

-- 2.2.b. Kiểm tra giữ, chốt và giải phóng ghế. Đồng bộ đơn đã hết hạn khi giải phóng.
CREATE OR REPLACE FUNCTION cinema.fn_kiem_tra_dat_ghe()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, cinema
AS $function$
DECLARE
    v_don cinema.don_hang%ROWTYPE;
    v_phong varchar(20);
    v_chi_nhanh varchar(20);
    v_han_ban timestamptz;
    v_trang_thai_suat varchar(30);
    v_tinh_trang_ghe varchar(30);
    v_bay_gio timestamptz;
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Giải phóng ghế bằng cách đổi trạng thái để lưu lịch sử.';
    END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW IS NOT DISTINCT FROM OLD THEN
            RETURN NEW;
        END IF;
        IF (NEW.ma_don, NEW.so_thu_tu, NEW.ma_suat, NEW.ma_phong, NEW.so_ghe)
           IS DISTINCT FROM (OLD.ma_don, OLD.so_thu_tu, OLD.ma_suat, OLD.ma_phong, OLD.so_ghe) THEN
            RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = 'Không đổi định danh, suất hoặc vị trí của dòng đặt ghế.';
        END IF;
        IF OLD.trang_thai = 'DA_GIAI_PHONG'
           OR (OLD.trang_thai = 'DA_CHOT' AND NEW.trang_thai IS DISTINCT FROM 'DA_GIAI_PHONG') THEN
            RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Không sửa lịch sử ghế đã giải phóng hoặc chốt.';
        END IF;
    END IF;

    SELECT * INTO v_don FROM cinema.don_hang WHERE ma_don = NEW.ma_don FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Không tìm thấy đơn hàng của dòng đặt ghế.';
    END IF;
    IF NEW.ma_suat IS NULL OR NEW.ma_suat IS DISTINCT FROM v_don.ma_suat THEN
        RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = 'Ghế phải gắn với suất chiếu của đơn hàng.';
    END IF;

    IF NEW.trang_thai = 'DA_GIAI_PHONG' AND TG_OP = 'UPDATE' THEN
        IF OLD.trang_thai = 'DA_CHOT' AND v_don.trang_thai <> 'DA_HUY' THEN
            RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Ghế đã chốt chỉ được giải phóng khi đơn đã hủy.';
        END IF;
        IF (NEW.thoi_diem_giu, NEW.han_giu, NEW.don_gia_ve, NEW.ma_gia)
           IS DISTINCT FROM (OLD.thoi_diem_giu, OLD.han_giu, OLD.don_gia_ve, OLD.ma_gia) THEN
            RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Chỉ đổi trạng thái khi giải phóng ghế.';
        END IF;
        UPDATE cinema.don_hang SET trang_thai = 'HET_HAN'
        WHERE ma_don = NEW.ma_don AND trang_thai = 'CHO_THANH_TOAN'
          AND han_thanh_toan <= clock_timestamp();
        RETURN NEW;
    END IF;

    SELECT sc.ma_phong, pc.ma_chi_nhanh, sc.trang_thai, sc.thoi_diem_bat_dau - interval '5 minutes'
    INTO v_phong, v_chi_nhanh, v_trang_thai_suat, v_han_ban
    FROM cinema.suat_chieu AS sc JOIN cinema.phong_chieu AS pc USING (ma_phong)
    WHERE sc.ma_suat = NEW.ma_suat
    FOR SHARE OF sc, pc;

    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Không tìm thấy suất chiếu của đơn hàng.';
    END IF;
    IF v_trang_thai_suat <> 'DA_LEN_LICH' OR NEW.ma_phong IS DISTINCT FROM v_phong
       OR v_don.ma_chi_nhanh IS DISTINCT FROM v_chi_nhanh THEN
        RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = 'Suất phải mở lịch, ghế đúng phòng và đơn đúng chi nhánh.';
    END IF;

    SELECT g.tinh_trang_vat_ly INTO v_tinh_trang_ghe
    FROM cinema.ghe AS g
    WHERE g.ma_phong = NEW.ma_phong AND g.so_ghe = NEW.so_ghe
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'Không tìm thấy ghế trong phòng chiếu đã chọn.';
    END IF;
    IF v_tinh_trang_ghe IS DISTINCT FROM 'SU_DUNG_DUOC' THEN
        RAISE EXCEPTION USING ERRCODE = '23514', MESSAGE = format('Ghế %s đang không sử dụng được.', NEW.so_ghe);
    END IF;

    v_bay_gio := clock_timestamp();
    IF NEW.thoi_diem_giu < v_don.thoi_diem_tao OR NEW.thoi_diem_giu > v_bay_gio
       OR NEW.han_giu <= NEW.thoi_diem_giu OR NEW.han_giu > NEW.thoi_diem_giu + interval '5 minutes'
       OR NEW.han_giu > least(v_don.han_thanh_toan, v_han_ban) THEN
        RAISE EXCEPTION USING ERRCODE = '23514',
            MESSAGE = 'Lượt giữ tối đa 5 phút và phải nằm trong hạn thanh toán và hạn bán của suất.';
    END IF;
    IF NEW.han_giu <= v_bay_gio THEN
        RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Lượt giữ ghế đã hết hạn.';
    END IF;
    IF NEW.trang_thai = 'DANG_GIU' AND v_don.trang_thai <> 'CHO_THANH_TOAN' THEN
        RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Chỉ đơn chờ thanh toán mới được giữ ghế.';
    END IF;
    IF NEW.trang_thai = 'DA_CHOT' AND (
        v_don.trang_thai <> 'DA_XAC_NHAN' OR NOT EXISTS (
            SELECT 1 FROM cinema.thanh_toan AS t
            WHERE t.ma_don = NEW.ma_don AND t.trang_thai = 'THANH_CONG'
              AND t.thoi_diem_xac_nhan >= NEW.thoi_diem_giu
              AND t.thoi_diem_xac_nhan < NEW.han_giu
        )
    ) THEN
        RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Chốt ghế cần đơn đã xác nhận và thanh toán thành công trong hạn giữ.';
    END IF;
    IF NEW.trang_thai = 'DA_GIAI_PHONG' THEN
        RAISE EXCEPTION USING ERRCODE = 'P2002', MESSAGE = 'Chỉ giải phóng ghế đã có lượt giữ.';
    END IF;
    -- EXCLUDE ex_dat_ghe_khoang_hieu_luc bảo vệ cùng một ghế khi nhiều đơn ghi đồng thời.
    RETURN NEW;
END;
$function$;

CREATE OR REPLACE TRIGGER trg_kiem_tra_dat_ghe
BEFORE INSERT OR UPDATE OR DELETE ON cinema.dat_ghe
FOR EACH ROW EXECUTE FUNCTION cinema.fn_kiem_tra_dat_ghe();
