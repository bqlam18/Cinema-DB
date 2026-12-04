# Kết quả kiểm thử v8 đã đồng bộ

Bản chạy trên PostgreSQL **18.7**, các DB và hai kết nối thử đều tách riêng khỏi máy của nhóm.

| Kiểm tra | Kết quả |
|---|---|
| Cài mới và cấu trúc | 35 bảng, 35 PK, 52 FK, 12 UNIQUE, 37 CHECK, 2 EXCLUDE. Thêm 1 unique index riêng cho khoản thu thành công. |
| Nâng cấp dữ liệu | Hai đường cũ 30/v8 35 bảng giữ nguyên lần lượt 4/9 đơn mẫu, có 3 giá trị ngôn ngữ gốc trong schema lưu cũ. SC003 tách đúng phụ đề; dòng đặt ghế có mã suất cùng đơn. |
| Mục 1.1 và thanh toán | Thử 18 ca lỗi về CHECK, FK và NOT NULL. Khoản thu 0đ được chấp nhận; khoản thu trùng bị chặn; hoàn một phần bị từ chối. |
| Mục 1.3, 2.3 và ưu đãi | 5 câu truy vấn lần lượt trả 1, 3, 2, 2, 1 dòng. 11/11 ca ưu đãi trả đúng mã. Thủ tục thống kê tháng 11 ra 239.000đ, với 2 giao dịch và 3 chi nhánh gồm CN003 = 0đ. Kỳ chỉ có đơn hoàn tiền trả 0đ. |
| Kiểm thử hai phiên | Tranh cùng ghế/cùng khoảng tại một suất; tranh phòng chiếu với khoảng còn thiếu 1 phút vệ sinh. Phiên thứ hai đợi phiên thứ nhất chốt rồi bị trả `23P01`. Đặt ngay ở cận kế tiếp hợp lệ. Có thể giữ lại cùng ghế cùng đơn sau khi nhả. |
| Mục 2.1–2.4 | Chạy trọn `11_demo_phan_2.sql` gồm thao tác đúng và 14 lỗi dự kiến. Điểm THẺ: 5 → 10 → 5; gọi lại hủy không ghi thêm. Tạm tính DH001 210.000đ; giá VIP/đôi 3D 120.000đ/170.000đ. Hàm báo rõ khi thiếu giá hoặc có hai giá cùng áp dụng. |

## Thực nghiệm chỉ mục

Nạp các dòng sinh bởi `08` vào DB riêng. Đo cùng truy vấn trong `07` trước và sau khi chạy `06`. Cột block là tổng **shared hit + read blocks** của nút gốc, không phải số lần đọc đĩa. Giữ nguyên số hàng trả về.

| Nhu cầu | Kế hoạch trước | Index dùng sau | Dòng trả về | Block trước → sau |
|---|---|---|---:|---:|
| Lịch chiếu phim theo ngày | Sort, Seq Scan | ix_cinema_suat_phim_gio | 1 | 114 → 3 |
| Đơn mới của một khách | Limit, Sort, Seq Scan | ix_cinema_don_khach_gio | 5 | 286 → 3 |
| Khoản thu trong kỳ hẹp | Seq Scan | ix_cinema_tt_thu_gio | 2 | 285 → 3 |
| Ưu đãi theo rạp | Sort, Seq Scan | ix_cinema_km_cn_nguoc | 3 | 63 → 3 |
| Lượt đã dùng của mã | Aggregate, Seq Scan | ix_cinema_don_km_xac_nhan | 1 | 286 → 3 |

Đây là kết quả trên một bộ dữ liệu đo, chưa đo tốc độ bán vé đồng thời hay độ trễ end-to-end của web. Kế hoạch trên máy của nhóm có thể khác; khi chụp báo cáo hãy trình bày bộ dữ liệu, điều kiện lọc và chỉ số đo của lần chạy thật.
