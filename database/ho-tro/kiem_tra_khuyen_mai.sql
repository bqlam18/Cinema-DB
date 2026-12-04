-- Kiểm tra trước khi áp mã vào đơn đang chờ thanh toán; không ghi hoặc giữ lượt.
-- Mốc p_luc_kiem_tra dành cho kiểm thử; khi tích hợp lấy giờ DB, không nhận giờ từ client.
CREATE OR REPLACE FUNCTION cinema.kiem_tra_khuyen_mai(
    p_ma_don text, p_ma_nhap text, p_luc_kiem_tra timestamptz DEFAULT statement_timestamp()
)
RETURNS TABLE (
    hop_le boolean, ma_ly_do text, thong_bao text,
    ma_khuyen_mai varchar(20), ma_phim varchar(20), ma_chi_nhanh varchar(20),
    tam_tinh numeric, so_luot_da_dung bigint, tien_giam_de_xuat numeric,
    ma_qua_tang varchar(20), so_luong_qua_tang integer
)
LANGUAGE sql STABLE
AS $fn$
WITH du_lieu AS (
    SELECT d.ma_don, d.trang_thai AS trang_thai_don, d.thoi_diem_tao, d.han_thanh_toan,
           d.ma_suat, d.ma_khuyen_mai AS km_da_ap,
           d.ma_chi_nhanh, cn.trang_thai AS trang_thai_chi_nhanh,
           s.ma_phim, s.trang_thai AS trang_thai_suat, s.thoi_diem_bat_dau,
           p.ma_chi_nhanh AS chi_nhanh_suat,
           k.ma_khuyen_mai, k.bat_dau, k.ket_thuc, k.trang_thai AS trang_thai_km,
           coalesce(k.gia_tri_don_toi_thieu,0) AS gia_tri_don_toi_thieu,
           k.gioi_han_luot_dung, coalesce(l.so_luot_da_dung,0) AS so_luot_da_dung,
           v.ma_khuyen_mai IS NOT NULL AS la_voucher,
           q.ma_khuyen_mai IS NOT NULL AS la_coupon,
           v.kieu_giam, v.gia_tri_giam, v.muc_giam_toi_da,
           q.ma_san_pham AS ma_qua_tang, q.so_luong_qua_tang,
           qsp.trang_thai AS trang_thai_qua, b.trang_thai_ban, b.so_luong_ton,
           g.so_ghe_hieu_luc, g.so_ghe_dung_phong,
           h.so_dong_sp, h.so_luong_mua_cung_qua,
           g.tien_ve + h.tien_sp AS tam_tinh,
           EXISTS (SELECT 1 FROM cinema.khuyen_mai_ap_dung_chi_nhanh x
                   WHERE x.ma_khuyen_mai = k.ma_khuyen_mai) AS co_pham_vi_chi_nhanh,
           EXISTS (SELECT 1 FROM cinema.khuyen_mai_ap_dung_chi_nhanh x
                   WHERE x.ma_khuyen_mai = k.ma_khuyen_mai AND x.ma_chi_nhanh = d.ma_chi_nhanh) AS dung_chi_nhanh,
           EXISTS (SELECT 1 FROM cinema.khuyen_mai_ap_dung_phim x
                   WHERE x.ma_khuyen_mai = k.ma_khuyen_mai) AS co_gioi_han_phim,
           EXISTS (SELECT 1 FROM cinema.khuyen_mai_ap_dung_phim x
                   WHERE x.ma_khuyen_mai = k.ma_khuyen_mai AND x.ma_phim = s.ma_phim) AS dung_phim
    FROM (VALUES (1)) AS tham_so(dummy)
    LEFT JOIN cinema.don_hang d ON d.ma_don = p_ma_don
    LEFT JOIN cinema.chi_nhanh cn ON cn.ma_chi_nhanh = d.ma_chi_nhanh
    LEFT JOIN cinema.suat_chieu s ON s.ma_suat = d.ma_suat
    LEFT JOIN cinema.phong_chieu p ON p.ma_phong = s.ma_phong
    LEFT JOIN cinema.khuyen_mai k ON k.ma_nhap = btrim(p_ma_nhap)
    LEFT JOIN cinema.v_luot_khuyen_mai l ON l.ma_khuyen_mai = k.ma_khuyen_mai
    LEFT JOIN cinema.voucher v ON v.ma_khuyen_mai = k.ma_khuyen_mai
    LEFT JOIN cinema.coupon q ON q.ma_khuyen_mai = k.ma_khuyen_mai
    LEFT JOIN cinema.san_pham qsp ON qsp.ma_san_pham = q.ma_san_pham
    LEFT JOIN cinema.chi_nhanh_ban_san_pham b
           ON b.ma_san_pham = q.ma_san_pham AND b.ma_chi_nhanh = d.ma_chi_nhanh
    CROSS JOIN LATERAL (
        SELECT count(*) AS so_ghe_hieu_luc,
               count(*) FILTER (WHERE dg.ma_phong = s.ma_phong) AS so_ghe_dung_phong,
               coalesce(sum(dg.don_gia_ve),0) AS tien_ve
        FROM cinema.dat_ghe dg
        WHERE dg.ma_don = d.ma_don AND dg.trang_thai = 'DANG_GIU'
          AND dg.thoi_diem_giu <= p_luc_kiem_tra AND p_luc_kiem_tra < dg.han_giu
    ) g
    CROSS JOIN LATERAL (
        SELECT count(*) AS so_dong_sp, coalesce(sum(hd.so_luong) FILTER (WHERE hd.ma_san_pham = q.ma_san_pham),0)
                     AS so_luong_mua_cung_qua,
               coalesce(sum(hd.so_luong * hd.don_gia_tai_dat),0) AS tien_sp
        FROM cinema.gom_san_pham hd WHERE hd.ma_don = d.ma_don
    ) h
), danh_gia AS (
    SELECT a.*,
      CASE
        WHEN p_luc_kiem_tra IS NULL THEN 'THIEU_THOI_DIEM'
        WHEN a.ma_don IS NULL THEN 'KHONG_CO_DON'
        WHEN a.ma_khuyen_mai IS NULL THEN 'KHONG_CO_MA'
        WHEN a.trang_thai_don <> 'CHO_THANH_TOAN' THEN 'DON_KHONG_CHO_THANH_TOAN'
        WHEN p_luc_kiem_tra < a.thoi_diem_tao OR p_luc_kiem_tra >= a.han_thanh_toan THEN 'NGOAI_HAN_DON'
        WHEN a.km_da_ap IS NOT NULL AND a.km_da_ap <> a.ma_khuyen_mai THEN 'DA_CO_MA_KHAC'
        WHEN a.trang_thai_chi_nhanh IS DISTINCT FROM 'HOAT_DONG' THEN 'CHI_NHANH_NGUNG_HOAT_DONG'
        WHEN a.trang_thai_km IS DISTINCT FROM 'HOAT_DONG' THEN 'MA_KHONG_HOAT_DONG'
        WHEN p_luc_kiem_tra < a.bat_dau OR p_luc_kiem_tra >= a.ket_thuc THEN 'NGOAI_HIEU_LUC'
        WHEN a.ma_suat IS NOT NULL AND (a.chi_nhanh_suat IS DISTINCT FROM a.ma_chi_nhanh
               OR a.trang_thai_suat IN ('DA_HUY','DA_KET_THUC')
               OR a.thoi_diem_bat_dau - INTERVAL '5 minutes' <= p_luc_kiem_tra)
          THEN 'SUAT_KHONG_HOP_LE'
        WHEN a.so_ghe_hieu_luc <> a.so_ghe_dung_phong THEN 'GHE_SAI_PHONG'
        WHEN NOT a.co_pham_vi_chi_nhanh THEN 'CHUA_CAU_HINH_CHI_NHANH'
        WHEN NOT a.dung_chi_nhanh THEN 'SAI_CHI_NHANH'
        WHEN a.co_gioi_han_phim AND (a.ma_phim IS NULL OR a.so_ghe_hieu_luc = 0) THEN 'CAN_VE_PHIM'
        WHEN a.co_gioi_han_phim AND NOT a.dung_phim THEN 'SAI_PHIM'
        WHEN a.ma_suat IS NOT NULL AND a.so_ghe_hieu_luc = 0 THEN 'KHONG_CO_GHE_HIEU_LUC'
        WHEN a.so_ghe_hieu_luc + a.so_dong_sp = 0 THEN 'DON_RONG'
        WHEN a.la_voucher = a.la_coupon THEN 'SAI_LOAI_KHUYEN_MAI'
        WHEN a.tam_tinh < a.gia_tri_don_toi_thieu THEN 'CHUA_DAT_TOI_THIEU'
        WHEN a.gioi_han_luot_dung IS NOT NULL AND a.so_luot_da_dung >= a.gioi_han_luot_dung THEN 'HET_LUOT'
        WHEN a.la_voucher AND (a.kieu_giam NOT IN ('PHAN_TRAM','SO_TIEN') OR a.gia_tri_giam <= 0
               OR (a.kieu_giam = 'PHAN_TRAM' AND a.gia_tri_giam > 100)
               OR a.muc_giam_toi_da <= 0) THEN 'VOUCHER_SAI_CAU_HINH'
        WHEN a.la_coupon AND (a.so_luong_qua_tang <= 0 OR a.trang_thai_qua IS DISTINCT FROM 'DANG_BAN'
              OR a.trang_thai_ban IS DISTINCT FROM 'DANG_BAN'
              OR coalesce(a.so_luong_ton,0) < a.so_luong_qua_tang + a.so_luong_mua_cung_qua)
          THEN 'QUA_KHONG_KHA_DUNG'
        ELSE 'OK'
      END AS ly_do
    FROM du_lieu a
)
SELECT a.ly_do = 'OK', a.ly_do,
       CASE a.ly_do
         WHEN 'OK' THEN 'Khuyến mãi hợp lệ tại thời điểm kiểm tra.'
         WHEN 'KHONG_CO_DON' THEN 'Không tìm thấy đơn.'
         WHEN 'KHONG_CO_MA' THEN 'Không tìm thấy mã nhập.'
         WHEN 'SAI_PHIM' THEN 'Mã không áp dụng cho phim trong đơn.'
         WHEN 'SAI_CHI_NHANH' THEN 'Mã chưa được cấp cho chi nhánh của đơn.'
         WHEN 'CHUA_CAU_HINH_CHI_NHANH' THEN 'Mã chưa có chi nhánh áp dụng.'
         WHEN 'CAN_VE_PHIM' THEN 'Mã yêu cầu đơn có vé phim còn hiệu lực.'
         WHEN 'HET_LUOT' THEN 'Mã đã hết lượt.'
         WHEN 'QUA_KHONG_KHA_DUNG' THEN 'Quà không bán tại chi nhánh hoặc không đủ tồn.'
         WHEN 'CHUA_DAT_TOI_THIEU' THEN 'Đơn chưa đạt giá trị tối thiểu.'
         WHEN 'NGOAI_HIEU_LUC' THEN 'Mã chưa bắt đầu hoặc đã hết hạn.'
         ELSE replace(a.ly_do,'_',' ')
       END,
       a.ma_khuyen_mai, a.ma_phim, a.ma_chi_nhanh, a.tam_tinh, a.so_luot_da_dung,
       CASE WHEN a.ly_do = 'OK' THEN
         CASE WHEN a.la_voucher THEN round(least(a.tam_tinh, a.muc_giam_toi_da,
            CASE WHEN a.kieu_giam = 'PHAN_TRAM' THEN a.tam_tinh * a.gia_tri_giam / 100
                 ELSE a.gia_tri_giam END), 2) ELSE 0::numeric END
       END,
       CASE WHEN a.ly_do = 'OK' THEN a.ma_qua_tang END,
       CASE WHEN a.ly_do = 'OK' THEN a.so_luong_qua_tang END
FROM danh_gia a
$fn$;
