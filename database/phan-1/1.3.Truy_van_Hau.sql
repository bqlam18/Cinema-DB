-- 1.3. Hai câu gom nhóm tách từ SELECT trong thủ tục thống kê của Hậu v2.

-- Số suất, số vé và tiền vé trước ưu đãi theo phim trong tháng 12/2026.
WITH tham_so AS (
    SELECT TIMESTAMPTZ '2026-12-01 00:00+07' AS tu_luc,
           TIMESTAMPTZ '2027-01-01 00:00+07' AS den_luc
)
SELECT p.ma_phim, p.ten_phim, count(DISTINCT sc.ma_suat) AS so_suat,
       count(dg.so_thu_tu) AS so_ve, coalesce(sum(dg.don_gia_ve), 0) AS doanh_thu_ve
FROM cinema.phim AS p
CROSS JOIN tham_so AS ts
LEFT JOIN cinema.suat_chieu AS sc
  ON sc.ma_phim = p.ma_phim AND sc.trang_thai <> 'DA_HUY'
 AND sc.thoi_diem_bat_dau >= ts.tu_luc AND sc.thoi_diem_bat_dau < ts.den_luc
LEFT JOIN cinema.don_hang AS dh ON dh.ma_suat = sc.ma_suat AND dh.trang_thai = 'DA_XAC_NHAN'
LEFT JOIN cinema.dat_ghe AS dg ON dg.ma_don = dh.ma_don AND dg.trang_thai = 'DA_CHOT'
GROUP BY p.ma_phim, p.ten_phim
ORDER BY doanh_thu_ve DESC, p.ma_phim;

-- Đơn thanh toán thành công, giảm giá và số tiền thực thu theo chi nhánh trong tháng 12/2026.
WITH tham_so AS (
    SELECT TIMESTAMPTZ '2026-12-01 00:00+07' AS tu_luc,
           TIMESTAMPTZ '2027-01-01 00:00+07' AS den_luc
), thu_theo_rap AS (
    SELECT dh.ma_chi_nhanh, count(*) AS so_don,
           coalesce(sum(dh.tien_giam_ap_dung), 0) AS tong_giam, sum(tt.so_tien) AS doanh_thu
    FROM cinema.don_hang AS dh
    JOIN cinema.thanh_toan AS tt USING (ma_don)
    CROSS JOIN tham_so AS ts
    WHERE dh.trang_thai = 'DA_XAC_NHAN' AND tt.trang_thai = 'THANH_CONG'
      AND tt.thoi_diem_hoan IS NULL AND coalesce(tt.so_tien_hoan, 0) = 0
      AND tt.thoi_diem_xac_nhan >= ts.tu_luc AND tt.thoi_diem_xac_nhan < ts.den_luc
    GROUP BY dh.ma_chi_nhanh
)
SELECT cn.ma_chi_nhanh, cn.ten_chi_nhanh, coalesce(t.so_don, 0) AS so_don,
       coalesce(t.tong_giam, 0) AS tong_giam, coalesce(t.doanh_thu, 0) AS doanh_thu
FROM cinema.chi_nhanh AS cn
LEFT JOIN thu_theo_rap AS t USING (ma_chi_nhanh)
WHERE cn.trang_thai = 'HOAT_DONG'
ORDER BY doanh_thu DESC, cn.ma_chi_nhanh;
