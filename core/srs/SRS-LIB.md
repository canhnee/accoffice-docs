# LIB · Kho tệp, biểu mẫu và bài hướng dẫn

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Nhân viên tìm bộ cài, tài liệu, biểu mẫu ngân hàng và hướng dẫn dùng chung. Admin đưa nội dung vào kho và quản lý quyền. MinIO lưu tệp, database lưu thông tin để tìm và phân loại.

**Mở rộng ngoài MVP** · [Tệp của tôi](SRS-LIB-Personal.md) bổ sung LIB-006 đến LIB-013. Tách kho cá nhân mỗi tài khoản khỏi kho dùng chung và kho nội bộ của Admin. [Cây thư mục, sơ đồ quyền và vòng đời tệp](SRS-LIB-Personal.md) · [Ca kiểm thử](../testing/Acceptance-Personal.md).

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| LIB-001 | **Kho phần mềm và tài liệu**<br>Người dùng tìm tệp theo tên hoặc nhóm thư mục để lấy đúng bộ cài Token, Driver, phần mềm hay tài liệu cần dùng. Tệp hỗ trợ xem trước có thể mở xem, các tệp khác tải về máy. Admin quản lý nội dung kho thông qua LIB-002. | Danh sách và thư mục hiển thị đúng, tìm thấy tệp đã có và tải đúng nội dung. Tệp bị xóa hoặc không có quyền cần thông báo phù hợp. |
| LIB-002 | **Upload lớn và quản lý thư mục**<br>Admin chọn tệp hoặc thư mục để đưa vào kho MinIO, gồm PDF, Word, ảnh, ZIP/RAR và các bộ cài lớn hơn 100MB. Giao diện cần thể hiện đích lưu và tiến trình upload. Admin có thể tổ chức tên/thư mục và xóa nội dung theo phạm vi đã thống nhất. Tệp truyền trực tiếp từ trình duyệt tới MinIO qua URL được backend cấp. | Kiểm tra tệp trên 100MB, nhiều định dạng và tổ chức thư mục. Upload thành công phải tải lại đúng dữ liệu, upload lỗi/hủy không được hiện như tệp hoàn chỉnh. Thao tác quản lý có kiểm tra quyền và nhật ký. |
| LIB-003 | **Biểu mẫu ngân hàng**<br>Kế toán chọn hoặc tìm ngân hàng bằng tên/mã để lấy bộ biểu mẫu đăng ký nộp thuế điện tử. Trang hiển thị rõ ngân hàng, thông tin cập nhật và tệp tải về. Admin duy trì bộ biểu mẫu gắn đúng từng ngân hàng. | Có bộ 40 biểu mẫu ngân hàng theo phạm vi khảo sát, ánh xạ đúng tên/mã và tải đúng tệp. Tìm kiếm và thông tin phiên bản/ngày cập nhật giúp người dùng chọn đúng mẫu. |
| LIB-004 | **Tài liệu nội bộ theo quyền**<br>Admin đánh dấu tài liệu cần hạn chế và áp dụng quyền phù hợp trong hai vai trò Admin/Kế toán. Người dùng chỉ thấy hoặc tải nội dung được phép, kể cả khi biết đường dẫn tệp hoặc gọi API trực tiếp. Danh mục tài liệu nào được cấp cho vai trò nào cần được làm rõ khi đưa tài liệu thực tế vào kho. | Người thiếu quyền không nhận được nội dung hoặc URL tải hợp lệ. Kiểm tra ở cả API danh sách và tải tệp. Ghi nhận thao tác cần truy vết. |
| LIB-005 | **Bài viết hướng dẫn**<br>Admin soạn, sửa và quản lý bài hướng dẫn bằng Markdown. Nhân viên tìm bài theo tiêu đề/nội dung, đọc hướng dẫn cài đặt hoặc thao tác nghiệp vụ và sao chép đoạn lệnh khi cần. Nội dung giúp tra cứu lại thay vì hỏi lặp lại các bước xử lý. | Nội dung đã lưu tìm và mở lại được, định dạng dễ đọc và không thực thi mã nhúng ngoài ý muốn. USER chỉ dùng quyền đọc, các thao tác quản lý kiểm tra quyền Admin. |

## Hiện trạng triển khai

Kế toán mở **Kho tài liệu** để tìm tệp chung, biểu mẫu ngân hàng, bài hướng dẫn hoặc vào [Tệp của tôi](SRS-LIB-Personal.md). Admin quản lý nội dung và kho hạn chế. Kiểm tra mã ngân hàng và tên mẫu trước khi tải. Bộ 40 biểu mẫu thật còn cần đối chiếu trước nghiệm thu.

## Luồng nghiệp vụ

```mermaid
flowchart TD
    A[Admin chọn tệp và thư mục đích] --> Grant[Backend kiểm tra quyền và cấp URL]
    Grant --> Upload[Trình duyệt upload tới MinIO]
    Upload --> Verify[Xác nhận tệp hoàn tất]
    Verify --> List[Hiện trong danh sách]
    U[Nhân viên tìm tài liệu] --> List
    List --> Rights{Được phép tải?}
    Rights -->|Có| Download[Xem hoặc tải đúng tệp]
    Rights -->|Không| Deny[Từ chối]
```

## Quy tắc sử dụng kho

- Admin chọn một hoặc nhiều tệp, hoặc chọn thư mục trên máy. Các tệp được gửi lần lượt. Tên thư mục đích có thể lồng nhiều cấp bằng dấu gạch chéo. Thư mục xuất hiện khi có tệp và biến mất khi không còn tệp. Tên trùng được giữ thành từng bản có mã tệp và thời gian tải lên riêng.
- Mỗi tệp phải có dữ liệu và tối đa 5 GiB trong một lần PUT. URL tạm có hiệu lực 30 phút. Nếu gặp lỗi, các tệp đã xác nhận vẫn còn trong kho. Khi tải tiếp, danh sách chỉ còn các tệp chưa xong. Chưa hỗ trợ tiếp tục từ một phần tệp đã tải.
- Máy chủ đối chiếu dung lượng và sao chép đúng phiên bản đối tượng tạm sang khóa riêng trước khi công bố. Hủy tải không xóa bản đã xác nhận. Tệp tạm được đưa vào hàng đợi dọn sau 2 giờ. Khi xóa tệp, quyền truy cập bị thu hồi ngay, dữ liệu vật lý được dọn theo chu kỳ 5 phút.
- Admin sửa tên, đường dẫn và quyền từng tệp. Chọn thư mục rồi chuyển cả nhánh sẽ di chuyển tất cả tệp con cùng phạm vi quyền, kể cả tệp ngoài bộ lọc tìm kiếm. Thư mục đích có sẵn nhận thêm các tệp. Thao tác không áp dụng cho biểu mẫu ngân hàng.
- Tệp dùng chung yêu cầu đăng nhập. Tệp nội bộ chỉ dành cho Admin. Máy chủ kiểm tra lại quyền khi trả nội dung, kể cả khi người dùng đã có đường dẫn từ trước. Nhật ký ghi hoạt động tải lên, xác nhận, hủy, đọc, sửa, di chuyển và xóa. Trình duyệt xem trước PDF, PNG, JPG, GIF, WebP. Các loại khác tải về máy.
- Chọn ngân hàng khi tải biểu mẫu. Khóa phân loại là mã ngân hàng. Danh mục gợi ý trong `library-banks.json` gồm 49 mã lấy từ [VietQR](https://api.vietqr.io/v2/banks) ngày 16/12/2026, chuẩn hóa chữ hoa và thêm SMBC theo tài liệu khảo sát. Kiểm tra riêng MB, SMBC, NAB và BVB. Danh mục này không chứng minh ngân hàng có dịch vụ nộp thuế và không thay cho bộ biểu mẫu. Admin phải tải đúng hồ sơ đã được xác minh.
- Bài viết được đọc chung trong hệ thống. Chỉ Admin có thể thêm, sửa và xóa. Định dạng hỗ trợ tiêu đề, danh sách, đoạn lệnh kèm sao chép và liên kết HTTPS. Bỏ qua HTML thô và không tự tải ảnh ngoài. Không đặt thông tin mật trong bài dùng chung.

## API

| Đường dẫn | Người dùng và tác dụng |
|---|---|
| GET /api/files?section=phanmem hoặc bieumau | Danh sách tệp đã hoàn tất theo quyền |
| GET /api/files/search | Tìm và phân trang tệp theo quyền |
| GET /api/files/folders | Lấy danh sách thư mục để chọn khi tải tệp |
| GET /api/files/banks | Danh mục mã và tên để chọn hoặc tìm kiếm |
| POST /api/files/presign | Admin gửi section, prefixPath, fileName, mime, size, internal để nhận id và uploadUrl. prefixPath của bieumau là mã ngân hàng |
| POST /api/files/{id}/complete | Admin đã tạo yêu cầu xác nhận sau khi PUT thành công |
| GET /api/files/{id}/download-url | Trả đường dẫn tương đối tới API có kiểm tra quyền. Client cần gửi Bearer token khi đọc nội dung |
| GET /api/files/{id}/content | Trả dữ liệu nhị phân nếu còn quyền đọc |
| PATCH /api/files/{id} | Admin gửi fileName, prefixPath và internal |
| PATCH /api/files/folder | Admin gửi from, to và internal để chuyển cả nhánh trong kho phần mềm |
| DELETE /api/files/{id} | Admin xóa tệp. Thêm ?cancel=true để chỉ hủy bản chưa hoàn tất |
| GET /api/articles | Danh sách hướng dẫn |
| GET /api/articles/search | Tìm và phân trang hướng dẫn |
| GET /api/articles/{id} | Đọc bài đã chọn |
| POST /api/articles hoặc /api/articles/{id} | Admin thêm hoặc sửa title và bodyMarkdown |
| DELETE /api/articles/{id} | Admin xóa bài |

Khi nâng cấp, migration V4 giữ nguyên trạng thái hiển thị của bản ghi cũ. Cần rà soát riêng nếu từng có tệp tải dở trước khi áp dụng V4. Sử dụng [ca nghiệm thu LIB](../testing/Acceptance.md#kho-tài-liệu-lib).
