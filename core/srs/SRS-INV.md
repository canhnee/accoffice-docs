# INV · Tiện ích hóa đơn điện tử

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Kế toán tra tờ khai, cấu hình mẫu, tập hợp hóa đơn và xem tài liệu của nhà cung cấp. Các thao tác gọi MS-Invoice cần kết nối được cấp quyền và có dữ liệu thực tế để đối chiếu.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| INV-001 | **Tra trạng thái TK01-MS**<br>Kế toán nhập mã thông điệp của tờ khai gửi MS-Invoice để biết yêu cầu đã được tiếp nhận/xử lý ra sao. Công cụ kiểm tra đầu vào, gọi nguồn tích hợp và hiển thị trạng thái hoặc lỗi từ nhà cung cấp. | Mã không hợp lệ, không tìm thấy và lỗi kết nối được báo riêng. Kết quả đối chiếu được với cùng mã trên hệ thống nhà cung cấp. Hiện API chỉ trả trạng thái chờ triển khai. |
| INV-002 | **Khởi tạo mẫu hóa đơn**<br>Kế toán chọn loại hóa đơn và nhập các thông tin cấu hình mẫu, như ký hiệu, màu, QR và các trường cần hiển thị. Công cụ gửi cấu hình qua kết nối MS-Invoice được cấp quyền để giảm thao tác lặp lại trên cổng nhà cung cấp. | Mẫu tạo đúng cấu hình và hiện kết quả/lỗi rõ ràng, tránh tạo lặp do bấm nhiều lần. Chưa có hợp đồng tích hợp đã xác minh, cần API và cách cấp quyền chính thức trước triển khai luồng thật. |
| INV-003 | **Tải hóa đơn PDF/XML hàng loạt**<br>Kế toán chọn khoảng ngày, loại hóa đơn và các bộ lọc, xem kết quả phù hợp rồi chọn tải PDF, XML hoặc gói ZIP. Tiện ích giúp tập hợp nhiều hóa đơn phục vụ lưu hồ sơ và đối chiếu. | Tải đúng hóa đơn theo bộ lọc và đúng định dạng. Có tiến trình, tổng số thành công/lỗi và cách nhận biết tệp thiếu. Điều kiện trạng thái hóa đơn, phân trang và giới hạn tải cần đối chiếu API MS-Invoice thực tế. |
| INV-004 | **Album mẫu hóa đơn và báo giá**<br>Kế toán xem mẫu thiết kế và bảng báo giá theo nhà cung cấp để chọn phương án phù hợp. Có thể tìm nhóm mẫu, xem ảnh lớn hoặc tải PDF báo giá. Admin cập nhật tài liệu để người dùng dùng đúng phiên bản. | Ảnh/PDF gắn đúng nhà cung cấp, có thông tin cập nhật và mở/tải được. Bộ khảo sát đề cập năm nhà cung cấp, dữ liệu thực tế cần được đưa vào và kiểm tra trước bàn giao. |

## Hiện trạng triển khai

- **INV-004 (Album mẫu hóa đơn và báo giá):** Đã triển khai đầy đủ Backend (`V10__invoice_album.sql`, `/api/einvoice/album`, lưu trữ ảnh/PDF báo giá qua `MinioStorageAdapter`, ghi nhật ký `ActivityEvent`) và Frontend (`EInvoicePage.tsx`: lọc theo 5 nhà cung cấp `VNPT`, `Viettel`, `BKAV`, `MISA`, `Softdreams`, lọc nhóm mẫu động, tìm kiếm, xem ảnh thumbnail/lightbox qua `blob:` URL, tải PDF báo giá và modal thêm/sửa/xóa cho `ADMIN`).
- **INV-001 đến INV-003:** `INV-001` mới có endpoint mẫu `GET /api/einvoice/tk01` trả `READY_TO_IMPLEMENT`. Chưa có kết nối MS-Invoice hay API chính thức; giao diện hiển thị rõ trạng thái chờ cấu hình/kết nối từ nhà cung cấp (không gọi giả lập).

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

## Luồng nghiệp vụ

```mermaid
flowchart TD
    Choice[Kế toán chọn tác vụ] --> Lookup[Nhập mã tra TK01]
    Choice --> Create[Cấu hình mẫu]
    Choice --> Download[Lọc hóa đơn]
    Lookup --> API[Kết nối MS-Invoice được cấp quyền]
    Create --> API
    Download --> API
    API --> Response[Hiện kết quả hoặc lỗi thực tế]
    Response --> Files[Tải tệp nếu tác vụ có kết quả tệp]
    Files -.->|INV-003| Save[Chọn lưu PDF, XML hoặc ZIP cá nhân dự kiến]
    Choice --> Catalog[Xem mẫu và báo giá trong thư viện]
```

## Lưu hóa đơn đã tải · Dự kiến sau MVP

Khi INV-003 có kết nối nhà cung cấp và đã trả tệp, người dùng chọn PDF, XML hoặc ZIP cần lưu vào [Tệp của tôi](SRS-LIB-Personal.md) qua LIB-011. Hiện số lượng và tổng dung lượng trước khi xác nhận. Nếu một phần thất bại, liệt kê từng mục đã lưu và mục lỗi, cho thử lại mục lỗi mà không tạo bản trùng. Không lưu thông tin đăng nhập nhà cung cấp trong tệp hoặc nhật ký. Bản cá nhân không thay thế việc nộp hồ sơ vào kho chính thức.

## Các điểm cần làm rõ khi triển khai

- Cần API/Token hoặc phương án cấp quyền chính thức, tài khoản thử, trạng thái trả về và giới hạn truy vấn.
- INV-001 cần mã thông điệp thực tế để đối chiếu.
- INV-002 cần cấu hình mẫu được hỗ trợ và kiểm tra kết quả tạo trên tài khoản nhà cung cấp.
- INV-003 cần xác định bộ lọc, khoảng ngày, trạng thái hóa đơn, phân trang và xử lý tải thiếu/lỗi theo API.
- INV-004 đã có API quản trị và giao diện xem/tải; cần Admin nạp bộ ảnh/PDF báo giá thực tế theo 5 nhà cung cấp trước khi nghiệm thu dữ liệu.

## Phần API đang có

- `GET /api/einvoice/tk01` nhận `code`, hiện trả `READY_TO_IMPLEMENT` (giữ nguyên chờ tích hợp MS-Invoice cho `INV-001`; các API của `INV-002` và `INV-003` sẽ bổ sung sau khi xác minh dịch vụ).
- **INV-004 (`/api/einvoice/album`):**
  - `GET /api/einvoice/album`: Lấy danh sách mẫu hóa đơn và báo giá; hỗ trợ tham số tùy chọn `provider`, `groupName`, `q`.
  - `GET /api/einvoice/album/{id}/image`: Stream ảnh xem trước (`Content-Disposition: inline`, `Cache-Control: private, no-store`, `X-Content-Type-Options: nosniff`).
  - `GET /api/einvoice/album/{id}/quote-pdf`: Tải tệp PDF báo giá (`Content-Disposition: attachment` kèm tên tệp).
  - `POST /api/einvoice/album` (`ADMIN`, `multipart/form-data`): Tạo mới mục album gồm `metadata` JSON và tùy chọn `image` / `quotePdf`; kiểm tra magic bytes & cấu trúc thực tế của ảnh/PDF (`FileContentValidator`) trước khi ghi MinIO, lưu object qua `MinioStorageAdapter`, dọn object mới qua `library_cleanup` nếu DB rollback và ghi `ActivityEvent`.
  - `PUT /api/einvoice/album/{id}` (`ADMIN`, `multipart/form-data`): Cập nhật `metadata` và thay thế `image` / `quotePdf` nếu có; kiểm tra nội dung tệp mới trước khi ghi, ghi nhận object cũ vào `library_cleanup` trong cùng transaction và chỉ xóa trên MinIO ở `afterCommit` (có retry tự động nếu MinIO tạm lỗi).
  - `DELETE /api/einvoice/album/{id}` (`ADMIN`): Xóa bản ghi album, đưa object liên quan vào `library_cleanup` trong cùng transaction, chỉ xóa MinIO ở `afterCommit` và ghi `ActivityEvent`.
