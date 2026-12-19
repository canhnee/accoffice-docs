# ADM · Quản trị người dùng và cấu hình dùng chung

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Admin vận hành AccOffice qua ba thẻ Người dùng, Nhật ký và Cấu hình tại /admin. Vai trò Kế toán dùng các công cụ nghiệp vụ, không được cấp tài khoản hoặc sửa các tham số dùng chung.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| ADM-001 | **Quản lý người dùng**<br>Admin cấp tài khoản cho nhân viên mới bằng tên đăng nhập, họ tên, email tùy chọn, mật khẩu ban đầu và vai trò Admin/Kế toán. Khi nhân viên đổi nhiệm vụ, Admin sửa hồ sơ hoặc quyền. Khi ngừng sử dụng, Admin khóa tài khoản và có thể mở lại sau. Khóa hoặc đổi quyền sẽ thu hồi phiên cũ. | Tài khoản mới đăng nhập được theo đúng vai trò. Tên/email trùng bị từ chối. Admin không tự khóa hoặc tự hạ quyền chính mình. Khóa tài khoản chặn đăng nhập, đổi quyền áp dụng ở phiên mới và có nhật ký. |
| ADM-003 | **Tra cứu nhật ký**<br>Admin xem ai đã thao tác gì và vào lúc nào để truy vết thay đổi. Có thể lọc theo tài khoản, hành động và khoảng ngày, mở chi tiết rồi chuyển trang kết quả. Ví dụ khi cấu hình hoặc tài khoản bị đổi, Admin tìm hoạt động tương ứng để xem người thực hiện và nội dung trước/sau. | Kết quả mới nhất trước, có người thực hiện, thời điểm giờ Việt Nam, hành động, IP và chi tiết. Các bộ lọc/phân trang trả đúng kết quả. UI chỉ cho đọc, không có thao tác sửa/xóa nhật ký hoặc hiển thị bí mật. |
| ADM-005 | **Cấu hình dùng chung**<br>Admin quản lý ba nhóm tham số. VAT mặc định là mức chọn sẵn khi mở công cụ tính, người dùng vẫn chọn lại cho công việc cụ thể. Bảng giá gồm tên gói dịch vụ và giá VND, dự kiến dùng trong VAT chênh và hợp đồng. Pháp nhân bên A gồm tên công ty, MST và địa chỉ của bên đứng tên hợp đồng. Admin thêm/sửa/xóa dòng rồi lưu để các công cụ liên quan dùng chung. | Dữ liệu hợp lệ lưu đủ và mở lại vẫn còn, dữ liệu sai từ chối cả lần lưu. Đổi VAT rồi mở trang Thuế nhận mức mặc định mới. Bảng giá/pháp nhân hiện mới lưu cấu hình, việc tự điền hợp đồng và tính VAT chênh sẽ nghiệm thu ở DOC/TAX. |

## Hiện trạng triển khai

Ba thẻ đã có API và giao diện. VAT mặc định đã nối với trang Thuế. Bảng giá và pháp nhân hiện lưu cấu hình, sẽ được nối vào TAX-003 và DOC-005.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

## Giải thích các nhóm cấu hình

- VAT mặc định là mức chọn sẵn khi mở công cụ VAT. Người dùng vẫn chọn lại cho phép tính đang làm.
- Bảng giá gói gồm tên gói dịch vụ và giá VND, dự kiến giúp chọn giá khi tính VAT chênh hoặc lập hợp đồng.
- Pháp nhân bên A là thông tin công ty đứng tên một bên trong hợp đồng, gồm tên, MST và địa chỉ.
- Hiện bảng giá và pháp nhân mới lưu dữ liệu. Cần engine TAX/DOC để tự điền vào phép tính hoặc hợp đồng.

## Ví dụ sử dụng

1. Admin tạo tài khoản quyền Kế toán cho nhân viên mới.
2. Nhân viên đăng nhập và dùng công cụ được phép.
3. Nhân viên đổi nhiệm vụ, Admin sửa quyền. Các phiên cũ bị thu hồi để quyền mới được áp dụng khi đăng nhập lại.
4. Nhân viên ngừng dùng hệ thống, Admin khóa tài khoản và có thể mở lại sau.
5. Khi cần truy vết, Admin vào Nhật ký để tìm thời gian, người thực hiện và nội dung thay đổi.

## Luồng sửa tài khoản

```mermaid
flowchart TD
    Request[Thay đổi tài khoản] --> Allowed{Là ADMIN?}
    Allowed -->|Không| Deny[403]
    Allowed -->|Có| Valid{Dữ liệu hợp lệ và giữ quyền bản thân?}
    Valid -->|Không| Error[400 hoặc 409]
    Valid -->|Có| Write[Lưu người dùng]
    Write --> Changed{Khóa hoặc đổi quyền?}
    Changed -->|Có| Revoke[Thu hồi phiên]
    Changed -->|Không| Audit[Ghi nhật ký]
    Revoke --> Audit
    Audit --> Done[Hoàn tất giao dịch và cập nhật danh sách]
```

## Các quy ước cần đối chiếu với kế toán

- Tên đăng nhập cố định, dài 3–80 ký tự ASCII gồm chữ, số, dấu chấm, gạch dưới và gạch ngang. Email không bắt buộc. Không xóa cứng người dùng.
- Giữ các mức VAT 0, 5, 8, 10 theo công cụ hiện có. Cấu hình là giá trị gợi ý khi mở trang, không suy ra quy định thuế hay tự áp dụng theo ngày. Giữ trường thời hạn cũ nếu có.
- Giá gói là số nguyên VND không âm. Tên gói và mã số thuế pháp nhân không lặp. Cho phép để trống danh sách pháp nhân khi chưa có thông tin.
- Ghi thay đổi cấu hình và hồ sơ trước/sau, không ghi bí mật. Cấu hình dev dùng admin/admin123 và khôi phục tài khoản khi DEV_LOGIN_ENABLED=true. Khi tắt cờ dev, chỉ tạo quản trị đầu tiên từ biến môi trường nếu bảng users trống và áp dụng kiểm tra mật khẩu thông thường.


## Quản trị lưu trữ · Dự kiến sau MVP

Theo [Tệp của tôi](SRS-LIB-Personal.md), Admin xem dung lượng và điều chỉnh hạn mức (LIB-008), xét đề xuất công bố (LIB-012) và bàn giao (LIB-013). Màn hình tài khoản không hiển thị tên hay nội dung tệp riêng. Nhật ký ghi cả việc đổi hạn mức, hỗ trợ, phê duyệt và bàn giao.

~~~mermaid
flowchart TD
    A[Khóa tài khoản] --> B[Thu hồi phiên và dừng tải dở]
    B --> C{Có tệp cần bàn giao?}
    C -->|Không| D[Giữ theo chính sách]
    C -->|Có| E[Chọn người nhận và xem trước]
    E --> F{Đủ chỗ và đã xác nhận?}
    F -->|Không| G[Giữ quyền sở hữu cũ]
    F -->|Có| H[Chuyển từng tệp đã xác minh]
    H --> I[Ghi kết quả và mục cần thử lại]
~~~

Khóa tài khoản có hiệu lực ngay cả khi chưa có người nhận hoặc bàn giao lỗi. Quyền hỗ trợ phải có phạm vi và thời hạn riêng.

<a id="quan-tri-han-muc-ai"></a>

## Quản trị hạn mức AI

**Phạm vi mở rộng ngoài MVP.** Admin mở mục AI trong trang quản trị để phân bổ số lượt hỏi chat, lượt OCR và ngân sách token chat mỗi ngày. Kế toán chỉ xem mức sử dụng của mình. Áp dụng [quy tắc tính lượt và token](SRS-AI.md#han-muc-ai) cho cả Admin và Kế toán.

### Hiện trạng và phần cần hoàn thiện

| Hạng mục | Đã có | Cần triển khai |
|---|---|---|
| Mặc định cho mỗi tài khoản | Backend đọc `AI_DAILY_CHAT_LIMIT` và `AI_DAILY_OCR_LIMIT`. Giá trị dự phòng trong mã là 100 lượt hỏi và 25 lượt OCR mỗi ngày. | Admin chỉnh trên giao diện, lưu vào cơ sở dữ liệu và xem nguồn cấu hình đang áp dụng. |
| Riêng từng tài khoản | Chọn tài khoản, đặt Chat/ngày, OCR/ngày và bật hoặc tắt AI. | Sửa lỗi kế thừa, hiển thị mức thực tế và thêm thao tác khôi phục mặc định. |
| Theo dõi | Có thống kê sử dụng theo tài khoản và ngày. | Giới hạn token chat, cảnh báo chênh lệch, hiển thị lượt đang giữ và nhật ký thay đổi chính sách. |

**Lỗi cần sửa trước nghiệm thu.** Khi đã có bản ghi riêng, `AiUsageService` đọc trường trống bằng `getLong()` nên có thể nhận 0. Ví dụ, chỉ sửa OCR có thể làm mất lượt chat. API quản trị, bộ đếm và bước kiểm tra trước khi gửi phải cùng phân biệt giá trị trống với số 0.

### Thao tác của Admin và tiêu chí nghiệm thu

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| AI-002 · Mức chung | Admin mở **Hạn mức mặc định**, xem và sửa số lượt hỏi/ngày, lượt OCR/ngày và ngân sách token chat/ngày cho mỗi người. Trước khi lưu, xem giá trị cũ, mới và số tài khoản chịu ảnh hưởng theo từng trường. | Lưu một lần, có hiệu lực từ yêu cầu kế tiếp trên mọi máy chủ, không cần khởi động lại. Mức riêng giữ nguyên. Hủy thao tác không thay đổi dữ liệu. |
| AI-001, AI-002 · Mức riêng | Admin tìm tài khoản theo tên hoặc tên đăng nhập, xem mức đang áp dụng, nguồn từng mức, đã dùng, đang giữ và còn lại. Chọn **Dùng mặc định** hoặc nhập giá trị riêng cho từng trường rồi lưu. | Chỉ tài khoản được chọn thay đổi. Đổi người trong lúc đang tải không hiển thị hoặc ghi nhầm dữ liệu. Đặt riêng OCR không làm thay đổi chat và ngược lại. |
| AI-002 · Khôi phục | Admin chọn **Khôi phục mặc định**, xem trước các mức sau khôi phục rồi xác nhận. | Bỏ các mức riêng, giữ nguyên trạng thái bật/tắt AI, số đã dùng và đang giữ. Lần sau thay đổi mức chung, tài khoản tự nhận mức mới. |
| AI-002 · Ngừng sử dụng | Admin tắt AI cho một người hoặc đặt 0 cho riêng chat hay OCR. | Tắt AI chặn cả hai chức năng. Đặt 0 lượt chỉ chặn chức năng tương ứng. Bật lại trong ngày không cấp lại lượt đã dùng. |
| ADM-003 · Truy vết | Admin lọc nhật ký theo thời gian, người sửa và tài khoản chịu tác động hoặc phạm vi chung. | Ghi người sửa, thời gian giờ Việt Nam, đối tượng, từng giá trị trước và sau, trạng thái kế thừa và kết quả. Không ghi nội dung câu hỏi, tài liệu hay khóa API. |

### Thứ tự áp dụng

~~~mermaid
flowchart TD
    A[Nhận yêu cầu] --> B{Tài khoản được bật AI?}
    B -->|Không| C[Từ chối sử dụng AI]
    B -->|Có| D{Trường này có mức riêng?}
    D -->|Có, kể cả 0| E[Dùng mức riêng]
    D -->|Không| F{Admin đã lưu mức chung?}
    F -->|Có| G[Dùng mức chung]
    F -->|Không| H[Dùng cấu hình khởi tạo]
    E --> I[Đối chiếu với đã dùng và đang giữ]
    G --> I
    H --> I
~~~

- Xét độc lập từng trường. Giá trị riêng để trống nghĩa là kế thừa, không sao chép con số hiện tại. Mức chung của chat và OCR phải là số nguyên lần lượt từ 0 đến 100.000 và từ 0 đến 10.000. Không chấp nhận số âm, số lẻ hoặc ký tự. Nếu một trường sai, giữ nguyên toàn bộ cấu hình trước đó.
- Token chat có ba lựa chọn ở tài khoản gồm kế thừa, đặt số nguyên dương hoặc 0 để chặn gọi mô hình chat. Mức chung cho phép **Chưa áp giới hạn token** khi chưa được duyệt. Trạng thái này là cấu hình khởi tạo cho token. Lượt hỏi vẫn bị giới hạn độc lập.
- Giảm hạn mức xuống dưới số đã dùng hoặc đang giữ thì hiển thị còn 0 và chặn yêu cầu mới. Không hủy yêu cầu đã nhận. Nâng hạn mức chỉ bổ sung phần chênh lệch. Khi hai Admin sửa cùng phiên bản, người lưu sau phải tải lại và xác nhận để tránh ghi đè.
- Cả giao diện và API quản trị chỉ cho phép Admin. Kiểm thử trực tiếp bằng tài khoản Kế toán phải nhận 403 và không làm thay đổi dữ liệu.

### Ví dụ nghiệm thu với dữ liệu thử

Đặt mức chung 20 lượt hỏi/ngày rồi tăng lên 30 trong cùng ngày. Không có lượt đang giữ. Các số dưới đây chỉ dùng để kiểm thử.

| Tài khoản | Cấu hình riêng | Đã hỏi | Còn trước khi tăng | Còn sau khi tăng |
|---|---|---:|---:|---:|
| A | Kế thừa tất cả | 8 | 12 | 22 |
| B | 50 lượt hỏi/ngày | 8 | 42 | 42 |
| C | Chỉ đặt riêng OCR | 8 | 12 | 22 |
| D | 0 lượt hỏi/ngày | 0 | 0 | 0 |

Tiếp tục giảm mức riêng của B xuống 5. B còn 0 lượt. Khôi phục mặc định cho B thì còn 22 lượt. Tải lại trang và đăng nhập ở thiết bị khác phải thấy cùng kết quả.

### API quản trị AI

- **Đã có** `GET` và `PUT /api/admin/ai/quotas/{userId}` cho mức riêng, `GET /api/admin/ai/usage` cho thống kê. Hai trường lượt hiện tại là `chatDailyLimit` và `ocrDailyLimit`. Gửi `null` để kế thừa, gửi 0 để chặn.
- **Dự kiến** `GET` và `PUT /api/admin/ai/quotas/defaults` cho mức chung. Bổ sung `chatDailyTokenLimit`, nguồn từng mức, giá trị hiệu lực, phiên bản cấu hình và số người chịu tác động khi xem trước. Khôi phục dùng API lưu mức riêng, gửi cả ba trường hạn mức là `null` và giữ nguyên `enabled`. Từ chối phiên bản cũ với 409. Lưu thay đổi và nhật ký thành công trong cùng giao dịch.

## Giao tiếp API

- ADM-001 dùng GET, POST /admin/users. POST nhận username, email tùy chọn, fullName, role, password. PUT /admin/users/{id} nhận fullName, email, role, active.
- ADM-003 dùng GET /admin/activity với page từ 0, size 1–100, userId, action, from, to tùy chọn.
- ADM-005 dùng GET, PUT /admin/settings với vatRate, packages gồm label và price, legalEntities gồm name, taxCode và address. GET /settings/vat trả số cho hai vai trò.

Các đường dẫn trên bắt đầu bằng /api. Phản hồi danh sách nhật ký có items, page, size, totalElements và totalPages. Lọc ngày dùng UTC+7 và gồm cả ngày đầu/cuối. GET /api/settings/vat cho người có phiên đọc mức mặc định, các API /api/admin yêu cầu ADMIN.
