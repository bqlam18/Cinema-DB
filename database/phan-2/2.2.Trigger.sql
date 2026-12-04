-- 2.2. Hai trigger từ bản v8. Cài sau khi nạp dữ liệu mẫu.

-- 2.2.a. Trigger trên SUẤT CHIẾU bảo vệ lịch sử các suất đã kết thúc hoặc đã hủy.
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

CREATE OR REPLACE TRIGGER trg_suat_chieu_bao_ve_lich_su
BEFORE INSERT OR UPDATE OR DELETE ON cinema.suat_chieu
FOR EACH ROW EXECUTE FUNCTION cinema.tg_suat_chieu_bao_ve_lich_su();

-- 2.2.b. Trigger đa bảng ghi biến động điểm khi ĐƠN HÀNG chuyển trạng thái.
-- Vai trò nghiệp vụ: 1 điểm mỗi 10.000đ thực thu, làm tròn xuống. Hủy sau thu: thu hồi đúng điểm đã cấp.
-- Quy trình thu/hoàn phải ghi THANH TOÁN trước rồi UPDATE ĐƠN HÀNG trong cùng transaction.
CREATE SEQUENCE IF NOT EXISTS cinema.seq_ma_giao_dich_diem AS bigint MAXVALUE 999999999999999999;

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

CREATE OR REPLACE TRIGGER trg_don_hang_ghi_diem
AFTER UPDATE OF trang_thai ON cinema.don_hang
FOR EACH ROW WHEN (OLD.trang_thai IS DISTINCT FROM NEW.trang_thai)
EXECUTE FUNCTION cinema.tg_don_hang_ghi_diem();
