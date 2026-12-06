# CineL09

Ứng dụng đặt vé phim và quản trị rạp của L09 Nhóm 8, BTL2 môn Hệ cơ sở dữ liệu. React gọi FastAPI để đọc và ghi PostgreSQL. Bản tích hợp chạy cùng địa chỉ web và API, dùng dữ liệu mẫu của nhóm và thêm các suất còn bán theo giờ Việt Nam.

## Chạy web cùng PostgreSQL trên Windows

Môi trường kiểm tra dùng PostgreSQL **18.6**, Python **3.12.10**, FastAPI **0.136.1**, Node.js **24.18.0** và npm **11.16.0**. Khởi động Docker Desktop và mở PowerShell tại thư mục gốc có `compose.yaml`.

```powershell
Set-Location -LiteralPath '.\backend'
python -m venv .venv
& '.\.venv\Scripts\python.exe' -m pip install -r requirements.txt
& '.\.venv\Scripts\python.exe' -m app.manage env
Set-Location -LiteralPath '..'
docker compose --env-file backend/.env up -d --wait postgres
```

`app.manage env` tạo mật khẩu cục bộ trong `backend/.env` khi cài lần đầu. Docker lưu dữ liệu trong volume `cinel09_postgres_data`.

```powershell
Set-Location -LiteralPath '.\backend'
& '.\.venv\Scripts\python.exe' -m app.manage install
& '.\.venv\Scripts\python.exe' -m app.manage verify
Set-Location -LiteralPath '..\frontend'
npm.cmd ci
npm.cmd run build:api
Set-Location -LiteralPath '..\backend'
& '.\.venv\Scripts\python.exe' -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Mở [CineL09](http://127.0.0.1:8000/) và xem nhãn **Chế độ API**. FastAPI phục vụ bản tích hợp từ `frontend/dist-api`. [Swagger](http://127.0.0.1:8000/api/docs) liệt kê các API. [Health check](http://127.0.0.1:8000/api/v1/health) kiểm tra kết nối và schema.

### Database và pgAdmin

Các script trong `database/phan-1` và `database/phan-2` đánh số theo mẫu báo cáo BTL2. Lệnh `install` nạp bảng theo tên EERD, ràng buộc, bộ mẫu Trang, chỉ mục, thủ tục Hậu v2, trigger của Kỳ và hàm Trang. Lệnh `verify` chạy truy vấn của bốn thành viên và các ca demo. Báo cáo mẫu tháng 11/2026 là **604.000 ₫ từ 4 giao dịch**. [Danh mục SQL và thứ tự chạy trong pgAdmin](database/README.md)

Trong pgAdmin, chọn **Servers → Register → Server**. Đặt tên hiển thị **CineL09 Demo** ở tab **General**. Điền các giá trị sau ở tab **Connection**, lưu và mở **Query Tool** trên database trong `DATABASE_URL`.

Nếu đã cài bộ dữ liệu trước đó, tạo database trống riêng như `cinel09_trang_demo`, đổi tên database trong `DATABASE_URL` tại `backend/.env`, rồi chạy `install` và khởi động lại backend. Dùng database mới ở cả pgAdmin và web.

| Trường | Giá trị |
|---|---|
| Host name/address | `127.0.0.1` |
| Port | `55432` |
| Maintenance database | `cinel09_demo` |
| Username | `cinel09` |
| Password | Giá trị `CINEMA_DB_PASSWORD` trong `backend/.env` |

### Demo qua API

1. Mở [quản trị phim](http://127.0.0.1:8000/quan-tri/phim) và đăng nhập bằng `CINEMA_ADMIN_PASSWORD` trong `backend/.env`. Thêm phim `PHDEMO01` thời lượng 100 phút, sửa thành 105 phút, tải lại để kiểm tra rồi xóa.
2. Mở [quản lý suất chiếu](http://127.0.0.1:8000/quan-tri/suat-chieu) và thử đổi giờ suất `SC001` từ 18:00 thành 18:05. Trigger trả `P2001` và giờ vẫn là 18:00. [Ca kiểm tra lịch chồng nhau và SQL đối chiếu](docs/phan-3.md#quản-lý-suất-chiếu)
3. Mở trang thống kê và chọn **01–30/11/2026**. Tổng là 604.000 ₫, gồm CN001 thu 364.000 ₫ và CN002 thu 240.000 ₫. [Thống kê khoản thu tháng 11](http://127.0.0.1:8000/quan-tri/thong-ke?tuNgay=2026-11-01&denNgay=2026-11-30)
4. Mở phim **Running Man Việt Nam 2026: Về Nhà**, chọn suất còn bán của CN001 trong **Phòng 2 · Demo web**, chọn một ghế thường và một **Bắp rang bơ nhỏ**. Nhập `demo@example.com`. Thử `WEBGIAM10` cho đơn từ 100.000 ₫, bấm **Thanh toán demo** rồi tải lại để xem vé QR từ DB. [Phim PH001](http://127.0.0.1:8000/phim/PH001)
5. Với [đơn sản phẩm tại CN002](http://127.0.0.1:8000/san-pham?branch=CN002), `WEBTANGNUOC` tặng một nước uống nhỏ cho đơn từ 50.000 ₫ khi quà còn tồn.

Chạy `& '.\.venv\Scripts\python.exe' -m app.manage refresh` trong `backend` khi cần bổ sung lịch demo cho 7 ngày tới trong kỳ chiếu của phim. Nếu kỳ chiếu đã hết, gia hạn ngày kết thúc của phim ở khu quản trị trước khi bổ sung lịch. Lượt giữ ghế kéo dài tối đa 5 phút và kết thúc chậm nhất 5 phút trước giờ chiếu. Đơn và vé gắn với phiên trên trình duyệt đã đặt.

## Chạy frontend với dữ liệu giả lập

Mở PowerShell tại thư mục gốc của dự án.

```powershell
Set-Location -LiteralPath '.\frontend'
npm.cmd ci
npm.cmd run dev -- --strictPort
```

Mở [CineL09 trên localhost](http://127.0.0.1:5173/). `npm.cmd run build` tạo bản `dist/` và `npm.cmd run preview -- --strictPort` phục vụ bản đó ở cổng 4173. Khi phục vụ bản build bằng máy chủ khác, cấu hình các URL ứng dụng như `/phim/PH001` trả về `index.html` để làm mới trang được.

### Đường dẫn trên bản giả lập

| Đường dẫn | Nội dung |
|---|---|
| `/` và `/phim` | Phim nổi bật, đặt nhanh, tìm kiếm và bộ lọc lưu trong URL |
| `/phim/PH001` và `/lich-chieu` | Lọc lịch theo ngày và chi nhánh, xem định dạng, lồng tiếng và phụ đề |
| `/dat-ve/SC004` | Sơ đồ ghế, bắp nước của CN001 và thông tin nhận vé |
| `/don-hang/:maDon` và `/don-hang/:maDon/ket-qua` | Giữ chỗ, kiểm tra ưu đãi, thanh toán demo và vé có QR |
| `/san-pham?branch=CN002` | Đặt sản phẩm tại CN002, áp coupon `TANGNUOC` cho đơn đủ 50.000 ₫ |
| `/quan-tri/phim` | Thêm, sửa, xóa phim theo quy tắc v8 |
| `/quan-tri/suat-chieu` | Lọc và quản lý suất, tái hiện riêng lỗi lịch sử và trùng lịch |
| `/quan-tri/thong-ke` | Báo cáo khoản thu theo ngày xác nhận và chi nhánh |
| `/quan-tri/khuyen-mai` | Xem phạm vi phim và chi nhánh của từng mã |

### Kịch bản bản giả lập

1. Trên trang chủ, bấm **Xem suất chiếu**. Chọn suất 18:00 tại **Rạp Minh Họa 1** ngày 09/11/2026, mã `SC004`.
2. Chọn ghế `A2` và một **Bắp rang nhỏ**. Nhập `demo@example.com` rồi bấm **Tiếp tục**. Tạm tính 120.000 ₫.
3. Thử `GIAM10`. Voucher giảm 12.000 ₫, tổng còn 108.000 ₫. Bấm **Thanh toán demo**, xem mã vé và làm mới trang kết quả.
4. Mở khu quản trị. Thử thêm, sửa và xóa `PHDEMO01`, sửa `SC001` để thấy `P2001`, rồi tạo suất lúc 22:14 ngày 09/11 tại `PC001` để thấy `23P01`. Cận 22:15 được chấp nhận.
5. Dùng **Khôi phục dữ liệu demo** ở menu quản trị trước khi đối chiếu khoản thu tháng 11/2026. Bộ mẫu ban đầu có 2 giao dịch hợp lệ và tổng 239.000 ₫. Các thanh toán mới trong phiên demo cũng được cộng theo ngày xác nhận.

Giờ nghiệp vụ demo bắt đầu lúc **16:02 ngày 09/11/2026** tại Việt Nam và tiến theo thời gian thực. Các đơn mẫu `DHV801`–`DHV805` chờ đến 16:05. Bấm **Khôi phục dữ liệu demo** trước khi thử lại các URL đó. Thay đổi quản trị, đơn và vé được lưu với khóa `cinel09.mock.v1` trong bộ nhớ trình duyệt. Mỗi lượt giữ mới tối đa 5 phút và kết thúc chậm nhất 5 phút trước giờ chiếu. Khi mốc mô phỏng đã tiến ít nhất một giờ và mọi lượt giữ đã kết thúc, lịch demo quay lại 16:02 để tiếp tục đặt vé.

Các mã phim, chi nhánh, suất `SC001`–`SC008`, đơn thử mã và số thu ban đầu theo seed SQL v8. Giao diện dùng thêm suất `SCDEMO01`–`SCDEMO04` và sơ đồ ghế, giá, nội dung giới thiệu minh họa để có đủ ca tương tác. Nội dung liên hệ nhập vào chỉ dùng để kiểm tra định dạng tại bước tạo đơn demo.

## Kiểm thử

```powershell
npm.cmd run lint
npm.cmd run typecheck
npm.cmd run build
npm.cmd test
npx.cmd playwright install chromium
npm.cmd run test:e2e
```

Có thể dùng Chrome sẵn có bằng cách đặt `$env:CINEL09_BROWSER_CHANNEL = 'chrome'` trước `npm.cmd run test:e2e`. Playwright chạy một Vite riêng trên cổng 5176, với dữ liệu mock độc lập trong mỗi bài thử. Đặt `$env:CINEL09_CAPTURE = '1'` để cập nhật ảnh demo trong `docs/anh/`.

Các bài thử logic và trình duyệt kiểm tra ngày giờ Việt Nam, bộ lọc và tải lại, giữ ghế và xung đột, voucher/coupon, QR, các ca CRUD, lỗi lịch sử và lịch trùng, kết quả thống kê và bố cục 390/768/1440 px. Bài thử HTTP dùng phản hồi mẫu để kiểm tra hợp đồng lỗi và trường hợp mất kết nối.

Lượt kiểm tra bàn giao đạt lint, typecheck, build, 18 ca Vitest và 9 ca Playwright với dữ liệu giả lập.

### Kiểm thử qua PostgreSQL

Chạy từ `backend` khi PostgreSQL đang hoạt động. Bộ pytest tạo một database kiểm thử riêng và cài lại SQL trước khi thử.

```powershell
& '.\.venv\Scripts\python.exe' -m pip install -r requirements-dev.txt
& '.\.venv\Scripts\python.exe' -m pytest -q
```

Khi web đang chạy ở cổng 8000, chạy bộ Playwright tích hợp từ `frontend`. Ca kiểm thử khách hàng ghi một đơn thanh toán demo vào DB. Bộ chạy lấy mật khẩu quản trị từ `backend/.env`.

```powershell
$env:CINEL09_BROWSER_CHANNEL = 'chrome'
npm.cmd run test:live
```

Khi phát triển frontend, `npm.cmd run dev:api -- --strictPort` chạy Vite ở cổng 5173 và chuyển `/api` sang backend 8000 theo `frontend/.env.connected`.

- Ánh xạ màn hình, API, đối tượng SQL và kịch bản chấm. [Tài liệu Phần 3](docs/phan-3.md)
- Nguồn ảnh và thiết kế giao diện. [Ảnh CineL09](docs/anh-va-thiet-ke.md)
