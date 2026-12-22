# DOC · Tạo phiếu và hợp đồng từ Word

## Điền biểu mẫu từ giấy tờ

Để đọc hóa đơn, mở một mẫu trong **Biểu mẫu**, chọn **Loại giấy tờ → Hóa đơn**, chọn một tệp rồi xác nhận gửi. Kết quả chỉ để đối chiếu. Đổi tệp hoặc loại giấy tờ sẽ xóa kết quả và yêu cầu xác nhận lại.

DOC gọi API OCR chung `/api/ai/ocr` cho cả ba loại. Chỉ giấy đăng ký doanh nghiệp và giấy tờ tùy thân hỗ trợ điền mẫu. Route tương thích `/api/templates/ocr-dkkd` vẫn được giữ cho client cũ. Người dùng phải chọn loại giấy tờ và xác nhận gửi tài liệu tới dịch vụ AI bên ngoài; giao diện cho xem trước tệp, phân tích, sửa trường nhận dạng được, rồi mới áp dụng vào các trường biểu mẫu còn trống phù hợp. Trường đã có dữ liệu hoặc người dùng đã sửa không bị ghi đè. Ảnh và PDF chỉ xử lý tạm trong bộ nhớ backend; không lưu vào MinIO bởi luồng OCR.

OCR giấy tờ tùy thân ánh xạ tên, số định danh, ngày/nơi cấp, ngày sinh, địa chỉ thường trú, điện thoại và email khi mẫu DOC có trường tương ứng. Tên doanh nghiệp, mã số thuế và chức vụ để trống nếu không thuộc loại giấy tờ hoặc không đọc được. Đã thử nhận dạng ảnh mẫu. Cần đối chiếu kết quả trên giấy tờ nghiệp vụ được phép sử dụng.

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Admin chuẩn bị mẫu cùng các trường điền, Kế toán chọn mẫu, điền thông tin rồi kiểm tra và xuất Word/PDF. Công cụ giảm việc nhập lặp lại trong các phiếu và hợp đồng.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| DOC-001 | **Thư viện mẫu phiếu và hợp đồng**<br>Kế toán chọn mẫu phù hợp theo loại phiếu/hợp đồng và nhà cung cấp, tìm theo tên rồi mở form điền. Cách phân loại giúp phân biệt các mẫu giống tên của những nhà cung cấp khác nhau. Admin chuẩn bị mẫu bằng DOC-002 và DOC-003. | Danh sách hiển thị đúng nhóm/nhà cung cấp, tìm và chọn đúng phiên bản mẫu. Hiện backend mới có API lấy danh sách mẫu, phần giao diện phân loại/tìm kiếm và dữ liệu còn cần hoàn thiện. |
| DOC-002 | **Nhập mẫu Word và nhận diện ô điền**<br>Admin tải mẫu .docx gốc để hệ thống gợi ý các vị trí cần nhập thông tin, gồm đoạn chấm, chỗ sau dấu hai chấm, ô bảng và checkbox. Kết quả là danh sách trường gợi ý để Admin kiểm tra trước khi cấu hình thành mẫu dùng chung. | Giữ được bản gốc, báo tệp không hợp lệ và nhận diện đúng trên bộ mẫu thực tế. Vị trí nhận diện chỉ là gợi ý để chuyển sang DOC-003, không tự coi mọi chỗ trống là trường bắt buộc. |
| DOC-003 | **Cấu hình biến và thử kết xuất mẫu**<br>Admin kiểm tra các vị trí đã nhận diện, đặt nhãn dễ hiểu, bật/tắt trường cần dùng và cấu hình lựa chọn checkbox. Hệ thống gắn biến vào mẫu Word rồi thử kết xuất để tìm lỗi trước khi cho nhân viên dùng. | Lỗi biến hoặc cấu trúc mẫu phải được báo khi kiểm thử. Mẫu hợp lệ điền dữ liệu thử ra đúng vị trí và giữ bố cục. Các mẫu cùng tên vẫn phân biệt được nhà cung cấp/loại. |
| DOC-004 | **Điền phiếu từ MST hoặc nhập tay**<br>Kế toán mở một mẫu đã cấu hình, nhập thông tin doanh nghiệp/cá nhân và các trường nghiệp vụ. Có thể tra MST để điền các trường nguồn trả về rồi sửa hoặc bổ sung bằng tay. Khi xong, chuyển sang xem trước để kiểm tra trước khi xuất. | Dữ liệu điền đúng trường, thông tin tra cứu thiếu vẫn cho nhập tay và không ghi đè bất ngờ nội dung đã sửa. MVP không yêu cầu CRM hay OCR. Trường bắt buộc được xác định theo từng mẫu. |
| DOC-005 | **Lập hợp đồng có bảng giá**<br>Kế toán chọn mẫu hợp đồng và pháp nhân bên A, nhập thông tin đối tác rồi thêm các dòng gói dịch vụ, số lượng, đơn giá và phí nếu mẫu có. Bảng giá/pháp nhân lấy từ ADM-005 hoặc dữ liệu người dùng nhập theo mẫu. Hệ thống tính tổng và tạo số tiền bằng chữ để đưa vào hợp đồng. | Bảng dòng, tổng tiền, tiền bằng chữ và thông tin hai bên khớp với dữ liệu nhập. Cần bộ hợp đồng mẫu và quy tắc tính được đối chiếu khi triển khai. Hiện chỉ có nơi lưu tham số, chưa có engine hợp đồng. |
| DOC-006 | **Xem trước, xuất Word và in A4**<br>Sau khi điền phiếu/hợp đồng, Kế toán xem trước bố cục, sửa nội dung nếu cần, tải bản DOCX hoặc in/lưu PDF khổ A4. Mục tiêu là gửi và in được chứng từ có thông tin, chữ tiếng Việt, bảng và số trang đúng mẫu. | So sánh bản xem trước, DOCX và bản in trên bộ mẫu thực tế. Không mất thông tin, lỗi font/bảng hoặc phát sinh trang trắng do tràn khổ. Luồng ký từ màn hình này thuộc SIGN-002. |

## Hiện trạng triển khai

DOC-001 đến DOC-006 đã có luồng quản lý mẫu, điền phiếu, lập hợp đồng, xem trước và xuất. Phân biệt bản nháp có thể sửa với DOCX đã xuất. Ký trực tiếp trên phiếu vẫn chờ tích hợp đối tác.

## Luồng nghiệp vụ

```mermaid
flowchart LR
    Upload[Admin tải mẫu Word] --> Detect[Gợi ý vị trí điền]
    Detect --> Configure[Admin kiểm tra và đặt biến]
    Configure --> Trial[Thử kết xuất]
    Trial --> Library[Công bố trong thư viện]
    Library --> Fill[Kế toán chọn và điền]
    Fill --> Preview[Xem trước]
    Fill -.-> Draft[Lưu nháp cá nhân dự kiến]
    Draft -.-> Fill
    Preview -.-> Save[Lưu bản DOCX cá nhân dự kiến]
    Preview --> Export[Xuất DOCX hoặc in PDF A4]
    Preview --> Sign[Chuyển ký khi đã tích hợp]
```

## Lưu nháp và kết quả

Trong DOC-004 và DOC-005, **Lưu nháp** lưu các trường, lựa chọn, dòng dịch vụ, giá đã nhập, pháp nhân và phiên bản mẫu trong [Tệp của tôi](SRS-LIB-Personal.md) theo LIB-011. Khi mở lại, không tự thay giá bằng bảng giá mới. Nếu mẫu bị rút hoặc người dùng mất quyền, báo cần chọn mẫu hợp lệ và kiểm tra lại trước khi xuất. Không thay đổi mẫu gốc.

Trong DOC-006, **Lưu vào tệp của tôi** lưu bản DOCX đã kết xuất, tách biệt với bản nháp có thể chỉnh sửa. Hộp thoại in của trình duyệt không trả lại tệp PDF cho ứng dụng. Chỉ cho lưu PDF vào kho khi ứng dụng thực sự có tệp kết quả. Nếu hết dung lượng, giữ form và cho tải DOCX về máy.

## Dữ liệu và phần cần làm rõ

- Cần bộ mẫu thật, phân loại phiếu/hợp đồng và nhà cung cấp. Trường bắt buộc, vị trí ký và cách tính theo từng mẫu sẽ đối chiếu trên các tệp này.
- MVP lấy dữ liệu từ nhập tay hoặc tra MST. CRM và OCR nằm ngoài phạm vi hiện tại.
- ADM-005 đã lưu bảng giá và pháp nhân. DOC-005 cần form, quy tắc tính, engine điền bảng và tiền bằng chữ.
- Giữ file Word gốc để cấu hình lại mẫu. Mẫu cần kiểm tra biến và kết xuất trước khi công bố.
- Tạo phiếu và ký tài liệu là hai bước liên quan. Phần ký do SIGN cung cấp.

## Phần API đang có

- `GET /api/templates`: lấy danh sách mẫu sắp theo `category` và `name`.
- `GET /api/templates/entities`: lấy danh sách pháp nhân bên A từ `ADM-005`.
- `GET /api/templates/{id}/original`: tải tệp `.docx` gốc từ MinIO.
- `POST /api/templates` (ADMIN): kiểm tra tệp `.docx` an toàn (không macro/ActiveX/nhúng), lưu MinIO và công bố cấu hình ô điền.
