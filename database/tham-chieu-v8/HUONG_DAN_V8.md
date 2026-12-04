# PostgreSQL đặt vé phim: v8 đã đồng bộ cho L09 Nhóm 8

Tài liệu này mô tả tên file trong bộ v8 nguyên gốc. Bản ứng dụng hiện dùng [bộ SQL theo đề mục BTL2](../README.md) cùng các thủ tục của Hậu và hàm của Trang.

Bộ này có schema, một file dữ liệu mẫu, năm truy vấn, năm chỉ mục và SQL Phần 2 để nối web. Đây là bản thử nghiệm môn học. Khuyến nghị tạo **database mới riêng** trong pgAdmin để có đúng dữ liệu báo cáo.

## Chạy trong pgAdmin

Mở **Query Tool** trên đúng database. Mở và chạy trọn từng file cài đặt theo thứ tự. Khi chạy file nhiều câu SELECT, bôi đen từng câu để dễ xem từng kết quả trong **Data Output**.

| Tình trạng | Thứ tự |
|---|---|
| Tạo DB demo mới | `01_tao_bang_v8.sql` → `02_du_lieu_mau_v8.sql` → `03_kiem_tra_khuyen_mai.sql` → `09_thu_tuc_crud_va_trigger.sql` → `10_thu_tuc_thong_ke_va_ham.sql` |
| Muốn giữ DB 30 bảng gốc hoặc v8 **trước khi đồng bộ** | Sao lưu; trên bản sao chạy `00_nang_cap_tu_30_bang.sql` → `03` → `09` → `10`. Giữ dữ liệu sẵn có, dùng DB mới riêng nếu cần bộ mẫu mới. |
| Chụp kết quả/demo | Sau khi cài mới, chạy `04_nam_truy_van.sql` và `05_demo_v8.sql` để xem dữ liệu; `11_demo_phan_2.sql` để chạy thao tác đúng và lỗi. File 11 hoàn tác dữ liệu minh họa khi chạy trọn. |

`01` và `00` là hai cách cài khác nhau. Cả hai cần extension PostgreSQL `btree_gist` để thực thi hai ràng buộc khoảng. Nếu quyền của tài khoản hiện tại không cho tạo extension, nhờ tài khoản quản trị DB của nhóm cài extension trong **DB demo** trước. `02` là **file mẫu duy nhất**, chỉ nạp một lần khi tạo database trắng. File `02b` cũ đã bỏ vì chạy cùng `02` sẽ tạo dữ liệu trùng. Sau khi có dữ liệu lịch sử mới cài `09` vì trigger yêu cầu suất mới bắt đầu ở `DA_LEN_LICH`.

`00` bổ sung/đồng bộ schema trong một giao dịch; từ bản 30 bảng tạo đủ 5 bảng v8, từ v8 cũ dùng lại bảng có sẵn. Cột ngôn ngữ gốc trước đây được lưu nguyên văn vào `cinema_legacy.suat_chieu_ngon_ngu_cu` rồi bỏ khỏi schema nghiệp vụ. Chỉ chuyển thông tin ghi rõ **phụ đề** hoặc **lồng tiếng**; chuỗi “Tiếng Việt” không tự suy ra đó là lồng tiếng. Migration không tự sửa tình trạng giao dịch, cấp phạm vi mã hay ghi điểm quá khứ. Dữ liệu cũ vi phạm ràng buộc mới sẽ làm migration dừng; xem tên ràng buộc trong **Messages**, `ROLLBACK` nếu phiên còn ở trạng thái lỗi và đối chiếu dữ liệu trước khi chạy lại. Mã cũ còn đọc `ngon_ngu_trinh_chieu` cần đổi sang cách đọc mới.

## Những điểm dùng để cập nhật bảng mapping

| Trong EERD | Trong PostgreSQL |
|---|---|
| GHẾ là thực thể yếu của PHÒNG CHIẾU | `ghe`: PK `(ma_phong, so_ghe)`; khóa bộ phận Số ghế. |
| ĐẶT GHẾ là thực thể yếu của ĐƠN HÀNG | `dat_ghe`: PK `(ma_don, so_dong)`; khóa bộ phận **Số dòng**. `ve` dùng FK ghép cùng cặp và UNIQUE. |
| Một ghế chỉ được giữ/chốt một lần trong một suất tại mỗi thời điểm | `dat_ghe.ma_suat` là cột kỹ thuật ngoài EERD, lấy từ đơn ở backend. FK `(ma_don, ma_suat)` xác nhận thuộc đơn; FK `(ma_suat, ma_phong)` xác nhận đúng phòng. Không đổi PK của `dat_ghe`. |
| Lồng tiếng, phụ đề và định dạng | `suat_chieu.long_tieng` có thể NULL = chiếu ngôn ngữ gốc; phụ đề để ở `suat_chieu_phu_de`. Hai FK ghép kiểm tra định dạng có ở cả `phim_dinh_dang` và `dinh_dang_ho_tro`. |
| LỊCH SỬ ĐIỂM tham gia toàn bộ vào Ghi nhận và Phát sinh | Hai FK `ma_the`, `ma_don` bắt buộc; `TICH_DIEM` dương và `THU_HOI_DIEM` âm. Mỗi đơn ghi tối đa một dòng mỗi loại. |
| Liên kết M:N Áp dụng phim, Áp dụng chi nhánh | Hai bảng nối với PK ghép `(ma_khuyen_mai, ma_phim)` và `(ma_khuyen_mai, ma_chi_nhanh)`. |
| PHÂN CÔNG bậc ba N:M:1 | PK `(ma_tai_khoan_nhan_vien, ma_ca)`, FK vị trí `ma_vi_tri` bắt buộc. |
| Hai nhóm chuyên biệt hóa và hai liên kết 1:1 | Giữ PK chung kiêm FK của các lớp con. Giữ FK + UNIQUE + NOT NULL ở `the_thanh_vien` và `ve`. PK/FK một mình chưa ép lớp con đúng một nhánh; `05` soát dữ liệu mẫu và luồng tạo tài khoản/khuyến mãi phải tạo đúng một nhánh. |
| Thuộc tính dẫn xuất | `v_diem_thanh_vien` cộng lịch sử; `v_luot_khuyen_mai` đếm đơn `DA_XAC_NHAN`. Giá từng dòng là giá giao dịch đã chốt; thời điểm kết thúc suất, tiền vé/tổng tiền tính từ dữ liệu nguồn. |

Tổng schema `cinema`: 35 bảng, 2 view, **37 CHECK có tên**, 35 PK, 52 FK, 12 UNIQUE, hai EXCLUDE và một unique index thanh toán còn hiệu lực. Dùng `05` để liệt kê CHECK và soát các nhánh, chủ thẻ, đánh giá có vé đã dùng. Bản `EERD_BTL_v8_Dong_bo.drawio` nằm trong gói bàn giao Codex; dùng tab `EERD_V8`. Quy tắc và lý do phản biện được ghi trong `QUYET_DINH_V8.md`.

## Quy tắc giữ ghế, khuyến mãi và thanh toán

- Chỉ một lượt đang hiệu lực cho cùng suất, phòng, ghế. `EXCLUDE` chặn hai khoảng giao nhau; khoảng giữ là `[thoi_diem_giu, han_giu)`, dòng đã chốt chiếm ghế cho suất đó cho đến khi được giải phóng theo luồng hủy. Hết hạn không tự đổi giá trị trạng thái cũ trong bảng; truy vấn và các lệnh chốt phải xét thời điểm. Một lần giữ mới sau hết hạn hoặc giải phóng được lưu với số dòng khác. Khoảng cách giữa hai suất chưa hủy cùng phòng được tính đến hết 15 phút vệ sinh.
- Đơn vé theo đặc tả dùng hạn ngắn hơn giữa **thời điểm tạo + 5 phút** và **giờ chiếu − 5 phút**; đơn sản phẩm dùng **thời điểm tạo + 5 phút**. CHECK chỉ chặn thời hạn sai/qua 5 phút ngay trong một dòng. BE phải dùng giờ DB, kiểm tra chi nhánh/ghế/trạng thái và mốc ngừng bán; DB bảo vệ xung đột khi ghi. Giữ email/số điện thoại theo đơn; checkout trực tuyến yêu cầu ít nhất một kênh liên hệ. Không thu thông tin từng người xem; nhân viên kiểm tuổi tại cổng.
- Mã phải có chi nhánh được cấu hình rõ. Quy ước nhóm: rạp mới không tự nhận mã; chiến dịch tất cả rạp phải chọn đủ rạp đang được hưởng. Danh sách phim trống nghĩa là không giới hạn phim; nếu có danh sách, phải có ghế còn giữ cho phim trong danh sách. Hai phạm vi phải cùng đúng. Cần điều kiện ghép từng cặp phim–rạp hoặc theo hạng ghế thì phải mở rộng mô hình sau.
- Tối đa một mã/đơn. Thời gian mã là `[bat_dau, ket_thuc)`; hạn mức `NULL` là không giới hạn, 0 là hết lượt. Voucher giảm tối đa bằng tạm tính, coupon không giảm tiền mà tặng sản phẩm thuộc danh mục rạp và có tồn đủ (kể cả mua thêm chính sản phẩm đó). `03` chỉ kiểm tra; chưa ghi đơn, giữ lượt hay trừ tồn.
- Cho phép thu 0 đồng khi giảm hết đơn; giá gốc của vé và hàng vẫn dương. Dùng `THANH_CONG` với mốc xác nhận cho thu, `DA_HOAN_TIEN` với số tiền hoàn bằng đúng số đã thu và mốc hoàn cho hoàn toàn bộ. Giao dịch thu 0 đồng có thể ghi nhận nội bộ, không gọi cổng thật. Chỉ mục duy nhất ngăn hai lần thu thành công cùng đơn; `ma_giao_dich_ngoai` vẫn UNIQUE. Chưa có tự phục vụ hủy vé/hoàn tiền trên web.

Ca thử cố định:

```sql
SELECT * FROM cinema.kiem_tra_khuyen_mai(
    'DHV801', 'GIAM10', TIMESTAMPTZ '2026-11-09 16:02+07'
);
```

| Đơn | Mã | Kết quả |
|---|---|---|
| DHV801 | GIAM10 | `OK`, giảm 12.000 trên 120.000 |
| DHV802 | GIAM10 | `SAI_PHIM` dù cùng CN001 |
| DHV803 | GIAM10 | `SAI_CHI_NHANH` dù đúng phim tại CN003 |
| DHV804 | TANGNUOC | `OK`, tặng 1 SP002 dù chỉ mua sản phẩm |
| DHV805 | GIAM10 | `CAN_VE_PHIM` vì đơn không có vé |

Ứng dụng thật gọi hàm với **hai tham số** sau khi xác thực chủ đơn. Mốc tháng 11 là fixture kiểm thử cửa sổ thời gian, không tái dựng được tồn kho hay trạng thái lịch sử. Dữ liệu ghế/đặt vé trực tiếp cần fixture giờ tương lai riêng.

## Đối tượng SQL Phần 2

| Mục | Đối tượng | Kiểm thử và liên kết web |
|---|---|---|
| 2.1 | `sp_them_phim`, `sp_sua_phim`, `sp_xoa_phim` | Admin phim gọi CALL. Xóa phim không có dữ liệu phụ thuộc; phim có lịch/thể loại hoặc dữ liệu tham chiếu báo lỗi FK. |
| 2.2, một bảng | `trg_suat_chieu_bao_ve_lich_su` | `BEFORE INSERT/UPDATE/DELETE` trên `suat_chieu`: thêm ở `DA_LEN_LICH`; không đổi/xóa suất đã kết thúc/đã hủy. Đây là ca demo trigger. Trùng thời gian do **EXCLUDE**, là ca bổ sung. |
| 2.2, nhiều bảng | `trg_don_hang_ghi_diem` | `AFTER UPDATE OF trang_thai`: đơn chuyển từ chờ sang xác nhận khi đã có khoản thu trong hạn; ghi điểm vào `lich_su_diem` cho thẻ hoạt động của người mua. Hủy đơn đã thu cần hoàn đủ trước và ghi thu hồi đúng số đã cấp. |
| 2.3 | `sp_thong_ke_khoan_thu`, `sp_thong_ke_soat_ve` | Có IF và FOR; trả OUT `ket_qua jsonb`. App đọc khoản thu từ thủ tục thứ nhất. Ngày cuối bao gồm trọn ngày Việt Nam. |
| 2.4 | `fn_tam_tinh_don`, `fn_tim_gia_ve` | Có IF và FOR; tính tổng giá đã chốt theo dòng và tra đúng một bảng giá. Hàm thứ hai nhận cờ ngày lễ tùy chọn. `kiem_tra_khuyen_mai` vẫn là hàm bổ sung. |

```sql
CALL cinema.sp_them_phim('PHDEMO01','Phim thử',100,'2026-11-01','2026-12-31','SAP_CHIEU');
CALL cinema.sp_sua_phim('PHDEMO01','Phim thử',105,'2026-11-01','2026-12-31','SAP_CHIEU');
CALL cinema.sp_xoa_phim('PHDEMO01');
CALL cinema.sp_thong_ke_khoan_thu('2026-11-01','2026-11-30',NULL,NULL);
CALL cinema.sp_thong_ke_soat_ve('CN002','2026-12-05','2026-12-05',NULL);
SELECT * FROM cinema.fn_tam_tinh_don('DH001');
SELECT * FROM cinema.fn_tim_gia_ve('SC008','A2');
```

Thêm/sửa nhận thêm sáu tham số tùy chọn theo thứ tự: ngôn ngữ gốc, tuổi tối thiểu, tóm tắt, ngày khởi chiếu, URL poster, URL trailer. Khi sửa, truyền toàn bộ giá trị form hoặc đọc và trộn các trường cũ trong cùng giao dịch. Sửa bản ghi phim và cấu hình thể loại/định dạng là hai thao tác khác nhau; procedure 2.1 chỉ ghi bảng `phim`.

Công thức demo điểm: `floor(so_tien/10000)` trên số đã thu; chỉ với thẻ hoạt động của người mua, gồm đơn chỉ sản phẩm. Hoàn đủ thì thu hồi số điểm đã ghi, không tính lại theo giá hiện tại. Thêm giao dịch thu/hoàn trước khi đổi trạng thái đơn, trong cùng transaction. Trigger không phải quy trình checkout: giá/giữ/chốt/phát hành vé, trừ tồn gồm quà, soát lại hạn mã và khóa chống gửi lặp cần được nối thêm ở giai đoạn web đặt vé thực.

## Năm truy vấn và chỉ mục

| Câu | Màn hình/nhu cầu | Kết quả mẫu |
|---|---|---|
| 1 | Tra suất của phim tại rạp và ngày, sắp xếp theo giờ | PH002 / CN002, 05/12: SC008 định dạng 3D |
| 2 | Sản phẩm còn hàng ở quầy | CN002: SP002, SP001, SP003 |
| 3 | Tra điểm và số lượt biến động từng thẻ | THE001: 18 qua 1 lượt; THE002: 5 qua 3 lượt |
| 4 | Vé phát hành/đã soát ở các suất đã kết thúc | CN001: SC001 2/1, SC002 0/0 |
| 5 | Rạp có tổng tiền thu chưa hoàn vượt bình quân rạp hoạt động | Chỉ CN001: 189.000đ |

Câu 5 là phần được phân công trước đó; câu 1–4 là mẫu dùng chung để nhóm đối chiếu. Câu 5 có hai lớp truy vấn lồng (SUM theo từng rạp rồi AVG); CN003 chưa có thu vẫn nằm trong mẫu số. Kỳ tháng 11: CN001 189.000đ, CN002 50.000đ, CN003 0đ, tổng 239.000đ, bình quân 79.666,67đ. Khoản thu thất bại và khoản 50.000đ đã hoàn của DH006 đều không được tính. Đây là số tiền thu thành công chưa hoàn, không phải lợi nhuận.

Để đo chỉ mục, tạo DB riêng **`cinema_v8_benchmark`**, chạy `01 → 02 → 08 → 07 (trước) → 06 → 07 (sau)`. File 08 sinh thêm 10.000 suất, 10.000 mã, 20.000 đơn và 20.000 thanh toán. Bảo đảm cùng dữ liệu và kế hoạch chạy tự nhiên, không tắt Seq Scan. Đối chiếu kiểu quét, số dòng, block đệm; nếu báo cáo thời gian, lặp nhiều lần trên cùng máy và nêu trung vị. Trên DB làm bài chỉ cài `06` khi cần, không chạy `08`.

Xem `KIEM_THU.md` để lấy kết quả PostgreSQL 18.7 và ca demo. Khi đưa vào báo cáo, chạy lại trên pgAdmin của nhóm để có ảnh thật.
