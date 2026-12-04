-- Chạy trọn tệp sau khi cài bộ SQL của nhóm. ROLLBACK hoàn tác dữ liệu thử.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

-- 2.1: Thêm, sửa, xóa PHDEMO01 với ba thủ tục của Hậu.
CALL cinema.sp_them_phim('PHDEMO01', 'Phim thử', 100, '2026-11-01', '2026-12-31', p_tom_tat => 'Mô tả thử');
SELECT ma_phim, ten_phim, thoi_luong_phut, tom_tat FROM cinema.phim WHERE ma_phim = 'PHDEMO01';
CALL cinema.sp_cap_nhat_phim('PHDEMO01', p_thoi_luong_phut => 105);
SELECT ma_phim, thoi_luong_phut, tom_tat FROM cinema.phim WHERE ma_phim = 'PHDEMO01';
CALL cinema.sp_cap_nhat_phim('PHDEMO01', p_ghi_day_du => true);
SELECT ma_phim, tom_tat IS NULL AS da_xoa_mo_ta FROM cinema.phim WHERE ma_phim = 'PHDEMO01';
CALL cinema.sp_xoa_phim('PHDEMO01');
SELECT count(*) AS so_phim_sau_xoa FROM cinema.phim WHERE ma_phim = 'PHDEMO01';

DO $$
BEGIN
    BEGIN
        CALL cinema.sp_them_phim('PH001', 'Trùng mã', 100, '2026-11-01', '2026-12-31');
        RAISE EXCEPTION 'Ca trùng mã chưa bị từ chối';
    EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'Đạt 23505: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_cap_nhat_phim('PHDEMO01', p_ten_phim => 'Không tồn tại');
        RAISE EXCEPTION 'Ca sửa phim không tồn tại chưa bị từ chối';
    EXCEPTION WHEN no_data_found THEN RAISE NOTICE 'Đạt P0002: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_cap_nhat_phim('PH001', p_ngay_ket_thuc_duoc_chieu => '2026-11-01');
        RAISE EXCEPTION 'Ca thu hẹp kỳ chiếu làm mất lịch chưa bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2003' THEN RAISE NOTICE 'Đạt P2003: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_xoa_phim('PH001');
        RAISE EXCEPTION 'Ca xóa phim còn tham chiếu chưa bị từ chối';
    EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'Đạt 23503: %', SQLERRM;
    END;
END;
$$;

ROLLBACK;
