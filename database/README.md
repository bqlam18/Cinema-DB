# SQL CineL09 Nhóm 8

Bộ SQL đánh số theo mẫu báo cáo BTL2. Phần 1 dùng tên theo `EERD_V8`, ràng buộc của CineL09 và bộ mẫu do Trang cung cấp. Phần 2 tích hợp thủ tục Hậu v2, hai trigger của Kỳ và hai hàm của Trang.

## Phần 1

| Mục | File SQL | Nội dung demo |
|---|---|---|
| 1.1.a | [Tạo bảng](phan-1/1.1.a.Create_table.sql) | Tạo schema `cinema` và 35 bảng cùng khóa chính, khóa ngoại. |
| 1.1.b | [Ràng buộc](phan-1/1.1.b.Rang_buoc.sql) | Thêm CHECK, ràng buộc chống trùng giờ và ghế, cùng hai view hỗ trợ. |
| 1.1.b | [CHECK 08 của Trang](phan-1/1.1.b.08.Check_soat_ve.sql) | Vé đã sử dụng cần thời điểm soát, vé chưa sử dụng để trống. Thời điểm soát phải từ lúc phát hành trở đi. |
| 1.1 | [Dữ liệu mẫu](phan-1/1.1.Du_lieu_mau.sql) | Bộ Trang có 8 phim, 10 suất, 12 đơn và 9 vé. File cài chuẩn hóa cho schema hiện tại các mốc giữ ghế, biểu giá và ca hoàn tiền. [Kiểm tra dữ liệu và CHECK](phan-1/demo/1.1.Demo_Rang_buoc_va_du_lieu.sql) |
| 1.2 | [Năm chỉ mục](phan-1/1.2.Chi_muc.sql) | So sánh kế hoạch thực thi trên cùng dữ liệu. [EXPLAIN](phan-1/demo/1.2.Demo_EXPLAIN.sql) |

### 1.3 Truy vấn theo thành viên

| Thành viên | File SQL | Nội dung |
|---|---|---|
| Trang | [1.3.Truy_van_Trang.sql](phan-1/1.3.Truy_van_Trang.sql) | Hai câu lọc lịch chiếu và đơn đã thanh toán, cùng câu tìm khách có chi tiêu cao hơn bình quân. |
| Hậu | [1.3.Truy_van_Hau.sql](phan-1/1.3.Truy_van_Hau.sql) | Vé và tiền vé theo phim, khoản thu theo chi nhánh tháng 11/2026. Hai câu gom nhóm tách từ `SELECT` của thủ tục v2. |
| Lâm | [1.3.Truy_van.sql](phan-1/1.3.Truy_van.sql) | Câu 5 tìm chi nhánh thu cao hơn bình quân bằng `SUM` và `AVG` lồng. Câu 1–4 là ví dụ tham khảo. |
| Kỳ | [1.3.Truy_van_Ky.sql](phan-1/1.3.Truy_van_Ky.sql) | Lịch sử đơn của `TK001` và khuyến mãi đang hiệu lực. Để demo câu khuyến mãi, dùng mốc 12:00 ngày 16/11/2026 theo chú thích trong file. |

Năm câu đáp ứng các dạng của mẫu báo cáo gồm hai câu đầu của Trang, hai câu gom nhóm từ thủ tục Hậu và câu 5 của Lâm. Câu chi tiêu của Trang và hai câu của Kỳ chạy độc lập cùng bộ dữ liệu.

Để demo 1.2, tạo database riêng tên `cinema_v8_benchmark`. Chạy lần lượt file tạo bảng, ràng buộc và dữ liệu mẫu 1.1, rồi nạp [dữ liệu đo](phan-1/demo/1.2.Du_lieu_do.sql). Lấy kế hoạch lần đầu bằng file EXPLAIN, chạy file chỉ mục 1.2 và lấy kế hoạch lần hai với cùng file EXPLAIN.

## Phần 2

| Mục | File cài | File demo và kết quả |
|---|---|---|
| 2.1 | [Thủ tục thêm, sửa, xóa phim của Hậu v2](phan-2/2.1.Thu_tuc_CRUD_phim.sql) | Đổi thời lượng phim, thử cách ghi `NULL` và kiểm tra từ chối xóa phim còn liên kết. [Demo CRUD](phan-2/demo/2.1.Demo_Thu_tuc_CRUD.sql) |
| 2.2.a | [Trigger kiểm tra suất chiếu của Kỳ](phan-2/2.2.Trigger.sql) | Thử kỳ chiếu, định dạng, bảo vệ lịch sử và khoảng vệ sinh 15 phút. [Demo suất chiếu](phan-2/demo/2.2.a.Demo_Trigger_lich_su.sql) |
| 2.2.b | [Trigger kiểm tra đặt ghế của Kỳ](phan-2/2.2.Trigger.sql) | Trigger kiểm tra giữ và chốt ghế. Khi giải phóng ghế hết hạn của `DH012`, ghế thành `DA_GIAI_PHONG` và đơn thành `HET_HAN`. [Demo đặt ghế](phan-2/demo/2.2.b.Demo_Trigger_dat_ghe.sql) |
| 2.3 | [Thủ tục thống kê của Hậu v2](phan-2/2.3.Thu_tuc_thong_ke.sql) | Tháng 11/2026 có 5 vé, tiền vé trước ưu đãi 440.000 ₫ và thực thu 604.000 ₫ từ 4 giao dịch. [Demo thống kê](phan-2/demo/2.3.Demo_Thu_tuc_thong_ke.sql) |
| 2.4 | [Hàm tính tổng tiền đơn và sơ đồ ghế](phan-2/2.4.Ham.sql) | Tổng của `DH001` là 189.000 ₫. Ghế B1 của `SC008` chuyển từ `DANG_GIU` lúc 18:32 sang `TRONG` lúc 18:35 ngày 05/12/2026. [Demo hàm](phan-2/demo/2.4.Demo_Ham.sql) |

## Cài và demo trong pgAdmin

1. Trên database trắng, mở **Query Tool**. Chạy toàn bộ từng file 1.1 theo thứ tự **tạo bảng → ràng buộc → CHECK 08 → dữ liệu mẫu**.
2. Cài chỉ mục 1.2, [hàm kiểm tra ưu đãi](ho-tro/kiem_tra_khuyen_mai.sql) và chạy [kiểm tra chữ ký routine](ho-tro/kiem_tra_phien_ban.sql) để phát hiện các phiên bản cũ trùng nghiệp vụ.
3. Cài lần lượt **2.1 → 2.2 → 2.3 → 2.4**. Dữ liệu mẫu được nạp trước 2.2 để giữ đúng trạng thái của các suất lịch sử.
4. Trên database dùng cho web, mở trực tiếp file 1.3 hoặc một file demo ở trên. Chọn từng câu `SELECT` rồi nhấn **F5** để xem kết quả trong **Data Output**. Chạy trọn từng file demo Phần 2 để `ROLLBACK` hoàn tác các dòng thử và xem các ca lỗi dự kiến ở **Messages**.

Để demo bộ Trang từ một bản cài cũ, tạo database trống riêng và trỏ `DATABASE_URL` của backend tới database đó trước khi chạy `app.manage install`. Mở đúng database đó trong pgAdmin để đối chiếu Phần 1–2 với Phần 3. Lệnh `install` chỉ nạp bộ mẫu khi các bảng chưa có dữ liệu.

Khi cần nâng cấp tên schema của database cũ, `app.manage install` dùng `ALTER TABLE` và cài lại các routine trong cùng giao dịch. Khởi động lại backend sau khi đổi tên. [SQL đổi tên](phan-1/1.1.a.Nang_cap_ten_EERD.sql)

Với database đã cài Phần 1, chạy riêng file CHECK 08 trong **Query Tool** để áp dụng ràng buộc cho bảng vé hiện có.

`app.manage install` cũng cài các migration và lịch chiếu demo cho web. `app.manage verify` chạy các truy vấn và kịch bản kiểm tra. [Cách chạy web và kết nối pgAdmin](../README.md)

Các tài liệu và script mẫu của bản v8 ban đầu được lưu để đối chiếu chữ ký và quyết định thiết kế. [Tham chiếu v8](tham-chieu-v8/HUONG_DAN_V8.md)

## Tên SQL theo EERD

| Nhãn trên tab `EERD_V8` | Tên SQL |
|---|---|
| Số thứ tự của Đặt ghế | `dat_ghe.so_thu_tu` và cột tham chiếu `ve.so_thu_tu` |
| Định dạng có thể có của Phim | `dinh_dang_co_the_co` |
| Phụ đề của Suất chiếu | `phu_de` |
| Áp dụng phim | `ap_dung_phim` |
| Áp dụng chi nhánh | `ap_dung_chi_nhanh` |

`dat_ghe.ma_suat` hỗ trợ khóa ghép và ràng buộc `EXCLUDE` để chặn giữ trùng ghế trong cùng suất, kể cả khi hai giao dịch đặt cùng lúc.

## Tham số dùng khi nối backend

- `sp_cap_nhat_phim` nhận `p_ghi_day_du` mặc định `false`. Khi đó trường tùy chọn nhận `NULL` giữ giá trị cũ. Với `true`, thủ tục ghi nguyên giá trị của các trường tùy chọn, kể cả `NULL`. API PATCH trộn dữ liệu hiện tại với các trường được gửi, rồi gọi thủ tục ở chế độ `true`.
- `sp_xoa_phim` kiểm tra cả định dạng và phạm vi ưu đãi của phim. Phim còn tham chiếu trả `23503`. Mục 2.1 chỉ ghi vào bảng `phim`.
- `p_nguong_ban_chay` và `p_nguong_doanh_thu_tot` mặc định lần lượt là 2 vé và 100.000 ₫. Hai ngưỡng dùng để xếp loại. `p_so_ve_toi_thieu` và `p_doanh_thu_toi_thieu` dùng để lọc kết quả.
- `sp_thong_ke_doanh_thu_chi_nhanh` lọc theo ngày xác nhận thanh toán tại Việt Nam và trả `OUT ket_qua` dạng JSONB. Web dùng mức lọc `0` và trạng thái `HOAT_DONG`. Mã chi nhánh `NULL` lấy toàn hệ thống.
- Hai hàm của Trang nhận mã đơn hoặc mã suất, mặc định dùng giờ của câu lệnh DB. Tham số thời điểm thứ hai phục vụ kiểm thử dữ liệu lịch sử. Hàm sơ đồ ghế giữ mã `KHONG_KHA_DUNG` của Trang. Adapter HTTP ánh xạ ghế bảo trì thành `BAO_TRI`.

```sql
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh(
    DATE '2026-11-01', DATE '2026-11-30', 0, 'HOAT_DONG',
    NULL, NULL, NULL, NULL
);
```
