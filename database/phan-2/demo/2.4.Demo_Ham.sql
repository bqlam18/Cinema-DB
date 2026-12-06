-- Chạy trọn tệp sau khi cài bộ SQL của nhóm. ROLLBACK hoàn tác dữ liệu thử.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

-- 2.4: Hai hàm của Trang. Có thể gọi một tham số để dùng giờ DB.
SELECT * FROM cinema.fn_tinh_tong_tien_don('DH001');
SELECT * FROM cinema.fn_tinh_tong_tien_don('DH011', TIMESTAMPTZ '2026-12-05 18:32+07');
SELECT * FROM cinema.fn_so_do_ghe_suat_chieu('SC001');
SELECT * FROM cinema.fn_so_do_ghe_suat_chieu('SC008', TIMESTAMPTZ '2026-12-05 18:32+07');
SELECT * FROM cinema.fn_so_do_ghe_suat_chieu('SC008', TIMESTAMPTZ '2026-12-05 18:35+07');

DO $$
BEGIN
    BEGIN
        PERFORM * FROM cinema.fn_tinh_tong_tien_don('DH011', TIMESTAMPTZ '2026-12-05 18:35+07');
        RAISE EXCEPTION 'Ca tính tiền đơn đã hết hạn chưa bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2002' THEN RAISE NOTICE 'Đạt P2002: %', SQLERRM;
    END;
    BEGIN
        PERFORM * FROM cinema.fn_so_do_ghe_suat_chieu('SCXXX');
        RAISE EXCEPTION 'Ca sai mã suất chưa bị từ chối';
    EXCEPTION WHEN no_data_found THEN RAISE NOTICE 'Đạt P0002: %', SQLERRM;
    END;
END;
$$;

ROLLBACK;
