# Nghiệm thu AUTH, DASH, ADM, TAX và LIB

[Quay lại SRS](../srs/SRS-Overview.md) · Dùng PostgreSQL riêng và hai tài khoản thử nghiệm. Chuẩn bị hai phiên trình duyệt độc lập. Mỗi hàng là một tình huống để đội nghiệp vụ kiểm tra, chưa phải xác nhận của người dùng.

Các tình huống [Tệp của tôi](Acceptance-Personal.md) và [chatbot và RAG](Acceptance-AI.md) là đề xuất riêng ngoài đợt nghiệm thu MVP.

| Mã | Thao tác | Kết quả mong đợi |
|---|---|---|
| AUTH-001 | Mở /admin khi chưa đăng nhập. Đăng nhập lần lượt bằng tên và email viết hoa | Chuyển đến /login. Cả hai cách đăng nhập đều trả đúng hồ sơ |
| AUTH-003 | Thử sai 5 lần xen kẽ tên và email, thử tiếp bằng mật khẩu đúng. Lặp lại với 8 lần sai cho các tên khác nhau cùng IP | Lần thứ 6 hoặc thứ 9 trả 429 kèm thời gian chờ. Người khác ở IP khác vẫn truy cập được. Sau khi hết hạn, đăng nhập thành công |
| AUTH-004 | Mở hai phiên. Đăng xuất một phiên, sau đó đăng nhập lại và chọn đăng xuất mọi thiết bị | Phiên thứ hai còn dùng được sau lần đầu. Sau lần sau, mọi phiên cũ bị từ chối ở API kế tiếp |
| AUTH-005 | Nhập sai xác nhận, sai mật khẩu cũ, mật khẩu mới trùng cũ, rồi đổi đúng | Ba trường hợp đầu có lỗi. Sau khi đổi, cần đăng nhập lại bằng mật khẩu mới |
| DASH-001 | So sánh trang chủ của hai vai trò. USER mở trực tiếp /admin và gọi GET /api/admin/users | Chỉ ADMIN có mục Quản trị. USER về trang chủ và API trả 403 |
| DASH-002 | Ctrl+K, nhập “quan tri”, Enter, Back, Forward. Thử Escape và menu trên điện thoại | ADMIN đến trang quản trị, lịch sử trình duyệt hoạt động, Escape đóng tìm nhanh. USER không có kết quả quản trị |
| DASH-003 | Ghim Thuế, tải lại, mở Thuế hai lần, về Tổng quan, đổi người dùng | Ghim còn nguyên, lịch sử chỉ có một mục Thuế. Tài khoản khác có danh sách riêng |
| ADM-001 | Tạo tài khoản, thử trùng tên hoặc email, sửa họ tên, đổi quyền, khóa rồi mở lại. Thử tự khóa hoặc tự hạ quyền | Trùng trả 409. Đổi quyền hoặc khóa thu hồi phiên cũ. Người đang bị khóa không đăng nhập được. ADMIN không thể tự mất quyền |
| ADM-003 | Lọc theo người dùng, hành động, ngày và chuyển trang. Kiểm tra chi tiết sửa tài khoản và cấu hình | Mới nhất trước, đúng giờ Việt Nam, xem được giá trị trước và sau. Không có mật khẩu, JWT hay thao tác sửa, xóa |
| ADM-005 | Sửa VAT, thêm giá gói và pháp nhân, lưu và mở lại. Vào công cụ Thuế. Thử giá âm, lẻ và tên gói trùng | Thuế suất mặc định khớp, kể cả 0%. Dữ liệu sai bị từ chối, cấu hình đã lưu được giữ nguyên |

Trong cấu hình dev, kiểm tra thêm nút Đăng nhập nhanh tài khoản dev khi các ô nhập đang trống. Nút gửi admin/admin123 qua API thông thường, có trạng thái chờ và cho thử lại nếu lỗi. DEV_LOGIN_ENABLED=true khôi phục tài khoản admin ở lần khởi động backend kế tiếp.

## Thuế và đơn giá

| Mã | Thao tác | Kết quả mong đợi |
|---|---|---|
| TAX-001 | Chọn 8%, tính xuôi với 100000 rồi tính ngược với 108000 | Tiền trước thuế 100.000 đ, VAT 8.000 đ, tổng 108.000 đ |
| TAX-002 | Từ Tổng quan hoặc Ctrl+K mở TAX-002. Nhập 108000, số lượng 2,5 và VAT 8%. Thử lại với 2.5 | Trước thuế 100.000 đ, VAT 8.000 đ. Sao chép hai đơn giá được `40.000,0000` và `43.200,0000` |
| TAX-002 | Đổi số lượng thành 0, âm hoặc để trống | Báo lỗi, ẩn kết quả cũ và nút sao chép |
| TAX-002 | Tổng 1 đ, số lượng 20000, VAT 0% | Đơn giá 0,0001 đ, nhân lại được 2 đ. Cảnh báo lệch +1 đ, tổng gốc vẫn là 1 đ |
| TAX-002 | Tổng 5 đ, số lượng 1, VAT 10% | Trước thuế 5 đ, VAT 0 đ. Cảnh báo tính lại VAT lệch +1 đ |
| TAX-003 | Nhập giá thu 1080000, giá niêm yết 864000, VAT 8%, TNDN 20% | Xuất chênh 216.000 đ, phần chưa VAT 200.000 đ, TNDN thử 40.000 đ, tổng thuế 120.000 đ, tổng thu 1.120.000 đ. Đổi xuất chênh thành 108000 thì tổng thu còn 1.100.000 đ |
| TAX-004 | Chọn doanh nghiệp, thử abc, 0101243150, 0000000000. Chọn cá nhân và thử mã giả 12 số | Mã sai bị chặn. Doanh nghiệp hiện dữ liệu VietQR hoặc thông báo riêng khi nguồn lỗi hay chưa có kết quả. Mã cá nhân sao chép được, tự xác nhận tại cổng Cục Thuế |
| TAX-006 | Admin dùng [CSV giả lập](bhxh-demo.csv) trên cơ sở dữ liệu thử. Thử thêm dòng trùng, hủy xem trước, sau đó nhập tệp gốc. Thử lại bằng tài khoản Kế toán | Tệp trùng báo dòng sai. Hủy giữ dữ liệu cũ. Tệp gốc có 3 địa bàn. Chỉ Admin thấy công cụ nhập, API từ chối USER |
| TAX-005 | Lọc tinh mau a, chọn TEST01, gõ dong hoặc 009 rồi thử 010 | Tìm được Xã Đông, sao chép mã 009 giữ số 0 đầu. Không thấy địa bàn bên TEST02 |

Tệp giả lập chỉ dùng thử, không chứa mã BHXH thực. Chỉ thử thay thế toàn bộ trên cơ sở dữ liệu riêng có thể bỏ đi.

Chạy `npm test` trong thư mục frontend với Node.js 22.23.4 để kiểm tra phép tính và `npm run build` để kiểm tra bản dựng.

## Kho tài liệu LIB

Dùng bộ dữ liệu thử riêng. Mở `/library` trong hai phiên Admin và Kế toán. Bật MinIO và khởi động lại backend để Flyway áp dụng V4. Khi frontend chạy ở cổng khác 5173, cấu hình CORS tương ứng cho cả API và MinIO.

| Mã | Thao tác | Kết quả mong đợi |
|---|---|---|
| LIB-002 | Admin tải tệp lớn hơn 100 MiB vào Token/Driver, tải thư mục con và thử dừng một lần tải khác | Có tiến trình. Tệp chưa hoàn tất không hiện trong kho. Chọn Token để chuyển cả nhánh, kiểm tra thư mục con và nhật ký |
| LIB-001 | Kế toán lọc thư mục, tìm theo tên không dấu, tải lại và so sánh SHA-256. Xem thử ảnh hoặc PDF | Tìm đúng tệp, bản tải khớp bản gốc, có nhật ký đọc |
| LIB-004 | Giữ đường dẫn content, Admin chuyển tệp sang nội bộ rồi Kế toán làm mới và gọi lại API | Kế toán không thấy tệp và nhận 403 khi đọc trực tiếp. Admin vẫn đọc được. Xóa tệp rồi thử lại trả 404 |
| LIB-003 | Admin tải biểu mẫu thử vào MB, gõ quan doi và chọn MB rồi chuyển sang NAB, BVB, SMBC | Chỉ hiện đúng mã MB. Thử thêm các tệp khác theo mã. Cần đối chiếu riêng 40 hồ sơ thật trước khi nghiệm thu đủ dữ liệu |
| LIB-005 | Admin thêm bài Markdown có tiêu đề, danh sách, khối lệnh và HTML thô. Kế toán tìm theo nội dung, sao chép lệnh, thử gọi API ghi. Admin sửa và xóa | Đọc và sao chép được, không thực thi HTML, USER bị từ chối ghi, danh sách phản ánh thay đổi |

## Hóa đơn điện tử (INV-004) và Ghép PDF (SIGN-003)

| Mã | Thao tác | Kết quả mong đợi |
|---|---|---|
| INV-004 | Admin mở `/einvoice`, thêm mẫu mới kèm ảnh minh họa và PDF báo giá, sửa thông tin rồi xóa một mục thử nghiệm | Lưu và cập nhật đúng thông tin, hiển thị ngày cập nhật; sau khi xóa không còn trong danh sách và MinIO không còn rác |
| INV-004 | Tải PDF và WebP nguyên vẹn, thử lại với PDF chỉ giữ 40 byte đầu và 48 byte cuối, WebP chỉ giữ 16 byte đầu. Thử cả PDF ở chức năng lưu kết quả ký | Bản nguyên vẹn lưu được. API trả 400 cho bản bị cắt trước khi ghi MinIO hoặc tạo bản ghi album |
| INV-004 | Kế toán mở `/einvoice`, lọc theo nhà cung cấp (`VNPT`, `Viettel`, `BKAV`, `MISA`, `Softdreams`), tìm theo từ khóa, mở ảnh lớn (lightbox) và tải PDF báo giá. Thử gọi API ghi | Không thấy nút thêm/sửa/xóa; ảnh mở rõ qua `blob:` URL, PDF tải về đúng tên tệp; API `POST`/`PUT`/`DELETE` trả `403` với tài khoản `USER` |
| SIGN-003 | Mở `/signing`, chọn từ hai tệp PDF trở lên, kéo-thả đổi thứ tự danh sách (ví dụ `alpha.pdf`, `beta.pdf` thành `beta.pdf`, `alpha.pdf`) rồi ghép PDF | Thứ tự trong danh sách cập nhật ngay khi thả; tệp PDF ghép có các trang đúng thứ tự mới và không gửi nội dung tệp lên backend |

## Chạy thử tại máy phát triển

Xem [hướng dẫn local](../../README.md#chạy-local). Hạ tầng nằm trong docs/docker-compose.yaml với project accouting-office, BE và FE chạy trên máy. Tại thư mục acc-office chạy lệnh sau.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Start-Local.ps1
```

## Kiểm thử tự động

- Backend có PasswordPolicyTest và AccountIntegrationTest. Bộ tích hợp chỉ chạy khi TEST_DB_URL trỏ tới cơ sở PostgreSQL thử nghiệm có tên kết thúc bằng _test. Flyway tạo bảng trên DB này, mỗi bài tích hợp hoàn tác dữ liệu của nó. Dùng tài khoản DB từ DB_USER và DB_PASSWORD. Không đặt biến khởi tạo admin trong môi trường CI.
- Ví dụ nếu DB thử nghiệm đã có sẵn ở cổng 55439, đặt `$env:TEST_DB_URL='jdbc:postgresql://127.0.0.1:55439/accoffice_test'` trong cửa sổ backend rồi chạy `mvn.cmd test`. Kiểm tra số bài bị bỏ qua.
- Frontend dùng `npm.cmd run build` để kiểm tra TypeScript và đóng gói. Kiểm tra luồng màn hình theo bảng trên ở 1366×900 và 375×812.

### Chạy kiểm tra trình duyệt

[Kịch bản Playwright](browser_check.py) dùng Python 3, gói playwright và Edge. Đặt ACC_TEST_BROWSER nếu dùng kênh Chromium khác. Kịch bản **tạo tài khoản, thêm pháp nhân và đổi VAT trên máy chủ nối với localhost:5173**. Chỉ dùng khi frontend và backend đang trỏ vào dữ liệu thử riêng có thể bỏ đi. TEST_DB_URL chỉ dành cho Maven, không thay đổi kết nối của máy chủ chạy độc lập.

Chạy tại thư mục chứa kịch bản, đặt thêm ACC_TEST_ADMIN nếu tên quản trị khác admin.

```powershell
$env:ACC_TEST_DISPOSABLE='1'
$env:ACC_TEST_PASSWORD=(Get-Credential -UserName admin -Message 'Tài khoản thử nghiệm').GetNetworkCredential().Password
try { python browser_check.py }
finally { Remove-Item Env:ACC_TEST_PASSWORD, Env:ACC_TEST_DISPOSABLE -ErrorAction SilentlyContinue }
```

## Lưu ý khi đưa lên máy chủ

- Trước khi chạy V3 trên dữ liệu cũ, rà các username chỉ khác nhau ở chữ hoa và thường. Chỉ mục duy nhất mới sẽ từ chối các tên trùng đó. Phiên JWT cũ không có mã phiên cần đăng nhập lại.
- Đặt JWT_SECRET ngẫu nhiên riêng cho môi trường, ít nhất 32 byte. Nếu không khai báo biến này, ứng dụng sinh khóa theo lần chạy và phiên cũ mất hiệu lực khi khởi động lại. Dùng HTTPS và đặt CORS_ALLOWED_ORIGINS đúng địa chỉ giao diện.
- Nginx ghi đè X-Forwarded-For bằng IP kết nối. Nếu API chỉ nhận lưu lượng qua proxy tin cậy, cấu hình xử lý forwarded headers tại máy chủ theo mạng triển khai và kiểm tra IP trong nhật ký. Mặc định API dùng IP kết nối trực tiếp, các máy đi qua cùng proxy có thể chung ngưỡng đăng nhập sai.
- Phần bảng giá và pháp nhân hiện lưu cấu hình. Kiểm tra áp dụng cho hợp đồng và VAT chênh khi triển khai DOC và TAX.
