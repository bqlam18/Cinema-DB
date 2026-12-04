-- Chạy trọn tệp sau khi cài bộ SQL của nhóm. ROLLBACK hoàn tác dữ liệu thử.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

-- 2.2.b. Đơn sản phẩm thu 50.000đ ghi 5 điểm, hoàn 50.000đ thu hồi 5 điểm.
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

ROLLBACK;
