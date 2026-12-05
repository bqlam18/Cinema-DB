-- Tạo suất demo bằng ngày hiện tại của PostgreSQL. Các ID theo ngày cho phép chạy lại an toàn.
BEGIN;
SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh';

INSERT INTO cinema.phong_chieu (ma_phong, ten_phong, suc_chua_thiet_ke, trang_thai, ma_chi_nhanh)
SELECT 'PCW' || right(ma_chi_nhanh, 3), 'Phòng 2 · Demo web', 48, 'HOAT_DONG', ma_chi_nhanh
FROM cinema.chi_nhanh WHERE ma_chi_nhanh IN ('CN001','CN002','CN003')
ON CONFLICT DO NOTHING;

INSERT INTO cinema.dinh_dang_ho_tro (ma_phong, dinh_dang_ho_tro)
SELECT ma_phong, '2D' FROM cinema.phong_chieu WHERE ma_phong IN ('PCW001','PCW002','PCW003')
ON CONFLICT DO NOTHING;

INSERT INTO cinema.ghe (ma_phong, so_ghe, hang_ghe, vi_tri_trong_hang, loai_ghe, tinh_trang_vat_ly)
SELECT p.ma_phong, chr(64 + h) || v, chr(64 + h), v,
       CASE h WHEN 5 THEN 'VIP' WHEN 6 THEN 'DOI' ELSE 'THUONG' END,
       CASE WHEN h = 1 AND v = 8 THEN 'BAO_TRI' ELSE 'SU_DUNG_DUOC' END
FROM cinema.phong_chieu p CROSS JOIN generate_series(1,6) h CROSS JOIN generate_series(1,8) v
WHERE p.ma_phong IN ('PCW001','PCW002','PCW003')
ON CONFLICT DO NOTHING;

WITH lich AS (
    SELECT r.ma_phong, p.ma_phim, p.thoi_luong_phut,
           'SW' || to_char(CURRENT_DATE + n, 'YYMMDD') || right(r.ma_phong, 3) || slot.stt AS ma_suat,
           ((CURRENT_DATE + n) + slot.gio) AT TIME ZONE 'Asia/Ho_Chi_Minh' AS bat_dau
    FROM cinema.phong_chieu r
    JOIN cinema.chi_nhanh cn USING (ma_chi_nhanh)
    CROSS JOIN generate_series(0,7) n
    CROSS JOIN (VALUES ('1','PH001',TIME '20:15'), ('2','PH002',TIME '16:30'),
                       ('3','PH003',TIME '12:45'), ('4','PH004',TIME '08:30'),
                       ('5','PH005',TIME '22:45')) AS slot(stt, ma_phim, gio)
    JOIN cinema.phim p ON p.ma_phim = slot.ma_phim
    JOIN cinema.dinh_dang_co_the_co f ON f.ma_phim = p.ma_phim AND f.dinh_dang_co_the_co = '2D'
    WHERE r.ma_phong IN ('PCW001','PCW002','PCW003') AND cn.trang_thai = 'HOAT_DONG'
      AND r.trang_thai = 'HOAT_DONG' AND p.trang_thai = 'DANG_CHIEU'
      AND CURRENT_DATE + n BETWEEN p.ngay_bat_dau_duoc_chieu AND p.ngay_ket_thuc_duoc_chieu
      AND (CURRENT_DATE + n) + slot.gio + make_interval(mins => p.thoi_luong_phut)
          <= (p.ngay_ket_thuc_duoc_chieu + 1)::timestamp
)
INSERT INTO cinema.suat_chieu (ma_suat, thoi_diem_bat_dau, thoi_luong_ap_dung, dinh_dang, trang_thai, ma_phim, ma_phong)
SELECT ma_suat, bat_dau, thoi_luong_phut, '2D', 'DA_LEN_LICH', ma_phim, ma_phong
FROM lich WHERE bat_dau > statement_timestamp() + interval '5 minutes'
ORDER BY bat_dau, ma_suat
ON CONFLICT DO NOTHING;

INSERT INTO cinema.phu_de (ma_suat, phu_de)
SELECT ma_suat, 'Tiếng Việt' FROM cinema.suat_chieu
WHERE ma_phim = 'PH002' AND ma_suat LIKE 'SW%' AND thoi_diem_bat_dau > statement_timestamp()
ON CONFLICT DO NOTHING;

WITH can_gia AS (
    SELECT s.ma_suat, r.ma_chi_nhanh, s.dinh_dang, h.loai_ghe, h.stt,
           s.thoi_diem_bat_dau::date AS ngay, s.thoi_diem_bat_dau::time AS gio,
           CASE WHEN extract(isodow FROM s.thoi_diem_bat_dau) >= 6 THEN 'CUOI_TUAN' ELSE 'NGAY_THUONG' END AS nhom_ngay
    FROM cinema.suat_chieu s JOIN cinema.phong_chieu r USING (ma_phong)
    CROSS JOIN (VALUES ('THUONG','1'), ('VIP','2'), ('DOI','3')) h(loai_ghe, stt)
    WHERE s.ma_suat LIKE 'SW%' AND s.trang_thai = 'DA_LEN_LICH' AND s.thoi_diem_bat_dau > statement_timestamp()
)
INSERT INTO cinema.bang_gia (ma_gia, loai_ghe, dinh_dang, nhom_ngay, gio_tu, gio_den,
    hieu_luc_tu, hieu_luc_den, don_gia, ma_chi_nhanh)
SELECT 'B' || ma_suat || stt, loai_ghe, dinh_dang, nhom_ngay, gio, gio + interval '1 minute', ngay, ngay,
       CASE loai_ghe WHEN 'VIP' THEN 120000 WHEN 'DOI' THEN 160000 ELSE 90000 END, ma_chi_nhanh
FROM can_gia c
WHERE NOT EXISTS (
    SELECT 1 FROM cinema.bang_gia g
    WHERE g.ma_chi_nhanh = c.ma_chi_nhanh AND g.loai_ghe = c.loai_ghe AND g.dinh_dang = c.dinh_dang
      AND g.nhom_ngay = c.nhom_ngay AND c.ngay BETWEEN g.hieu_luc_tu AND g.hieu_luc_den
      AND c.gio >= g.gio_tu AND c.gio < g.gio_den
)
ON CONFLICT DO NOTHING;

INSERT INTO cinema.khuyen_mai
    (ma_khuyen_mai, ma_nhap, ten, bat_dau, ket_thuc, gia_tri_don_toi_thieu, gioi_han_luot_dung, trang_thai)
VALUES ('KMWEB01','WEBGIAM10','Voucher demo giảm 10%', CURRENT_DATE, CURRENT_DATE + 30, 100000, NULL, 'HOAT_DONG'),
       ('KMWEB02','WEBTANGNUOC','Coupon demo tặng nước', CURRENT_DATE, CURRENT_DATE + 30, 50000, NULL, 'HOAT_DONG')
ON CONFLICT (ma_khuyen_mai) DO UPDATE SET ket_thuc = greatest(cinema.khuyen_mai.ket_thuc, excluded.ket_thuc);
INSERT INTO cinema.voucher VALUES ('KMWEB01','PHAN_TRAM',10,50000) ON CONFLICT DO NOTHING;
INSERT INTO cinema.coupon VALUES ('KMWEB02',1,'SP002') ON CONFLICT DO NOTHING;
INSERT INTO cinema.ap_dung_chi_nhanh VALUES ('KMWEB01','CN001'), ('KMWEB02','CN002') ON CONFLICT DO NOTHING;
INSERT INTO cinema.ap_dung_phim VALUES ('KMWEB01','PH001') ON CONFLICT DO NOTHING;

COMMIT;
