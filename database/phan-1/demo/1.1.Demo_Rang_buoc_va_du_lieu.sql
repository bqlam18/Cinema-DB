-- Chạy sau khi nạp dữ liệu mẫu, cài CHECK 08 và ho-tro/kiem_tra_khuyen_mai.sql.
SELECT count(*) AS so_bang
FROM information_schema.tables
WHERE table_schema = 'cinema' AND table_type = 'BASE TABLE';

SELECT f.ma_phim,f.dinh_dang_co_the_co FROM cinema.dinh_dang_co_the_co f ORDER BY 1,2;
SELECT ma_suat,phu_de FROM cinema.phu_de ORDER BY 1,2;
SELECT * FROM cinema.v_diem_thanh_vien ORDER BY ma_the;
SELECT * FROM cinema.v_luot_khuyen_mai ORDER BY ma_khuyen_mai;

WITH mau(stt, kich_ban, ma_don, ma_nhap, mong_doi, luc) AS (
    VALUES
    (1,'Đúng phim, đúng chi nhánh','DH011','VE2D20','OK',TIMESTAMPTZ '2026-12-05 18:32+07'),
    (2,'Coupon tại CN001','DH011','TANGNUOC','OK','2026-12-05 18:32+07'),
    (3,'Mã dùng ở chi nhánh khác','DH012','VE2D20','SAI_CHI_NHANH','2026-12-05 18:32+07'),
    (4,'Chưa đạt 150.000 đồng','DH012','GIAM20000','CHUA_DAT_TOI_THIEU','2026-12-05 18:32+07'),
    (5,'Mã không tồn tại','DH011','KHONG_CO','KHONG_CO_MA','2026-12-05 18:32+07'),
    (6,'Đơn đã hết hạn','DH011','VE2D20','NGOAI_HAN_DON','2026-12-05 18:35+07'),
    (7,'Đơn đã xác nhận','DH001','VE2D20','DON_KHONG_CHO_THANH_TOAN','2026-11-29 17:52+07')
)
SELECT m.stt, m.kich_ban, m.ma_don, m.ma_nhap, k.ma_phim, k.ma_chi_nhanh,
       k.hop_le, k.ma_ly_do, m.mong_doi, k.ma_ly_do = m.mong_doi AS dat,
       k.tam_tinh, k.tien_giam_de_xuat, k.ma_qua_tang, k.so_luong_qua_tang
FROM mau m
CROSS JOIN LATERAL cinema.kiem_tra_khuyen_mai(
   m.ma_don, m.ma_nhap, m.luc
) k
ORDER BY m.stt;

-- Bằng chứng dữ liệu đa dạng cho mục 1.3.
SELECT s.ma_suat, g.so_ghe, bg.loai_ghe, bg.nhom_ngay, s.dinh_dang, g.don_gia_ve
FROM cinema.dat_ghe g JOIN cinema.suat_chieu s USING (ma_suat)
JOIN cinema.bang_gia bg ON bg.ma_gia = g.ma_gia
WHERE g.ma_don IN ('DH006', 'DH009') ORDER BY g.ma_don, g.so_thu_tu;

SELECT d.ma_don, d.trang_thai AS trang_thai_don, t.trang_thai AS trang_thai_thu, t.so_tien, t.so_tien_hoan
FROM cinema.don_hang d JOIN cinema.thanh_toan t USING (ma_don)
WHERE d.ma_don = 'DH008';

SELECT tc.table_name, count(*) AS so_check
FROM information_schema.table_constraints tc
WHERE tc.constraint_schema = 'cinema' AND tc.constraint_type = 'CHECK'
  AND tc.constraint_name LIKE 'ck_%'
GROUP BY tc.table_name ORDER BY tc.table_name;

-- Các phép soát mẫu, không phải ràng buộc được tự cưỡng chế khi ghi. Kỳ vọng 0 lỗi mỗi câu.
SELECT count(*) AS sai_nhanh_tai_khoan
FROM cinema.tai_khoan t
LEFT JOIN cinema.khach_hang k USING (ma_tai_khoan)
LEFT JOIN cinema.nhan_vien n USING (ma_tai_khoan)
WHERE (k.ma_tai_khoan IS NULL) = (n.ma_tai_khoan IS NULL);

SELECT count(*) AS sai_nhanh_khuyen_mai
FROM cinema.khuyen_mai k
LEFT JOIN cinema.voucher v USING (ma_khuyen_mai)
LEFT JOIN cinema.coupon q USING (ma_khuyen_mai)
WHERE (v.ma_khuyen_mai IS NULL) = (q.ma_khuyen_mai IS NULL);

SELECT count(*) AS giao_dich_diem_sai_chu_the
FROM cinema.lich_su_diem l
JOIN cinema.the_thanh_vien t USING (ma_the)
JOIN cinema.don_hang d USING (ma_don)
WHERE t.ma_tai_khoan_khach_hang <> d.ma_tai_khoan_khach_hang;

SELECT count(*) AS danh_gia_khong_co_ve_da_soat
FROM cinema.danh_gia dg
WHERE NOT EXISTS (
    SELECT 1
    FROM cinema.ve v JOIN cinema.don_hang d ON d.ma_don=v.ma_don
    JOIN cinema.suat_chieu s ON s.ma_suat=d.ma_suat
    WHERE d.ma_tai_khoan_khach_hang=dg.ma_tai_khoan_khach_hang AND s.ma_phim=dg.ma_phim
      AND d.trang_thai='DA_XAC_NHAN' AND v.trang_thai='DA_SU_DUNG' AND v.thoi_diem_soat <= dg.thoi_diem_gui
);

-- Minh họa CHECK thời lượng dương. Khối xử lý ngoại lệ hoàn tác thao tác thử.
DO $demo_check$
DECLARE
    ten_rang_buoc text;
BEGIN
    UPDATE cinema.phim SET thoi_luong_phut = 0 WHERE ma_phim = 'PH001';
    RAISE EXCEPTION 'Ca thử thời lượng 0 phút chưa bị từ chối';
EXCEPTION WHEN check_violation THEN
    GET STACKED DIAGNOSTICS ten_rang_buoc = CONSTRAINT_NAME;
    IF ten_rang_buoc <> 'ck_phim_thoi_luong' THEN
        RAISE;
    END IF;
    RAISE NOTICE 'Đạt 23514: ràng buộc % từ chối thời lượng 0 phút.', ten_rang_buoc;
END;
$demo_check$;

-- CHECK 08 từ chối vé đã sử dụng thiếu thời điểm soát.
DO $demo_soat_ve$
DECLARE
    ten_rang_buoc text;
BEGIN
    UPDATE cinema.ve SET trang_thai = 'DA_SU_DUNG', thoi_diem_soat = NULL WHERE ma_ve = 'VE004';
    RAISE EXCEPTION 'Ca thử vé đã sử dụng thiếu thời điểm soát chưa bị từ chối';
EXCEPTION WHEN check_violation THEN
    GET STACKED DIAGNOSTICS ten_rang_buoc = CONSTRAINT_NAME;
    IF ten_rang_buoc <> 'ck_ve_trang_thai_soat' THEN
        RAISE;
    END IF;
    RAISE NOTICE 'Đạt 23514: ràng buộc % yêu cầu thời điểm soát cho vé đã sử dụng.', ten_rang_buoc;
END;
$demo_soat_ve$;
