-- BTL2 mục 2.1 và 2.2. Cài sau dữ liệu lịch sử; chỉ chạy một lần trên DB demo.
BEGIN;

-- 2.1: Các procedure ghi một bảng PHIM. Khóa định danh không đổi khi sửa.
CREATE OR REPLACE PROCEDURE cinema.sp_them_phim(
    p_ma text, p_ten text, p_phut integer, p_tu date, p_den date, p_trang_thai text,
    p_ngon_ngu text DEFAULT NULL, p_tuoi integer DEFAULT NULL, p_tom_tat text DEFAULT NULL,
    p_khoi_chieu date DEFAULT NULL, p_poster text DEFAULT NULL, p_trailer text DEFAULT NULL
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NULLIF(btrim(p_ma),'') IS NULL OR length(btrim(p_ma)) > 20
       OR NULLIF(btrim(p_ten),'') IS NULL OR length(btrim(p_ten)) > 200
       OR p_phut IS NULL OR p_phut <= 0 OR p_tu IS NULL OR p_den IS NULL OR p_den < p_tu
       OR p_tuoi < 0 OR NULLIF(btrim(p_trang_thai),'') IS NULL THEN
        RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Thông tin bắt buộc của phim không hợp lệ.';
    END IF;
    INSERT INTO cinema.phim(
        ma_phim,ten_phim,thoi_luong_phut,ngay_bat_dau_duoc_chieu,ngay_ket_thuc_duoc_chieu,
        trang_thai,ngon_ngu_goc,tuoi_toi_thieu,tom_tat,ngay_khoi_chieu,poster_url,trailer_url)
    VALUES (
        btrim(p_ma),btrim(p_ten),p_phut,p_tu,p_den,btrim(p_trang_thai),NULLIF(btrim(p_ngon_ngu),''),
        p_tuoi,p_tom_tat,p_khoi_chieu,p_poster,p_trailer);
EXCEPTION WHEN unique_violation THEN
    RAISE EXCEPTION USING ERRCODE='23505', MESSAGE='Mã phim đã tồn tại.';
END
$$;

CREATE OR REPLACE PROCEDURE cinema.sp_sua_phim(
    p_ma text, p_ten text, p_phut integer, p_tu date, p_den date, p_trang_thai text,
    p_ngon_ngu text DEFAULT NULL, p_tuoi integer DEFAULT NULL, p_tom_tat text DEFAULT NULL,
    p_khoi_chieu date DEFAULT NULL, p_poster text DEFAULT NULL, p_trailer text DEFAULT NULL
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NULLIF(btrim(p_ma),'') IS NULL OR length(btrim(p_ma)) > 20
       OR NULLIF(btrim(p_ten),'') IS NULL OR length(btrim(p_ten)) > 200
       OR p_phut IS NULL OR p_phut <= 0 OR p_tu IS NULL OR p_den IS NULL OR p_den < p_tu
       OR p_tuoi < 0 OR NULLIF(btrim(p_trang_thai),'') IS NULL THEN
        RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Thông tin bắt buộc của phim không hợp lệ.';
    END IF;
    PERFORM 1 FROM cinema.phim WHERE ma_phim = btrim(p_ma) FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE='P0002', MESSAGE='Không tìm thấy phim để sửa.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM cinema.suat_chieu s
        WHERE s.ma_phim = btrim(p_ma) AND s.trang_thai <> 'DA_HUY'
          AND (s.thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh')::date NOT BETWEEN p_tu AND p_den
    ) THEN
        RAISE EXCEPTION USING ERRCODE='P2003', MESSAGE='Khoảng ngày mới loại một suất của phim đã có.';
    END IF;
    UPDATE cinema.phim SET ten_phim=btrim(p_ten), thoi_luong_phut=p_phut,
        ngay_bat_dau_duoc_chieu=p_tu, ngay_ket_thuc_duoc_chieu=p_den, trang_thai=btrim(p_trang_thai),
        ngon_ngu_goc=NULLIF(btrim(p_ngon_ngu),''), tuoi_toi_thieu=p_tuoi, tom_tat=p_tom_tat,
        ngay_khoi_chieu=p_khoi_chieu, poster_url=p_poster, trailer_url=p_trailer
    WHERE ma_phim=btrim(p_ma);
END
$$;

CREATE OR REPLACE PROCEDURE cinema.sp_xoa_phim(p_ma text)
LANGUAGE plpgsql AS $$
BEGIN
    IF NULLIF(btrim(p_ma),'') IS NULL THEN
        RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='Cần mã phim để xóa.';
    END IF;
    DELETE FROM cinema.phim WHERE ma_phim = btrim(p_ma);
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE='P0002', MESSAGE='Không tìm thấy phim để xóa.';
    END IF;
EXCEPTION WHEN foreign_key_violation THEN
    RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='Phim đã có dữ liệu tham chiếu, không thể xóa.';
END
$$;

-- 2.2.1: Trigger chỉ thao tác trên SUẤT CHIẾU. Giữ lịch sử khi đã kết thúc/hủy.
-- Khác CHECK trạng thái hợp lệ: quy tắc xét cả trạng thái trước và sau.
CREATE OR REPLACE FUNCTION cinema.tg_suat_chieu_bao_ve_lich_su()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.trang_thai IS DISTINCT FROM 'DA_LEN_LICH' THEN
            RAISE EXCEPTION USING ERRCODE='P2001', MESSAGE='Suất mới phải ở trạng thái đã lên lịch.';
        END IF;
        RETURN NEW;
    END IF;

    IF OLD.trang_thai IN ('DA_KET_THUC', 'DA_HUY') THEN
        IF TG_OP = 'DELETE' THEN
            RAISE EXCEPTION USING ERRCODE='P2001', MESSAGE='Không xóa lịch sử của suất đã kết thúc hoặc đã hủy.';
        ELSIF NEW IS DISTINCT FROM OLD THEN
            RAISE EXCEPTION USING ERRCODE='P2001', MESSAGE='Không sửa suất đã kết thúc hoặc đã hủy.';
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END
$$;

CREATE TRIGGER trg_suat_chieu_bao_ve_lich_su
BEFORE INSERT OR UPDATE OR DELETE ON cinema.suat_chieu
FOR EACH ROW EXECUTE FUNCTION cinema.tg_suat_chieu_bao_ve_lich_su();

-- 2.2.2: Trigger đa bảng. Ghi biến động điểm từ chuyển trạng thái của ĐƠN HÀNG.
-- Vai trò nghiệp vụ: 1 điểm mỗi 10.000đ thực thu, làm tròn xuống. Hủy sau thu: thu hồi đúng điểm đã cấp.
-- Quy trình thu/hoàn phải ghi THANH TOÁN trước rồi UPDATE ĐƠN HÀNG trong cùng transaction.
CREATE SEQUENCE cinema.seq_ma_giao_dich_diem AS bigint MAXVALUE 999999999999999999;

CREATE OR REPLACE FUNCTION cinema.tg_don_hang_ghi_diem()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_tien numeric;
    v_luc timestamptz;
    v_the varchar(20);
    v_diem integer;
BEGIN
    IF NEW.trang_thai = 'DA_XAC_NHAN' THEN
        IF OLD.trang_thai <> 'CHO_THANH_TOAN' THEN
            RAISE EXCEPTION USING ERRCODE='P2002', MESSAGE='Chỉ xác nhận đơn đang chờ thanh toán.';
        END IF;
        SELECT t.so_tien, t.thoi_diem_xac_nhan INTO v_tien,v_luc
        FROM cinema.thanh_toan t
        WHERE t.ma_don=NEW.ma_don AND t.trang_thai='THANH_CONG'
        FOR UPDATE;
        IF NOT FOUND OR v_luc < NEW.thoi_diem_tao OR v_luc >= NEW.han_thanh_toan THEN
            RAISE EXCEPTION USING ERRCODE='P2002', MESSAGE='Chưa có giao dịch thu thành công trong hạn đơn.';
        END IF;
        SELECT t.ma_the INTO v_the
        FROM cinema.the_thanh_vien t
        WHERE t.ma_tai_khoan_khach_hang=NEW.ma_tai_khoan_khach_hang
          AND t.trang_thai='HOAT_DONG' AND t.ngay_cap <= (v_luc AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
        v_diem := floor(v_tien/10000)::integer;

        IF v_the IS NOT NULL AND v_diem > 0 THEN
            INSERT INTO cinema.lich_su_diem(ma_giao_dich_diem,ma_the,ma_don,loai_giao_dich,thoi_diem,so_diem_thay_doi)
            VALUES ('LD' || nextval('cinema.seq_ma_giao_dich_diem'),v_the,NEW.ma_don,'TICH_DIEM',v_luc,v_diem);
        END IF;
    ELSIF OLD.trang_thai = 'DA_XAC_NHAN' THEN
        IF NEW.trang_thai <> 'DA_HUY' THEN
            RAISE EXCEPTION USING ERRCODE='P2002', MESSAGE='Đơn đã xác nhận chỉ chuyển sang đã hủy sau hoàn tiền.';
        END IF;
        IF EXISTS (SELECT 1 FROM cinema.thanh_toan t WHERE t.ma_don=NEW.ma_don AND t.trang_thai='THANH_CONG') THEN
            RAISE EXCEPTION USING ERRCODE='P2002', MESSAGE='Cần hoàn toàn bộ giao dịch đang thu trước khi hủy đơn.';
        END IF;
        SELECT max(t.thoi_diem_hoan) INTO v_luc
        FROM cinema.thanh_toan t WHERE t.ma_don=NEW.ma_don AND t.trang_thai='DA_HOAN_TIEN';
        IF v_luc IS NULL THEN
            RAISE EXCEPTION USING ERRCODE='P2002', MESSAGE='Chưa có bản ghi hoàn toàn bộ để hủy đơn.';
        END IF;
        INSERT INTO cinema.lich_su_diem(ma_giao_dich_diem,ma_the,ma_don,loai_giao_dich,thoi_diem,so_diem_thay_doi)
        SELECT 'LD' || nextval('cinema.seq_ma_giao_dich_diem'),h.ma_the,NEW.ma_don,
               'THU_HOI_DIEM',v_luc,-h.so_diem_thay_doi
        FROM cinema.lich_su_diem h WHERE h.ma_don=NEW.ma_don AND h.loai_giao_dich='TICH_DIEM';
    END IF;
    RETURN NEW;
END
$$;

CREATE TRIGGER trg_don_hang_ghi_diem
AFTER UPDATE OF trang_thai ON cinema.don_hang
FOR EACH ROW WHEN (OLD.trang_thai IS DISTINCT FROM NEW.trang_thai)
EXECUTE FUNCTION cinema.tg_don_hang_ghi_diem();

COMMIT;
