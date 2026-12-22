# AccOffice · Đặc tả MVP cho kế toán nội bộ

Xem [hướng dẫn theo công việc](../../README.md) hoặc tra từng mã trong [danh mục 38 chức năng](../requirements/Feature-Catalog.csv). [Phạm vi MVP](../requirements/MVP-Scope.md) tách các chức năng chờ đối tác và hai nhóm mở rộng.

## Các nhóm nghiệp vụ

| Nhóm | Đặc tả | Số chức năng | Kết quả mong đợi |
|---|---|---:|---|
| 1 | [AUTH](SRS-AUTH.md), [DASH](SRS-DASH.md), [ADM](SRS-ADM.md) | 10 | Vào hệ thống, tìm công cụ, phân quyền, quản lý cấu hình và đối chiếu nhật ký |
| 2 | [TAX](SRS-TAX.md) · Công cụ tính thuế và tra cứu | 6 | Tính thuế, tra MST và BHXH, nhập CSV |
| 3 | [LIB](SRS-LIB.md) · Kho tệp, biểu mẫu và bài hướng dẫn | 5 | Quản lý tệp lớn trên MinIO, biểu mẫu ngân hàng, nội dung nội bộ và bài viết |
| 4 | [DOC](SRS-DOC.md) · Tạo phiếu và hợp đồng từ Word | 6 | Nhận diện vị trí điền Word, điền tay hoặc tra MST, lập hợp đồng, in và xuất |
| 5 | [SIGN](SRS-SIGN.md) · Ký số và xử lý PDF | 7 | Xử lý PDF tại trình duyệt. Hai hình thức ký số đang chờ tích hợp |
| 6 | [INV](SRS-INV.md) · Tiện ích hóa đơn điện tử | 4 | Xem báo giá và mẫu. Ba chức năng kết nối hóa đơn đang chờ tích hợp |

## Công việc liên quan nhiều nhóm

```mermaid
flowchart TD
    A[Chọn mẫu phiếu hoặc hợp đồng] --> B{Nguồn thông tin}
    B --> C[Nhập tay]
    B --> D[Tra MST doanh nghiệp]
    B --> E[Đồng ý đọc giấy tờ bằng OCR]
    C --> F[Soát tên, MST, địa chỉ và số tiền]
    D --> F
    Chat[Chuyển trường OCR từ chat] --> A
    E --> Check[Đối chiếu và chọn ô còn trống]
    B -->|Dùng dữ liệu từ chat| Check
    Check --> F
    F --> G[Lưu nháp trong Tệp của tôi]
    G --> F
    F --> Preview[Xem trước]
    Preview --> H[Xuất DOCX hoặc in]
    Preview --> I[Lưu DOCX vào Tệp của tôi nếu cần]
```

- [Tệp của tôi](SRS-LIB-Personal.md) dùng cho bản nháp và tệp riêng. Muốn đưa bản sao vào kho chung, chủ tệp gửi đề nghị để Admin duyệt. [Kiểm tra quyền và bàn giao](../testing/Acceptance-Personal.md).
- [Trợ lý AI](SRS-AI.md) hỗ trợ đọc giấy tờ, tra cứu và xuất danh sách doanh nghiệp. Đếm tệp cá nhân không cấp quyền đọc nội dung tệp. [Kiểm tra trợ lý](../testing/Acceptance-AI.md).

## Tác nhân và quyền

```mermaid
flowchart LR
    G[Khách] --> L(Đăng nhập)
    U[Kế toán · USER] --> W(Trang chủ và tìm công cụ)
    A[Quản trị · ADMIN] --> W
    U --> P(Đổi mật khẩu và đăng xuất)
    A --> P
    A --> M(Quản lý người dùng)
    A --> J(Đọc nhật ký)
    A --> S(Sửa cấu hình)
    A --> Q(Quản lý hạn mức kho và AI)
    A --> K(Duyệt công bố, bàn giao và quản lý nguồn AI)
    W --> T(Đọc thuế suất mặc định)
    W --> L1(Tệp của tôi)
    W --> AI1(Trợ lý theo quyền)
```

Kế toán và Admin đều dùng công cụ nghiệp vụ. Admin quản lý tài khoản, hạn mức, dữ liệu dùng chung và nguồn tra cứu. Quyền quản trị không tự cấp quyền đọc toàn bộ kho cá nhân.

## Kiến trúc và dữ liệu

<details>
<summary>Sơ đồ kỹ thuật cho nhóm triển khai</summary>

Sơ đồ luồng thể hiện các đường xử lý chính. Sơ đồ dữ liệu chỉ minh họa một số bảng nền. Xem [thiết kế dữ liệu](../architecture/Database-Design.md) và [kiến trúc lưu trữ](../architecture/Storage-Architecture.md) để tra cứu thêm.

```mermaid
flowchart LR
    Browser[React SPA] -->|JSON qua /api| Server[Spring Boot]
    Server --> Auth[AUTH]
    Server --> Admin[ADM]
    Auth --> DB[(PostgreSQL)]
    Admin --> DB
    Browser --> Local[Ghim và lịch sử theo tài khoản]
    Server --> Storage[Kho chung và kho cá nhân]
    Storage --> DB
    Storage --> Files[(MinIO)]
    Browser -->|Tải lên qua URL được cấp| Files
    Server --> AI[Trợ lý và OCR]
    AI -->|Tra nguồn theo quyền| DB
    AI -->|Khi tác vụ cần| Gateway[Dịch vụ AI]
    Browser --> Reader[Phân tích tệp tại máy]
```

```mermaid
erDiagram
    USERS ||--o{ AUTH_SESSIONS : owns
    USERS o|--o{ ACTIVITY_LOG : performs
    USERS o|--o{ SYSTEM_SETTINGS : updates
    USERS o|--o{ TEMPLATES : creates
    USERS o|--o{ FILES : uploads
    USERS o|--o{ ARTICLES : authors
    USERS o|--o{ MST_HISTORY : searches
    USERS o|--o{ SIGNING_LINKS : issues
    USERS {
        bigint id PK
        varchar username UK
        varchar email UK
        varchar role
        boolean active
    }
    AUTH_SESSIONS {
        uuid id PK
        bigint user_id FK
        timestamptz expires_at
    }
    LOGIN_ATTEMPTS {
        varchar login_key
        varchar ip
        timestamptz ts
    }
    BHXH {
        bigint id PK
        varchar ma_cq
    }
```

Sơ đồ chỉ ghi các cột chính. V3 thêm email tùy chọn và hai bảng cho phiên và lần đăng nhập sai. Tra cứu BHXH độc lập. Lần sai có thể thuộc tài khoản chưa tồn tại nên không có khóa ngoại tới users.

</details>

## Quy ước kiểm thử chung

- Mọi đường dẫn API đã có trong các đặc tả đều bắt đầu bằng /api. Dữ liệu thành công có ok=true và data nếu có. Lỗi nghiệp vụ có ok=false, code, message. UI xử lý cả phản hồi chỉ có mã HTTP.
- Dùng Bearer JWT, 401 khi hết phiên, 403 khi thiếu quyền, 400 nếu dữ liệu sai, 409 khi trùng thông tin và 429 khi vượt ngưỡng. Không ghi mật khẩu hay JWT vào nhật ký.
- Trình bày thời gian theo giờ Việt Nam, tiền theo đồng nguyên. Kiểm thử bàn phím và màn hình 375px, 1280px. Có thông báo lỗi và cách thử lại.
- [Các ca nghiệm thu](../testing/Acceptance.md) và các giả định ghi trong từng SRS là cơ sở để kế toán xem xét. Việc có tài liệu hoặc giao diện chưa xác nhận chức năng đã nghiệm thu.
