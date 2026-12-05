-- Chạy trọn tệp sau khi cài bộ SQL của nhóm. ROLLBACK hoàn tác dữ liệu thử.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

-- 2.2.a. SC005 kết thúc 22:00. Bắt đầu 22:15 được chấp nhận chính xác ở biên.
INSERT INTO cinema.suat_chieu
    (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
VALUES ('SCDEMO01','2026-11-09 22:15+07',100,'2D','DA_LEN_LICH','PH001','PC001');
UPDATE cinema.suat_chieu SET thoi_diem_bat_dau='2026-11-09 22:20+07' WHERE ma_suat='SCDEMO01';
SELECT ma_suat,thoi_diem_bat_dau,trang_thai FROM cinema.suat_chieu WHERE ma_suat='SCDEMO01';
DELETE FROM cinema.suat_chieu WHERE ma_suat='SCDEMO01';
DO $$
BEGIN
    BEGIN
        INSERT INTO cinema.suat_chieu
            (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
        VALUES ('SCDEMOKT','2026-11-09 22:15+07',100,'2D','DA_KET_THUC','PH001','PC001');
        RAISE EXCEPTION 'Ca thêm ở trạng thái kết thúc không bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2001' THEN RAISE NOTICE 'Đạt: trigger từ chối INSERT: %', SQLERRM;
    END;
    BEGIN
        UPDATE cinema.suat_chieu SET trang_thai='DA_LEN_LICH' WHERE ma_suat='SC001';
        RAISE EXCEPTION 'Ca mở lại lịch sử không bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2001' THEN RAISE NOTICE 'Đạt: trigger từ chối UPDATE: %', SQLERRM;
    END;
    BEGIN
        DELETE FROM cinema.suat_chieu WHERE ma_suat='SC003';
        RAISE EXCEPTION 'Ca xóa lịch sử không bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2001' THEN RAISE NOTICE 'Đạt: trigger từ chối DELETE: %', SQLERRM;
    END;
    BEGIN
        UPDATE cinema.suat_chieu SET thoi_diem_bat_dau='2026-11-09 18:05+07' WHERE ma_suat='SC004';
        RAISE EXCEPTION 'Ca đổi lịch suất có đơn chưa bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2001' THEN RAISE NOTICE 'Đạt: trigger bảo vệ suất có đơn: %', SQLERRM;
    END;
    BEGIN
        INSERT INTO cinema.suat_chieu
            (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
        VALUES ('SCDEMO3D','2026-11-09 22:15+07',100,'3D','DA_LEN_LICH','PH001','PC001');
        RAISE EXCEPTION 'Ca sai định dạng phòng chưa bị từ chối';
    EXCEPTION WHEN check_violation THEN RAISE NOTICE 'Đạt: trigger từ chối định dạng: %', SQLERRM;
    END;
    BEGIN
        INSERT INTO cinema.suat_chieu
            (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
        VALUES ('SCDEMOQUAHAN','2026-12-31 23:30+07',100,'2D','DA_LEN_LICH','PH001','PC001');
        RAISE EXCEPTION 'Ca chiếu quá ngày cuối của kỳ chiếu chưa bị từ chối';
    EXCEPTION WHEN check_violation THEN RAISE NOTICE 'Đạt: trigger kiểm tra kỳ chiếu: %', SQLERRM;
    END;
    BEGIN
        INSERT INTO cinema.suat_chieu
            (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
        VALUES ('SCTRUNG','2026-11-09 22:14+07',100,'2D','DA_LEN_LICH','PH001','PC001');
        RAISE EXCEPTION 'Ca thiếu 1 phút vệ sinh không bị từ chối';
    EXCEPTION WHEN exclusion_violation THEN RAISE NOTICE 'Đạt: EXCLUDE từ chối khoảng lịch: %', SQLERRM;
    END;
END
$$;

ROLLBACK;
