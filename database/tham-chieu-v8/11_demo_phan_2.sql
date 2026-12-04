-- Chạy sau 01, 02, 03, 09 và 10 trong DB demo. Tuỳ chọn: bôi đen từng khối trong pgAdmin.
-- Toàn bộ thay đổi minh họa được rollback; lỗi dự kiến được bắt để chạy nguyên file.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

-- 2.1: Thêm, sửa, xóa đúng procedure; ghi lại kết quả trước/sau khi cần chụp báo cáo.
CALL cinema.sp_them_phim('PHDEMO01','Phim demo',100,'2026-11-01','2026-12-31','SAP_CHIEU');
SELECT ma_phim,ten_phim,thoi_luong_phut FROM cinema.phim WHERE ma_phim='PHDEMO01';
CALL cinema.sp_sua_phim('PHDEMO01','Phim demo đã sửa',105,'2026-11-01','2026-12-31','SAP_CHIEU');
SELECT ma_phim,ten_phim,thoi_luong_phut FROM cinema.phim WHERE ma_phim='PHDEMO01';
CALL cinema.sp_xoa_phim('PHDEMO01');
SELECT count(*) AS so_phim_sau_xoa FROM cinema.phim WHERE ma_phim='PHDEMO01';
DO $$
BEGIN
    BEGIN
        CALL cinema.sp_them_phim('PH001','Trùng mã',100,'2026-11-01','2026-12-31','SAP_CHIEU');
        RAISE EXCEPTION 'Ca trùng mã phim không bị từ chối';
    EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'Đạt: từ chối trùng phim: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_sua_phim('PHDEMO01','Không có phim',100,'2026-11-01','2026-12-31','SAP_CHIEU');
        RAISE EXCEPTION 'Ca sửa phim không tồn tại không bị từ chối';
    EXCEPTION WHEN no_data_found THEN RAISE NOTICE 'Đạt: từ chối sửa phim không tồn tại: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_xoa_phim('PH001');
        RAISE EXCEPTION 'Ca xóa phim đã có tham chiếu không bị từ chối';
    EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'Đạt: từ chối xóa phim đã có tham chiếu: %', SQLERRM;
    END;
END
$$;

-- 2.2.1: SC005 kết thúc 22:00. Bắt đầu 22:15 được chấp nhận chính xác ở biên.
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
        INSERT INTO cinema.suat_chieu
            (ma_suat,thoi_diem_bat_dau,thoi_luong_ap_dung,dinh_dang,trang_thai,ma_phim,ma_phong)
        VALUES ('SCTRUNG','2026-11-09 22:14+07',100,'2D','DA_LEN_LICH','PH001','PC001');
        RAISE EXCEPTION 'Ca thiếu 1 phút vệ sinh không bị từ chối';
    EXCEPTION WHEN exclusion_violation THEN RAISE NOTICE 'Đạt: EXCLUDE từ chối khoảng lịch: %', SQLERRM;
    END;
END
$$;

-- 2.2.2: Đơn sản phẩm đủ điều kiện; thu 50.000đ -> +5, hoàn 50.000đ -> -5.
-- Đây là ca kiểm thử trigger điểm, không phải procedure checkout/trừ tồn.
INSERT INTO cinema.don_hang (ma_don,thoi_diem_tao,han_thanh_toan,kenh_dat,trang_thai,ma_tai_khoan_khach_hang,ma_chi_nhanh)
VALUES ('DHDEMODIEM','2026-11-12 16:00+07','2026-11-12 16:05+07','ONLINE','CHO_THANH_TOAN','TK002','CN002');
INSERT INTO cinema.gom_san_pham VALUES ('DHDEMODIEM','SP003',1,50000);
SELECT * FROM cinema.v_diem_thanh_vien WHERE ma_the='THE002';
DO $$
BEGIN
    BEGIN
        UPDATE cinema.don_hang SET trang_thai='DA_XAC_NHAN' WHERE ma_don='DHDEMODIEM';
        RAISE EXCEPTION 'Ca chưa thu tiền đã xác nhận không bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2002' THEN RAISE NOTICE 'Đạt: từ chối xác nhận khi chưa thu: %', SQLERRM;
    END;
END
$$;
INSERT INTO cinema.thanh_toan(ma_thanh_toan,phuong_thuc,so_tien,thoi_diem_tao,thoi_diem_xac_nhan,trang_thai,ma_don)
VALUES ('TTDEMODIEM','THE',50000,'2026-11-12 16:01+07','2026-11-12 16:02+07','THANH_CONG','DHDEMODIEM');
UPDATE cinema.don_hang SET trang_thai='DA_XAC_NHAN' WHERE ma_don='DHDEMODIEM';
SELECT ma_the,loai_giao_dich,so_diem_thay_doi FROM cinema.lich_su_diem WHERE ma_don='DHDEMODIEM';
SELECT * FROM cinema.v_diem_thanh_vien WHERE ma_the='THE002';
DO $$
BEGIN
    BEGIN
        UPDATE cinema.thanh_toan SET trang_thai='DA_HOAN_TIEN',so_tien_hoan=20000,thoi_diem_hoan='2026-11-12 16:03+07'
        WHERE ma_don='DHDEMODIEM';
        RAISE EXCEPTION 'Ca hoàn một phần không bị từ chối';
    EXCEPTION WHEN check_violation THEN RAISE NOTICE 'Đạt: từ chối hoàn một phần: %', SQLERRM;
    END;
    BEGIN
        UPDATE cinema.don_hang SET trang_thai='DA_HUY' WHERE ma_don='DHDEMODIEM';
        RAISE EXCEPTION 'Ca hủy chưa hoàn không bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2002' THEN RAISE NOTICE 'Đạt: từ chối hủy khi chưa hoàn: %', SQLERRM;
    END;
END
$$;

-- Ghi đồng thời hoàn và hủy trong một transaction.
UPDATE cinema.thanh_toan SET trang_thai='DA_HOAN_TIEN',so_tien_hoan=50000,thoi_diem_hoan='2026-11-12 16:03+07'
WHERE ma_don='DHDEMODIEM';
UPDATE cinema.don_hang SET trang_thai='DA_HUY' WHERE ma_don='DHDEMODIEM';
UPDATE cinema.don_hang SET trang_thai='DA_HUY' WHERE ma_don='DHDEMODIEM'; -- gửi lặp: không ghi thêm điểm
SELECT ma_the,loai_giao_dich,so_diem_thay_doi FROM cinema.lich_su_diem WHERE ma_don='DHDEMODIEM' ORDER BY thoi_diem;
SELECT * FROM cinema.v_diem_thanh_vien WHERE ma_the='THE002';

-- 2.3: Tháng 11 = 239.000, hai lần thu; CN003 có dòng 0. SC008 cuối tuần dùng cho thống kê vé tháng 12.
CALL cinema.sp_thong_ke_khoan_thu('2026-11-01','2026-11-30',NULL,NULL);
CALL cinema.sp_thong_ke_soat_ve('CN002','2026-12-01','2026-12-31',NULL);

-- 2.4: Tạm tính 210.000, giá VIP 3D cuối tuần 120.000.
SELECT * FROM cinema.fn_tam_tinh_don('DH001');
SELECT * FROM cinema.fn_tim_gia_ve('SC008','A2');
DO $$
DECLARE v_ket_qua jsonb;
BEGIN
    BEGIN
        CALL cinema.sp_thong_ke_khoan_thu('2026-11-30','2026-11-01',NULL,v_ket_qua);
        RAISE EXCEPTION 'Ca khoảng thống kê ngược không bị từ chối';
    EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Đạt: kỳ thống kê sai: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_thong_ke_soat_ve('CNXXX','2026-12-01','2026-12-31',v_ket_qua);
        RAISE EXCEPTION 'Ca thống kê nhầm chi nhánh không bị từ chối';
    EXCEPTION WHEN no_data_found THEN RAISE NOTICE 'Đạt: chi nhánh thống kê sai: %', SQLERRM;
    END;
    BEGIN
        PERFORM * FROM cinema.fn_tam_tinh_don('DHXXX');
        RAISE EXCEPTION 'Ca tính tiền đơn không tồn tại không bị từ chối';
    EXCEPTION WHEN no_data_found THEN RAISE NOTICE 'Đạt: đơn không tồn tại: %', SQLERRM;
    END;
    BEGIN
        PERFORM * FROM cinema.fn_tim_gia_ve('SC001','A3');
        RAISE EXCEPTION 'Ca áp giá ghế bảo trì không bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2004' THEN RAISE NOTICE 'Đạt: ghế bảo trì: %', SQLERRM;
    END;
END
$$;
ROLLBACK;
