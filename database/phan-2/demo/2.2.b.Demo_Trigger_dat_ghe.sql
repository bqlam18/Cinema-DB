-- 2.2.b. Giải phóng ghế giữ quá hạn đồng thời đổi trạng thái đơn. ROLLBACK giữ nguyên mẫu.
BEGIN;

SELECT g.ma_don, g.so_ghe, g.trang_thai AS trang_thai_ghe, d.trang_thai AS trang_thai_don,
       d.han_thanh_toan <= clock_timestamp() AS da_qua_han
FROM cinema.dat_ghe AS g JOIN cinema.don_hang AS d USING (ma_don)
WHERE g.ma_don = 'DHV801';

DO $$
BEGIN
    BEGIN
        DELETE FROM cinema.dat_ghe WHERE ma_don = 'DHV801' AND so_thu_tu = 1;
        RAISE EXCEPTION 'Ca xóa dòng giữ ghế chưa bị từ chối';
    EXCEPTION WHEN SQLSTATE 'P2002' THEN RAISE NOTICE 'Đạt P2002: %', SQLERRM;
    END;
END;
$$;

UPDATE cinema.dat_ghe SET trang_thai = 'DA_GIAI_PHONG'
WHERE ma_don = 'DHV801' AND so_thu_tu = 1;

SELECT g.ma_don, g.so_ghe, g.trang_thai AS trang_thai_ghe, d.trang_thai AS trang_thai_don
FROM cinema.dat_ghe AS g JOIN cinema.don_hang AS d USING (ma_don)
WHERE g.ma_don = 'DHV801';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM cinema.dat_ghe AS g JOIN cinema.don_hang AS d USING (ma_don)
        WHERE g.ma_don = 'DHV801' AND g.so_thu_tu = 1
          AND g.trang_thai = 'DA_GIAI_PHONG' AND d.trang_thai = 'HET_HAN'
    ) THEN
        RAISE EXCEPTION 'Trigger chưa đồng bộ ghế và đơn quá hạn';
    END IF;
    RAISE NOTICE 'Đạt: một UPDATE trên dat_ghe đã cập nhật trạng thái cả dat_ghe và don_hang.';
END;
$$;

ROLLBACK;
