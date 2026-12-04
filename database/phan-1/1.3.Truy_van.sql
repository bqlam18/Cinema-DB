-- Năm truy vấn nghiệp vụ theo mẫu P1-2-3. Bôi đen từng câu rồi chạy F5.
-- Câu 5 là mục được tô cam. Câu 1-4 để cả nhóm tham khảo, đối chiếu tránh trùng.

-- Q1: Khách chọn phim/chi nhánh, xem lịch chiếu trong ngày (lọc và sắp xếp).
-- Kỳ vọng: SC008, phim PH002, suất 3D cuối tuần tại CN002.
SELECT s.ma_suat, p.ten_phim, r.ten_phong, s.dinh_dang,
       s.thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh' AS gio_chieu_vn,
       s.long_tieng
FROM cinema.suat_chieu s
JOIN cinema.phim p USING (ma_phim)
JOIN cinema.phong_chieu r USING (ma_phong)
WHERE r.ma_chi_nhanh = 'CN002'
  AND s.ma_phim = 'PH002'
  AND s.thoi_diem_bat_dau >= TIMESTAMPTZ '2026-12-05 00:00+07'
  AND s.thoi_diem_bat_dau <  TIMESTAMPTZ '2026-12-06 00:00+07'
  AND s.trang_thai <> 'DA_HUY'
ORDER BY s.thoi_diem_bat_dau, s.ma_suat;

-- Q2: Nhân viên xem sản phẩm còn hàng ở quầy CN002 (lọc và sắp xếp).
-- Kỳ vọng: SP002, SP001, SP003 theo giá tăng.
SELECT p.ma_san_pham, p.ten_san_pham, p.loai_san_pham, b.gia_ban, b.so_luong_ton
FROM cinema.chi_nhanh_ban_san_pham b
JOIN cinema.san_pham p USING (ma_san_pham)
WHERE b.ma_chi_nhanh = 'CN002' AND b.trang_thai_ban = 'DANG_BAN'
  AND p.trang_thai = 'DANG_BAN' AND b.so_luong_ton > 0
ORDER BY b.gia_ban, p.ma_san_pham;

-- Q3: Tra cứu điểm và số lần biến động điểm của các thẻ hoạt động.
-- Kỳ vọng: THE001 = 18 (1 lượt), THE002 = 5 (3 lượt: +5, +5, -5).
SELECT t.ma_the, count(h.ma_giao_dich_diem) AS so_giao_dich,
       coalesce(sum(h.so_diem_thay_doi),0) AS diem_tich_luy
FROM cinema.the_thanh_vien t
LEFT JOIN cinema.lich_su_diem h USING (ma_the)
WHERE t.trang_thai = 'HOAT_DONG'
GROUP BY t.ma_the
ORDER BY diem_tich_luy DESC, t.ma_the;

-- Q4: Quản lý xem số vé phát hành và đã soát theo suất của chi nhánh.
-- Kỳ vọng: SC001 = 2 phát hành, 1 đã soát; SC002 = 0 và 0.
SELECT s.ma_suat, p.ten_phim, count(v.ma_ve) AS so_ve_phat_hanh,
       count(v.ma_ve) FILTER (WHERE v.trang_thai = 'DA_SU_DUNG') AS so_ve_da_soat
FROM cinema.suat_chieu s
JOIN cinema.phong_chieu r USING (ma_phong)
JOIN cinema.phim p USING (ma_phim)
LEFT JOIN cinema.don_hang d ON d.ma_suat = s.ma_suat AND d.trang_thai = 'DA_XAC_NHAN'
LEFT JOIN cinema.ve v ON v.ma_don = d.ma_don AND v.trang_thai IS DISTINCT FROM 'DA_HUY'
WHERE r.ma_chi_nhanh = 'CN001' AND s.trang_thai = 'DA_KET_THUC'
GROUP BY s.ma_suat, p.ten_phim
ORDER BY so_ve_phat_hanh DESC, s.ma_suat;

-- Q5: Chi nhánh nào có tổng tiền thu thành công chưa hoàn trong tháng 11
-- cao hơn mức trung bình các chi nhánh hoạt động (tính cả chi nhánh chưa có thu)?
-- Truy vấn lồng trong cùng: SUM tại từng chi nhánh; lớp ngoài của nó: AVG.
-- Thời điểm tính kỳ báo cáo là lúc xác nhận thanh toán; bỏ giao dịch thất bại/đã hoàn.
-- Kỳ vọng: CN001 = 189000; trung bình (189000 + 50000 + 0)/3.
WITH tham_so AS (
    SELECT TIMESTAMPTZ '2026-11-01 00:00+07' AS tu_luc,
           TIMESTAMPTZ '2026-12-01 00:00+07' AS den_luc
), giao_dich AS (
    SELECT d.ma_chi_nhanh, t.so_tien
    FROM cinema.thanh_toan t
    JOIN cinema.don_hang d USING (ma_don)
    CROSS JOIN tham_so a
    WHERE d.trang_thai = 'DA_XAC_NHAN'
      AND t.trang_thai = 'THANH_CONG' AND t.thoi_diem_hoan IS NULL
      AND coalesce(t.so_tien_hoan,0) = 0
      AND t.thoi_diem_xac_nhan >= a.tu_luc AND t.thoi_diem_xac_nhan < a.den_luc
)
SELECT c.ma_chi_nhanh, c.ten_chi_nhanh, coalesce(sum(g.so_tien),0) AS tong_thu
FROM cinema.chi_nhanh c
LEFT JOIN giao_dich g USING (ma_chi_nhanh)
WHERE c.trang_thai = 'HOAT_DONG'
GROUP BY c.ma_chi_nhanh, c.ten_chi_nhanh
HAVING coalesce(sum(g.so_tien),0) > (
    SELECT avg(tong_theo_rap)
    FROM (
        SELECT coalesce(sum(g2.so_tien),0) AS tong_theo_rap
        FROM cinema.chi_nhanh c2
        LEFT JOIN giao_dich g2 USING (ma_chi_nhanh)
        WHERE c2.trang_thai = 'HOAT_DONG'
        GROUP BY c2.ma_chi_nhanh
    ) AS tong_tung_rap
)
ORDER BY tong_thu DESC, c.ma_chi_nhanh;
