# SIGN · Ký số và xử lý PDF

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Kế toán chuẩn bị tài liệu để gửi/in và thực hiện ký số khi có dịch vụ ký phù hợp. Hai chức năng đầu liên quan nhà cung cấp chữ ký, năm chức năng còn lại phục vụ xử lý tệp.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| SIGN-001 | **Gửi liên kết ký PDF từ xa**<br>Người dùng chọn PDF và tạo liên kết để người nhận mở và thực hiện ký qua dịch vụ ký số được tích hợp. Hệ thống theo dõi liên kết còn hạn, đã ký hoặc hết hạn và trả bản PDF đã ký cho người tạo. Nhà cung cấp, cơ chế xác thực người ký và thời hạn link cần chốt khi tích hợp. | Người nhận hợp lệ mở và ký đúng tài liệu, người tạo nhận đúng bản đã ký. Link hết hạn hoặc đã hoàn thành có trạng thái rõ ràng. Cần kiểm tra chữ ký và kết quả từ dịch vụ thực tế trước bàn giao. |
| SIGN-002 | **Ký phiếu/hợp đồng vừa tạo**<br>Kế toán từ bản xem trước của DOC-006 chọn Ký số, dùng phương án USB Token hoặc ký từ xa đã được tích hợp. Luồng chuyển đúng tài liệu vừa tạo sang ký và trả bản PDF đã ký, giảm bước tải xuống rồi upload lại. | Đúng mẫu và nội dung đã xem trước được đưa đi ký. Hủy hoặc lỗi ký không làm mất bản chưa ký. Phương án ký thực tế cần thống nhất cùng SIGN-001 và nhà cung cấp. |
| SIGN-003 | **Ghép PDF**<br>Người dùng chọn nhiều PDF, kéo thả sắp thứ tự rồi ghép thành một tệp tải về. Công cụ xử lý tại trình duyệt để thao tác nhanh với tài liệu đang có trên máy. | Trang của các tệp đầu vào xuất hiện đúng thứ tự trong bản ghép, không thiếu trang. Báo rõ tệp lỗi hoặc không đọc được. Công cụ PDF client-side không gửi nội dung tệp lên backend. |
| SIGN-004 | **PDF sang ảnh PNG**<br>Người dùng chọn PDF và độ phân giải để chuyển từng trang thành ảnh PNG, phù hợp khi cần gửi hình của một trang chứng từ. Một trang tải ảnh trực tiếp, nhiều trang có thể đóng thành ZIP. | Số ảnh bằng số trang được chuyển, đúng thứ tự và độ phân giải đã chọn. Chữ và nền ảnh đọc được trên bộ tài liệu thử. Tệp lỗi có thông báo, không báo thành công khi chưa tạo đủ ảnh. |
| SIGN-005 | **Ảnh sang PDF**<br>Người dùng chọn một hoặc nhiều ảnh, sắp thứ tự rồi tạo một PDF theo khổ A4 để gửi/in. Công cụ căn ảnh và chọn hướng trang phù hợp để giữ nội dung ảnh. | Đủ số ảnh, đúng thứ tự và không cắt mất nội dung. Kiểm tra ảnh dọc/ngang, nền trong suốt và các định dạng được hỗ trợ. Bản PDF mở và in được. |
| SIGN-006 | **Nén PDF**<br>Người dùng chọn PDF và mức chất lượng để giảm dung lượng khi gửi tài liệu. Công cụ tạo bản kết quả, cho biết dung lượng trước/sau và cho tải về, đồng thời giúp người dùng cân nhắc khả năng đọc sau nén. | Kiểm tra số trang và chất lượng chữ/hình. Nếu kết quả lớn hơn bản gốc, báo rõ để người dùng giữ bản gốc. Cần thông báo ảnh hưởng tới lớp chữ và chữ ký sẵn có nếu phương pháp nén thay đổi chúng. |
| SIGN-007 | **Word sang PDF**<br>Người dùng chọn tài liệu .doc, .docx hoặc .odt để tạo PDF dùng gửi và in. Kết quả cần giữ nội dung, font tiếng Việt, bảng và bố cục theo tài liệu gốc. Phương án chuyển đổi từng định dạng sẽ được xác định khi triển khai. | Đối chiếu kết quả trên bộ mẫu của cả ba định dạng, kiểm tra font, bảng và trang A4. Nêu rõ định dạng chưa hỗ trợ trong quá trình phát triển, hoàn thiện theo phạm vi trước bàn giao. |

## Hiện trạng triển khai

- **SIGN-003 đến SIGN-007 (Công cụ PDF):** Đã triển khai xử lý tại trình duyệt và lưu lịch sử thao tác metadata-only (`/api/signing/history`). Trong đó `SIGN-003` (Ghép PDF) đã hỗ trợ kéo-thả sắp xếp thứ tự tệp bằng HTML5 drag-and-drop song song với các nút Lên/Xuống; `SIGN-007` hỗ trợ `.docx` qua In / Lưu PDF A4.
- **SIGN-001 và SIGN-002 (Ký số):** Chưa tích hợp dịch vụ ký số hay USB Token; nhà cung cấp ký và giải pháp chuyển `.doc`/`.odt` trực tiếp cần được xác định khi triển khai.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

## Luồng nghiệp vụ

```mermaid
flowchart TD
    F[Chọn tài liệu] --> Choice{Tác vụ?}
    Choice -->|Công cụ PDF| Local[Xử lý tại trình duyệt]
    Local --> Result[Xem kết quả và tải về]
    Result -.->|Có tệp đầu ra| Save[Chọn lưu cá nhân dự kiến]
    Signed -.-> Save
    Choice -->|Ký trực tiếp| Provider[Dịch vụ ký hoặc USB Token]
    Choice -->|Link ký| Link[Người nhận mở liên kết]
    Link --> Provider
    Provider --> State{Kết quả ký?}
    State -->|Thành công| Signed[Nhận PDF đã ký]
    State -->|Lỗi hoặc hủy| Error[Báo lỗi và giữ bản chưa ký]
```

## Lưu kết quả · Dự kiến sau MVP

Với SIGN-003 đến SIGN-006, người dùng có thể chọn lưu PDF, ảnh hoặc ZIP đã tạo vào [Tệp của tôi](SRS-LIB-Personal.md) qua LIB-011. Tải xuống thông thường vẫn xử lý trên máy. Chỉ gửi đầu ra được chọn. SIGN-007 dùng hộp thoại in nên không tự lấy được PDF đã lưu trên máy.

Với SIGN-001 và SIGN-002, khi có kết quả ký thành công, người khởi tạo đã đăng nhập và có quyền nhận tệp được chọn lưu nguyên bản PDF đã ký. Không chuyển đổi lại, nén hoặc cấp quyền kho cho khách nhận liên kết. Lỗi ký hay hủy không được tạo bản mang nhãn đã ký.

## Các điểm cần làm rõ khi triển khai

- SIGN-001/002 cần nhà cung cấp, cách xác thực người ký, hỗ trợ USB Token hay ký từ xa, cách nhận và kiểm tra kết quả. Chưa có hợp đồng tích hợp đã chốt.
- Thời hạn link và xử lý mở lại, hết hạn, đã ký cần thống nhất. signing_links hiện là nền tảng dữ liệu.
- SIGN-003 đến SIGN-006 theo hướng xử lý tại trình duyệt. Cần kiểm tra tệp lỗi, kích thước lớn và tệp có bảo vệ theo từng công cụ.
- Khi phương pháp nén dựng lại trang, cần mô tả ảnh hưởng tới chất lượng, chọn chữ và chữ ký sẵn có.
- SIGN-007 cần giải pháp chuyển đổi và bộ mẫu cho .doc, .docx, .odt.

## Phần API đang có

GET /api/signing/health báo trạng thái module. Các endpoint `/api/signing/history` lưu nhật ký thao tác cá nhân dạng metadata-only (không tự động upload nội dung tệp đầu vào hoặc đầu ra của công cụ PDF lên backend; mọi API lịch sử kiểm tra quyền sở hữu `userId == actor.id()`). Hợp đồng tích hợp ký sẽ bổ sung cùng phương án nhà cung cấp.
