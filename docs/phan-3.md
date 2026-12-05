# Phần 3 · Hiện thực ứng dụng CineL09

## 3.1 Công nghệ, mã nguồn và kiến trúc

CineL09 phục vụ khách mua vé và nhân viên quản trị rạp. Frontend viết bằng React, TypeScript, React Router và CSS. FastAPI phục vụ bản build React và API cùng miền. Psycopg dùng pool kết nối đến PostgreSQL. Hai lớp dữ liệu phía trình duyệt dùng chung `CinemaClient` và các DTO camelCase. Số tiền đi qua hợp đồng dưới dạng chuỗi thập phân. Thời điểm truyền ISO 8601 có múi giờ và được hiển thị theo `Asia/Ho_Chi_Minh`.

```text
cinema-web/
  frontend/
    src/app/             route, layout, cấu hình và hook truy vấn
    src/components/      trường nhập, hộp thoại, trạng thái tải và lỗi
    src/data/            hợp đồng TypeScript, mock, HTTP và fixtures
    src/features/        phim, đặt vé, đơn hàng, quản trị và thống kê
    src/styles/          màu sắc, bố cục và giao diện thích ứng
    public/             ảnh cục bộ
    tests/              kiểm thử logic, hợp đồng HTTP và Playwright
  backend/
    app/admin.py        API phim, suất chiếu, khoản thu và khuyến mãi
    app/catalog.py      API danh mục và sơ đồ ghế
    app/orders.py       giao dịch giữ ghế, ưu đãi và xác nhận đơn
    app/auth.py         phiên quản trị và quyền truy cập đơn
    app/setup_db.py     thứ tự cài và kiểm tra bộ SQL
    tests/             kiểm thử API trên database PostgreSQL riêng
  database/phan-1/      SQL schema, dữ liệu mẫu, truy vấn và chỉ mục
  database/phan-2/      thủ tục Hậu, hàm Trang, trigger và các file demo
  database/migrations/  phiên, thông tin xác nhận và hàm tra giá phục vụ web
  database/demo/        lịch, ghế, giá và mã ưu đãi demo theo giờ DB
  docs/                 hướng dẫn và ảnh minh chứng
```

```mermaid
flowchart LR
    UI[Route React] --> C[CinemaClient]
    C --> M[MockCinemaClient]
    M --> S[(localStorage)]
    C --> H[HttpCinemaClient]
    H --> A[FastAPI]
    A --> D[(PostgreSQL)]
```

Bản tích hợp dùng PostgreSQL 18.6 trong Docker, tại `127.0.0.1:55432`. Schema `cinema` chứa dữ liệu nghiệp vụ. Schema `cinema_web` lưu phiên phía server và khóa chống xác nhận lặp. Web ở cổng 8000, API có tiền tố `/api/v1` và Swagger ở `/api/docs`. [Cách cài, chạy và kết nối pgAdmin](../README.md)

## 3.2 Ba màn hình chấm điểm

| Màn hình | Thao tác và đầu vào | API | Đối tượng SQL bản nhóm |
|---|---|---|---|
| `/quan-tri/phim` | Nhân viên tìm theo tên/mã, nhập tên, thời lượng, kỳ chiếu và trạng thái. Bảng hiển thị phim đã lưu. | `GET /admin/movies`, `POST /admin/movies`, `PATCH/DELETE /admin/movies/{maPhim}` | `SELECT` trên `cinema.phim`. Thay đổi gọi `CALL cinema.sp_them_phim`, `CALL cinema.sp_cap_nhat_phim`, `CALL cinema.sp_xoa_phim`. |
| `/quan-tri/suat-chieu` | Nhân viên lọc rạp, phòng và ngày. Form chọn phim, phòng, giờ, thời lượng, định dạng, lồng tiếng, phụ đề và trạng thái. | `GET/POST /admin/showtimes`, `PATCH/DELETE /admin/showtimes/{maSuat}` | DML trên `cinema.suat_chieu` và bảng phụ đề trong cùng giao dịch. `trg_kiem_tra_suat_chieu` kiểm tra kỳ chiếu, định dạng và từ chối sửa/xóa lịch sử với `P2001`. `ex_suat_chieu_phong_khoang` loại trừ lịch trùng với `23P01`. |
| `/quan-tri/thong-ke` | Nhân viên nhập từ ngày, đến hết ngày và chi nhánh tùy chọn. Bảng hiển thị khoản thu thành công chưa hoàn, số giao dịch và mức bình quân khi xem toàn hệ thống. | `GET /admin/reports/revenue?tuNgay=...&denNgay=...&maChiNhanh=...` | `CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh(tu_ngay, den_ngay, 0, 'HOAT_DONG', ma_chi_nhanh_hoac_null, NULL, NULL, NULL)`. Đọc cột OUT `ket_qua` kiểu JSONB. |

Các đường API có tiền tố `/api/v1`.

### Quản lý phim

```mermaid
sequenceDiagram
  actor NV as Nhân viên
  participant FE as Quản lý phim
  participant BE as API phim
  participant DB as PostgreSQL
  NV->>FE: Gửi form hoặc xác nhận xóa
  FE->>BE: POST, PATCH hoặc DELETE phim
  BE->>DB: CALL thủ tục Phần 2.1 trong giao dịch
  alt Thao tác hợp lệ
    DB-->>BE: Thành công
    BE-->>FE: Trả kết quả sau commit
    FE-->>NV: Cập nhật danh sách
  else Mã trùng hoặc phim còn tham chiếu
    DB-->>BE: 23505 hoặc 23503
    BE-->>FE: Trả lỗi nghiệp vụ
    FE-->>NV: Giữ form hoặc hộp xác nhận
  end
```

Thử thêm `PHDEMO01`, đổi thời lượng từ 100 sang 105 phút, tải lại và xóa. Hộp xóa hiển thị tên phim. Ca xóa `PH001` hiển thị thông báo còn tham chiếu và giữ phim trong bảng. Form ghi bảng `phim` theo ba thủ tục của Hậu. Ảnh tích hợp dùng mã phim `PHLIVE…` do bài kiểm thử tạo. [Quản lý phim qua API](anh/p3_live_phim.png)

Form áp giới hạn 45–300 phút và các mức tuổi 0, 13, 16, 18 theo thủ tục của Hậu. Với PATCH, backend đọc và trộn giá trị hiện tại trong giao dịch rồi gửi `p_ghi_day_du => true` để xóa được các trường tùy chọn. Có thể đối chiếu từng lần bấm lưu trong Query Tool bằng câu SQL sau. Sau khi xóa, truy vấn trả 0 dòng. [Chữ ký thủ tục bản nhóm](../database/phan-2/2.1.Thu_tuc_CRUD_phim.sql)

```sql
SELECT ma_phim, ten_phim, thoi_luong_phut
FROM cinema.phim
WHERE ma_phim = 'PHDEMO01';
```

### Quản lý suất chiếu

```mermaid
sequenceDiagram
  actor NV as Nhân viên
  participant FE as Quản lý suất chiếu
  participant BE as API suất chiếu
  participant DB as PostgreSQL
  NV->>FE: Lưu thông tin suất
  FE->>BE: Gửi phim, phòng, giờ và cấu hình
  BE->>DB: Ghi suất và phụ đề trong giao dịch
  alt Suất hợp lệ
    DB-->>BE: Ghi thành công
    BE-->>FE: Trả suất đã lưu sau commit
  else Trigger bảo vệ lịch sử
    DB-->>BE: P2001
    BE-->>FE: Giữ form và hiện lỗi lịch sử
  else EXCLUDE phát hiện trùng phòng
    DB-->>BE: 23P01
    BE-->>FE: Báo trùng lịch ở giờ bắt đầu
  end
```

- Sửa giờ `SC001` từ 18:00 thành 18:05 ngày 02/11/2026. API hiển thị `P2001` từ trigger PostgreSQL. Giờ vẫn là 18:00. [Lỗi trigger trên web](anh/p3_live_trigger.png)
- Thêm suất 2D của `PH001`, tại `CN001` phòng `PC001`, bắt đầu 22:14 ngày 09/11/2026. PostgreSQL trả `23P01` từ ràng buộc loại trừ. Suất trước kết thúc lúc 22:00 và phòng cần 15 phút vệ sinh. Bài kiểm thử API đã xác nhận cận 22:15 được lưu.

```sql
SELECT ma_suat, thoi_diem_bat_dau AT TIME ZONE 'Asia/Ho_Chi_Minh' AS gio_viet_nam
FROM cinema.suat_chieu
WHERE ma_suat = 'SC001';
```

### Thống kê khoản thu

```mermaid
sequenceDiagram
  actor NV as Nhân viên
  participant FE as Thống kê khoản thu
  participant BE as API báo cáo
  participant DB as PostgreSQL
  NV->>FE: Chọn khoảng ngày và chi nhánh
  FE->>BE: GET báo cáo
  BE->>DB: CALL sp_thong_ke_doanh_thu_chi_nhanh
  DB-->>BE: Hàng có OUT ket_qua JSONB
  BE-->>FE: Tổng, số giao dịch, bình quân và chi tiết
  FE-->>NV: Hiển thị kết quả theo chi nhánh
```

Chọn 01–30/11/2026, tất cả rạp. Tổng 239.000 ₫ từ 2 giao dịch, CN001 thu 189.000 ₫, CN002 thu 50.000 ₫, CN003 thu 0 ₫. Bình quân 79.666,67 ₫. CN001 là rạp duy nhất vượt bình quân. Chọn CN003 để xem trạng thái không có thu. Đổi từ ngày thành 01/12/2026 và giữ ngày cuối 30/11/2026 để xem lỗi khoảng ngày. [Thống kê qua API](anh/p3_live_thong_ke.png)

Lệnh đối chiếu dùng cùng tham số với màn hình web. Khoản thu gồm các giao dịch thành công chưa hoàn.

```sql
CALL cinema.sp_thong_ke_doanh_thu_chi_nhanh(
    DATE '2026-11-01', DATE '2026-11-30', 0, 'HOAT_DONG',
    NULL, NULL, NULL, NULL
);
```

## Hợp đồng HTTP cho luồng khách

| Đường API | DTO và dữ liệu chính |
|---|---|
| `GET /movies`, `GET /movies/{maPhim}` | Danh sách `{items,total}` theo `search`, `genre`, `status`, `branch`, `date`, `page`, `size`. Chi tiết trả `Movie`. |
| `GET /branches`, `GET /branches/{maChiNhanh}/rooms` | Danh sách rạp và phòng `{items,total}`. Phòng trả định dạng hỗ trợ. |
| `GET /showtimes` | `{items,total}` lọc bởi `maPhim`, `maChiNhanh`, `maPhong`, `date`. Trang đặt vé truyền thêm `maSuat` để lấy đúng suất, gồm `dangBan`. |
| `GET /showtimes/{maSuat}/seats` | `SeatMap` gồm `maPhong`, `serverNow`, `seats`. API gọi `fn_so_do_ghe_suat_chieu` của Trang và tra giá v8. |
| `GET /branches/{maChiNhanh}/products` | `{items,total}` gồm mã, giá và tồn của sản phẩm tại rạp. |
| `POST /orders`, `GET /orders/{maDon}` | Tạo từ mã suất, mã ghế, số lượng sản phẩm và một kênh liên hệ. Đơn sản phẩm truyền `maSuat=null` và `maChiNhanh`. Phản hồi `Order` gồm trạng thái, hạn giữ, dòng giá đã chốt, tổng và vé. |
| `POST /orders/{maDon}/promotion/check` | Nhận `{maNhap}`. Trả `hopLe`, `maLyDo`, `thongBao`, `tienGiamDeXuat`, `maQuaTang`, `soLuongQuaTang` và tên quà nếu có. |
| `POST /orders/{maDon}/confirm` | Nhận `phuongThuc=DEMO`, `idempotencyKey` và `maNhap` tùy chọn. API lấy tổng qua `fn_tinh_tong_tien_don` của Trang và trả `Order` sau xác nhận. |
| `GET /admin/promotions` | Liệt kê mã, loại, thời gian và phạm vi, dùng `{items,total}`. |

Trong chế độ API, lỗi có dạng `{error:{code,message,fields?}}`. `fields` dùng tên DTO. Xóa thành công trả HTTP 204. Kiểm tra ưu đãi ngoài phạm vi trả `hopLe=false` để hiện cạnh ô nhập. Backend đọc cookie phiên để xác thực quyền quản trị và chủ đơn. Khi thanh toán, backend khóa đơn, kiểm tra lại ghế, ưu đãi và tồn kho, rồi ghi thanh toán và xác nhận đơn trước khi chốt ghế. Trigger `trg_kiem_tra_dat_ghe` kiểm tra đơn và thanh toán trong hạn giữ ghế. Tích điểm cho thẻ hợp lệ, trừ tồn và phát vé diễn ra trong cùng giao dịch. Thao tác hoàn tiền bằng SQL cần xử lý thu hồi điểm cùng giao dịch.

### Đối chiếu vé phát hành

Ca Chrome chọn suất `SW2612040011` lúc 20:15 ngày 04/12/2026 của `PH001` tại `CN001`, mua ghế A1 và một bắp rang nhỏ. Mã `WEBGIAM10` giảm 12.000 ₫ trên tạm tính 120.000 ₫. PostgreSQL ghi khoản thu demo 108.000 ₫ cho đơn `DH713D8D5170BF274D`. Tải lại trang kết quả vẫn thấy vé QR. Dùng mã đơn hiển thị trên màn hình để lọc các bảng nghiệp vụ trong pgAdmin. [Vé QR từ PostgreSQL](anh/p3_live_ve.png)

```sql
SELECT d.ma_don, d.trang_thai AS trang_thai_don, tt.so_tien,
       tt.trang_thai AS trang_thai_thanh_toan, g.so_ghe,
       g.trang_thai AS trang_thai_ghe, v.ma_ve
FROM cinema.don_hang d
JOIN cinema.thanh_toan tt USING (ma_don)
LEFT JOIN cinema.dat_ghe g USING (ma_don)
LEFT JOIN cinema.ve v USING (ma_don, so_thu_tu)
WHERE d.ma_don = '<mã đơn trên màn hình>';
```

Kết quả gồm đơn `DA_XAC_NHAN`, thanh toán `THANH_CONG`, ghế `DA_CHOT` và mã vé.

## Kết quả chạy SQL và kiểm thử

Trên PostgreSQL 18.6, demo 1.1 xác nhận 35 bảng nghiệp vụ và các ca khuyến mãi. Các file demo 2.1–2.4 chạy thủ tục, hàm và trigger, sau đó rollback dữ liệu thử. Bộ truy vấn 1.3 chạy được cho cả bốn thành viên. Tại mốc 12:00 ngày 16/11/2026, truy vấn của Kỳ trả 6 khuyến mãi có hiệu lực theo thời gian và trạng thái. Với bộ mẫu mở rộng, hai truy vấn gom nhóm của Hậu cho 7 vé trong tháng 12/2026 với tiền vé 730.000 ₫ và thực thu theo chi nhánh cộng lại là 885.000 ₫. [Danh mục truy vấn và demo](../database/README.md)

Phép đo chỉ mục thực hiện trong database `cinema_v8_benchmark`. Sau khi cài bảng và dữ liệu mẫu 1.1, nạp dữ liệu đo 1.2, chạy EXPLAIN, cài chỉ mục rồi chạy lại EXPLAIN trên cùng dữ liệu. Các giá trị dưới đây là số block dùng chung ghi trong `EXPLAIN (ANALYZE, BUFFERS)` ở một lượt đo. [Thứ tự chạy các file đo](../database/README.md#phần-1)

| Truy vấn | Trước khi cài chỉ mục | Sau khi cài chỉ mục |
|---|---|---|
| I1 · Lịch theo phim và ngày | Seq Scan · 114 block | Index Scan · 3 block |
| I2 · Đơn gần nhất của khách | Seq Scan · 286 block | Index Scan · 3 block |
| I3 · Khoản thu theo kỳ hẹp | Seq Scan · 285 block | Index Scan · 3 block |
| I4 · Mã ưu đãi theo chi nhánh | Seq Scan · 63 block | Index Only Scan · 3 block |
| I5 · Lượt dùng mã ưu đãi | Seq Scan · 286 block | Index Only Scan · 3 block |

Backend đạt 8 ca pytest trên PostgreSQL, gồm phiên đăng nhập, CRUD, lỗi lịch sử và lịch trùng, báo cáo, giữ ghế đồng thời, hết hạn, thanh toán lặp và rollback tồn kho. Frontend đạt 18 ca Vitest, 9 ca Playwright dùng dữ liệu giả lập và 3 ca Playwright kết nối API.

## Các ca ưu đãi giả lập

Khôi phục dữ liệu và mở các đơn khi mốc demo còn trước 16:05. Có thể thử một mã, xóa mã rồi nhập mã khác trên cùng đơn chờ.

| Đơn | Mã | Kết quả |
|---|---|---|
| `/don-hang/DHV801` | `GIAM10` | `OK`, giảm 12.000 ₫ trên tạm tính 120.000 ₫ |
| `/don-hang/DHV802` | `GIAM10` | `SAI_PHIM` |
| `/don-hang/DHV803` | `GIAM10` | `SAI_CHI_NHANH` |
| `/don-hang/DHV804` | `TANGNUOC` | Coupon tặng 1 nước uống nhỏ `SP002` |
| `/don-hang/DHV805` | `GIAM10` | `CAN_VE_PHIM` |

Ảnh được chụp từ ứng dụng chạy với mock. [Trang chủ](anh/p3_01_trang_chu.png) · [Voucher hợp lệ](anh/p3_05_ma_hop_le.png) · [Mã sai chi nhánh](anh/p3_06_ma_sai_chi_nhanh.png)

Schema dùng tên theo tab `EERD_V8` trong tệp Draw.io Hậu gửi và nạp dữ liệu mẫu mở rộng của Trang. [Các script Phần 2](../database/README.md#phần-2) tích hợp thủ tục Hậu v2, trigger của Kỳ và hàm của Trang. Cách trình bày phần 3 dựa trên mẫu báo cáo BTL2 cập nhật 10/11/2026.
