# SQL CineL09 Nhóm 8

Bộ SQL đánh số theo các đề mục chính của mẫu báo cáo BTL2. Phần 1 dùng schema, ràng buộc và dữ liệu mẫu v8. Phần 2 dùng ba thủ tục phim và hai thủ tục thống kê của Hậu, hai hàm của Trang và hai trigger v8.

## Phần 1

| Mục | File SQL | Nội dung demo |
|---|---|---|
| 1.1.a | [Tạo bảng](phan-1/1.1.a.Create_table.sql) | Tạo schema `cinema` và 35 bảng cùng khóa chính, khóa ngoại. |
| 1.1.b | [Ràng buộc](phan-1/1.1.b.Rang_buoc.sql) | Thêm CHECK, ràng buộc chống trùng giờ và ghế, cùng hai view hỗ trợ. |
| 1.1 | [Dữ liệu mẫu](phan-1/1.1.Du_lieu_mau.sql) | Nạp phim, chi nhánh, suất chiếu, đơn hàng và giao dịch mẫu. [Kiểm tra dữ liệu và CHECK](phan-1/demo/1.1.Demo_Rang_buoc_va_du_lieu.sql) |
| 1.2 | [Năm chỉ mục](phan-1/1.2.Chi_muc.sql) | So sánh kế hoạch thực thi trên cùng dữ liệu. [EXPLAIN](phan-1/demo/1.2.Demo_EXPLAIN.sql) |
| 1.3 | [Năm câu truy vấn](phan-1/1.3.Truy_van.sql) | Hai câu lọc và sắp xếp, hai câu gom nhóm và một câu truy vấn lồng. [Hai truy vấn của Trang](phan-1/1.3.Truy_van_Trang.sql) |

Để demo 1.2, tạo database riêng tên `cinema_v8_benchmark`. Chạy lần lượt file tạo bảng, ràng buộc và dữ liệu mẫu 1.1, rồi nạp [dữ liệu đo](phan-1/demo/1.2.Du_lieu_do.sql). Lấy kế hoạch lần đầu bằng file EXPLAIN, chạy file chỉ mục 1.2 và lấy kế hoạch lần hai với cùng file EXPLAIN.

## Phần 2

| Mục | File cài | File demo và kết quả |
|---|---|---|
| 2.1 | [Thủ tục thêm, sửa, xóa phim](phan-2/2.1.Thu_tuc_CRUD_phim.sql) | Đổi `PHDEMO01` từ 100 thành 105 phút, xóa phim và thử các ca lỗi. [Demo CRUD](phan-2/demo/2.1.Demo_Thu_tuc_CRUD.sql) |
| 2.2.a | [Trigger bảo vệ lịch sử suất chiếu](phan-2/2.2.Trigger.sql) | Thử thao tác hợp lệ và thử sửa `SC001` để thấy SQLSTATE `P2001`. [Demo trigger lịch sử](phan-2/demo/2.2.a.Demo_Trigger_lich_su.sql) |
| 2.2.b | [Trigger ghi và thu hồi điểm](phan-2/2.2.Trigger.sql) | Xác nhận khoản thu 50.000 ₫ ghi 5 điểm, hoàn tiền và hủy đơn thu hồi 5 điểm. [Demo trigger điểm](phan-2/demo/2.2.b.Demo_Trigger_diem.sql) |
| 2.3 | [Thủ tục thống kê theo phim và chi nhánh](phan-2/2.3.Thu_tuc_thong_ke.sql) | Tháng 11/2026 có 2 vé, tiền vé trước ưu đãi 180.000 ₫ và khoản thu 239.000 ₫ từ 2 giao dịch. [Demo thống kê](phan-2/demo/2.3.Demo_Thu_tuc_thong_ke.sql) |
| 2.4 | [Hàm tính tổng tiền đơn và sơ đồ ghế](phan-2/2.4.Ham.sql) | Tổng của `DH001` còn 189.000 ₫. Ghế A1 của `SC004` chuyển từ `DANG_GIU` lúc 16:02 sang `TRONG` lúc 16:05 ngày 09/11/2026. [Demo hàm](phan-2/demo/2.4.Demo_Ham.sql) |

## Cài và demo trong pgAdmin

1. Trên database trắng, mở **Query Tool**. Chạy toàn bộ từng file 1.1 theo thứ tự **tạo bảng → ràng buộc → dữ liệu mẫu**.
2. Cài chỉ mục 1.2, [hàm kiểm tra ưu đãi](ho-tro/kiem_tra_khuyen_mai.sql) và chạy [kiểm tra chữ ký routine](ho-tro/kiem_tra_phien_ban.sql) để phát hiện các phiên bản cũ trùng nghiệp vụ.
3. Cài lần lượt **2.1 → 2.2 → 2.3 → 2.4**. Dữ liệu mẫu được nạp trước 2.2 để giữ đúng trạng thái của các suất lịch sử.
4. Trên `cinel09_demo` đã cài sẵn, mở trực tiếp file 1.3 hoặc một file demo ở hai bảng trên. Xem **Data Output** cho kết quả truy vấn và **Messages** cho các ca lỗi dự kiến. Chạy trọn từng file demo Phần 2 để `ROLLBACK` hoàn tác các dòng thử.

`app.manage install` chạy thứ tự trên và cài thêm các migration, lịch chiếu demo cho web. `app.manage verify` chạy các truy vấn và kịch bản kiểm tra. [Cách chạy web và kết nối pgAdmin](../README.md)

Các tài liệu và script mẫu của bản v8 ban đầu được lưu để đối chiếu chữ ký và quyết định thiết kế. [Tham chiếu v8](tham-chieu-v8/HUONG_DAN_V8.md)

## Tham số dùng khi nối backend

- `sp_cap_nhat_phim` giữ cách cập nhật từng trường của Hậu. Với PATCH từ web, đọc và trộn các giá trị hiện tại trong cùng giao dịch, rồi gửi toàn bộ giá trị với `p_ghi_day_du => true`. Chế độ này ghi `NULL` vào các trường tùy chọn đã được xóa trên form.
- `sp_thong_ke_doanh_thu_chi_nhanh` có thêm mã chi nhánh tùy chọn và cột `OUT ket_qua` JSONB. Báo cáo lọc theo ngày xác nhận thanh toán tại Việt Nam. Đặt ngưỡng `0` và trạng thái `HOAT_DONG` cho màn hình web. Mã chi nhánh `NULL` lấy toàn hệ thống.
- Hai hàm của Trang nhận mã đơn hoặc mã suất, mặc định dùng giờ của câu lệnh DB. Tham số thời điểm thứ hai phục vụ kiểm thử dữ liệu lịch sử. Hàm sơ đồ ghế giữ mã `KHONG_KHA_DUNG` của Trang. Adapter HTTP ánh xạ ghế bảo trì thành `BAO_TRI`.

```sql
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh(
    DATE '2026-11-01', DATE '2026-11-30', 0, 'HOAT_DONG',
    NULL, NULL, NULL, NULL
);
```
