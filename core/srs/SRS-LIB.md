# LIB · Kho tệp, biểu mẫu và bài hướng dẫn

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Nhân viên tìm bộ cài, tài liệu, biểu mẫu ngân hàng và hướng dẫn dùng chung. Admin đưa nội dung vào kho và quản lý quyền. MinIO lưu tệp, database lưu thông tin để tìm và phân loại.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| LIB-001 | **Kho phần mềm và tài liệu**<br>Người dùng tìm tệp theo tên hoặc nhóm thư mục để lấy đúng bộ cài Token, Driver, phần mềm hay tài liệu cần dùng. Tệp hỗ trợ xem trước có thể mở xem, các tệp khác tải về máy. Admin quản lý nội dung kho thông qua LIB-002. | Danh sách và thư mục hiển thị đúng, tìm thấy tệp đã có và tải đúng nội dung. Tệp bị xóa hoặc không có quyền cần thông báo phù hợp. Hiện có API danh sách/tải/xóa, giao diện kho còn thiếu. |
| LIB-002 | **Upload lớn và quản lý thư mục**<br>Admin chọn tệp hoặc thư mục để đưa vào kho MinIO, gồm PDF, Word, ảnh, ZIP/RAR và các bộ cài lớn hơn 100MB. Giao diện cần thể hiện đích lưu và tiến trình upload. Admin có thể tổ chức tên/thư mục và xóa nội dung theo phạm vi đã thống nhất. Tệp truyền trực tiếp từ trình duyệt tới MinIO qua URL được backend cấp. | Kiểm tra tệp trên 100MB, nhiều định dạng và tổ chức thư mục. Upload thành công phải tải lại đúng dữ liệu, upload lỗi/hủy không được hiện như tệp hoàn chỉnh. Thao tác quản lý có kiểm tra quyền và nhật ký. |
| LIB-003 | **Biểu mẫu ngân hàng**<br>Kế toán chọn hoặc tìm ngân hàng bằng tên/mã để lấy bộ biểu mẫu đăng ký nộp thuế điện tử. Trang hiển thị rõ ngân hàng, thông tin cập nhật và tệp tải về. Admin duy trì bộ biểu mẫu gắn đúng từng ngân hàng. | Có bộ 40 biểu mẫu ngân hàng theo phạm vi khảo sát, ánh xạ đúng tên/mã và tải đúng tệp. Tìm kiếm và thông tin phiên bản/ngày cập nhật giúp người dùng chọn đúng mẫu. |
| LIB-004 | **Tài liệu nội bộ theo quyền**<br>Admin đánh dấu tài liệu cần hạn chế và áp dụng quyền phù hợp trong hai vai trò Admin/Kế toán. Người dùng chỉ thấy hoặc tải nội dung được phép, kể cả khi biết đường dẫn tệp hoặc gọi API trực tiếp. Danh mục tài liệu nào được cấp cho vai trò nào cần được làm rõ khi đưa tài liệu thực tế vào kho. | Người thiếu quyền không nhận được nội dung hoặc URL tải hợp lệ. Kiểm tra ở cả API danh sách và tải tệp. Ghi nhận thao tác cần truy vết. Hiện model mới có cờ is_internal, chưa hoàn thiện thực thi quyền. |
| LIB-005 | **Bài viết hướng dẫn**<br>Admin soạn, sửa và quản lý bài hướng dẫn bằng Markdown. Nhân viên tìm bài theo tiêu đề/nội dung, đọc hướng dẫn cài đặt hoặc thao tác nghiệp vụ và sao chép đoạn lệnh khi cần. Nội dung giúp tra cứu lại thay vì hỏi lặp lại các bước xử lý. | Nội dung đã lưu tìm và mở lại được, định dạng dễ đọc và không thực thi mã nhúng ngoài ý muốn. USER chỉ dùng quyền đọc, các thao tác quản lý kiểm tra quyền Admin. |

## Hiện trạng triển khai

LIB-001 và LIB-002 có phần API cơ bản. Giao diện kho, biểu mẫu ngân hàng, quyền tài liệu nội bộ và bài viết còn cần triển khai.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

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

Sơ đồ mô tả luồng đích. Bước xác nhận upload hoàn tất còn cần bổ sung vào code.

## Các điểm cần làm rõ khi triển khai

- Backend hiện tạo bản ghi khi cấp URL upload. Cần xử lý upload lỗi/hủy để danh sách chỉ coi tệp đã hoàn tất là dùng được.
- Giới hạn dung lượng, trùng tên, đổi tên/di chuyển và thao tác cả thư mục cần đặc tả chi tiết theo UI. Yêu cầu tệp >100MB vẫn giữ trong MVP.
- LIB-003 cần bộ tệp của 40 ngân hàng và ánh xạ tên/mã.
- LIB-004 hiện mới có is_internal. Cần xác định danh mục tài liệu cho hai vai trò và thực thi quyền ở danh sách lẫn đường dẫn tải.
- LIB-005 cần API quản lý, UI tìm/đọc và soạn Markdown.

## Phần API đang có

GET /api/files nhận section. POST /api/files/presign nhận section, prefixPath, fileName, mime, size, internal và trả objectKey/uploadUrl. GET /api/files/{id}/download-url trả URL tải. DELETE /api/files/{id} xóa tệp, yêu cầu ADMIN. Các endpoint hiện tại chưa hoàn thiện quyền tài liệu nội bộ.
