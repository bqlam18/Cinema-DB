-- Chạy trọn tệp sau khi cài bộ SQL của nhóm. ROLLBACK hoàn tác dữ liệu thử.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

-- 2.3. Số vé theo ngày chiếu, khoản thu theo ngày xác nhận.
CALL cinema.sp_thong_ke_doanh_thu_phim('2026-11-01', '2026-11-30', 0, NULL, NULL, NULL);
-- Cùng 2 vé. Xem Messages để thấy PH001 đổi từ Bán chạy thành Có doanh thu.
CALL cinema.sp_thong_ke_doanh_thu_phim('2026-11-01', '2026-11-30', 0, NULL, NULL, NULL,
    p_nguong_ban_chay => 3);
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh('2026-11-01', '2026-11-30', 0, 'HOAT_DONG', NULL, NULL, NULL, NULL);
-- Cùng 189.000 đồng tại CN001. Ngưỡng 200.000 đổi xếp loại thành Có khoản thu.
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh('2026-11-01', '2026-11-30', 0, 'HOAT_DONG', 'CN001', NULL, NULL, NULL,
    p_nguong_doanh_thu_tot => 200000);
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh('2026-11-01', '2026-11-30', 0, 'HOAT_DONG', 'CN003', NULL, NULL, NULL);

-- Tháng 12 với dữ liệu Trang đã nạp. Kỳ vọng 7 vé và 885.000 đồng thực thu.
CALL cinema.sp_thong_ke_doanh_thu_phim('2026-12-01', '2026-12-31', 1, NULL, NULL, NULL);
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh('2026-12-01', '2026-12-31', 0, 'HOAT_DONG', NULL, NULL, NULL, NULL);

DO $$
DECLARE
    v_so_don integer;
    v_tien numeric;
    v_ket_qua jsonb;
BEGIN
    BEGIN
        CALL cinema.sp_thong_ke_doanh_thu_phim('2026-11-01', '2026-11-30', 0, NULL, v_so_don, v_tien, 0);
        RAISE EXCEPTION 'Ca ngưỡng số vé bằng 0 chưa bị từ chối';
    EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Đạt 22023: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh(
            '2026-11-01', '2026-11-30', 0, 'HOAT_DONG', NULL, v_so_don, v_tien, v_ket_qua, -1);
        RAISE EXCEPTION 'Ca ngưỡng khoản thu âm chưa bị từ chối';
    EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Đạt 22023: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_thong_ke_doanh_thu_phim('2026-12-01', '2026-11-30', 0, NULL, v_so_don, v_tien);
        RAISE EXCEPTION 'Ca đảo khoảng ngày chưa bị từ chối';
    EXCEPTION WHEN invalid_parameter_value THEN RAISE NOTICE 'Đạt 22023: %', SQLERRM;
    END;
    BEGIN
        CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh('2026-11-01', '2026-11-30', 0, 'HOAT_DONG', 'CNXXX', v_so_don, v_tien, v_ket_qua);
        RAISE EXCEPTION 'Ca sai mã chi nhánh chưa bị từ chối';
    EXCEPTION WHEN no_data_found THEN RAISE NOTICE 'Đạt P0002: %', SQLERRM;
    END;
END;
$$;

ROLLBACK;
