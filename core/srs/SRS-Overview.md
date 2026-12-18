# AccOffice · Đặc tả MVP cho kế toán nội bộ

Bản làm việc ngày 16/12/2026, dùng để triển khai và đối chiếu khi nghiệm thu. [Phạm vi Core](../requirements/MVP-Scope.md) xác định **38 chức năng trong 8 nhóm**. [Danh mục MVP](../requirements/Feature-Catalog.csv) liệt kê từng mã. [Đặc tả khảo sát](../../archive/research/AccOffice_Master_Specification.md) và [danh mục gốc](../../archive/research/AccOffice_Feature_Catalog.csv) vẫn giữ 64 mã để truy vết. Khi có khác biệt, áp dụng bản Core. Chưa có biên bản nghiệm thu.

## Tiến độ phần mở rộng AI

AI-001, AI-002 và AI-003 là phạm vi mở rộng tách biệt, không làm thay đổi số lượng hoặc trạng thái MVP 38 chức năng. Theo dõi thiết kế, code, kiểm thử và nghiệm thu tại [SRS-AI](SRS-AI.md), [kiến trúc AI Core](../architecture/AI-Core-Architecture.md) và [kịch bản AI](../testing/Acceptance-AI.md). Build frontend đã chạy; kiểm thử tích hợp backend và nghiệm thu người dùng chưa hoàn tất.

## Cách đọc bộ SRS

Mỗi module có bảng Mã, Đặc tả và Điều kiện nghiệm thu. Đặc tả giải thích công việc của người dùng, dữ liệu cần nhập, cách xử lý và kết quả. Phần API được đặt riêng để lập trình viên đối chiếu khi tích hợp. Hiện trạng triển khai và những điểm cần làm rõ được ghi riêng trong từng file, việc có tài liệu chưa xác nhận chức năng đã được làm hoặc được người dùng check.

## Phạm vi và thứ tự

| Đợt | Đặc tả | Số chức năng | Kết quả mong đợi |
|---|---|---:|---|
| 1 | [AUTH](SRS-AUTH.md), [DASH](SRS-DASH.md), [ADM](SRS-ADM.md) | 10 | Vào hệ thống, tìm công cụ, phân quyền, quản lý cấu hình và đối chiếu nhật ký |
| 2 | [TAX](SRS-TAX.md) · Công cụ tính thuế và tra cứu | 6 | Tính thuế, tra MST và BHXH, nhập CSV |
| 3 | [LIB](SRS-LIB.md) · Kho tệp, biểu mẫu và bài hướng dẫn | 5 | Quản lý tệp lớn trên MinIO, biểu mẫu ngân hàng, nội dung nội bộ và bài viết |
| 4 | [DOC](SRS-DOC.md) · Tạo phiếu và hợp đồng từ Word | 6 | Nhận diện vị trí điền Word, điền tay hoặc tra MST, lập hợp đồng, in và xuất |
| 5 | [SIGN](SRS-SIGN.md) · Ký số và xử lý PDF | 7 | Ký trực tiếp, tạo liên kết ký, xử lý PDF tại trình duyệt |
| 6 | [INV](SRS-INV.md) · Tiện ích hóa đơn điện tử | 4 | Tra TK01-MS, khởi tạo mẫu, tải PDF/XML, xem báo giá và mẫu |

Ngoài MVP có CRM, gia hạn, công nợ, MISA, lịch sử phiếu theo khách hàng, phê duyệt đa cấp, báo cáo quản trị, 2FA và phân quyền bốn vai trò. OCR và trợ lý AI để sau. [Đề xuất chatbot và RAG](SRS-AI.md) mô tả AI-002 và AI-003 ngoài phạm vi 38 chức năng. Cần xác nhận nhà cung cấp ký số, API MS-Invoice và danh mục tài liệu mật trước các đợt liên quan.

## Phần mở rộng sau MVP

[Tệp của tôi](SRS-LIB-Personal.md) đặc tả LIB-006 đến LIB-013, gồm kho cá nhân, hạn mức, dọn tệp, lưu kết quả, công bố và bàn giao. Xem [ca nghiệm thu riêng](../testing/Acceptance-Personal.md). Các đường nối dưới đây là hướng tích hợp dự kiến.

~~~mermaid
flowchart LR
    U[Người đăng nhập] --> C[Kho chung]
    U --> P[Tệp của tôi]
    A[Admin] --> I[Kho nội bộ]
    A --> Q[Hạn mức và bàn giao]
    D[DOC, SIGN, INV] -->|Chọn lưu| P
    P -->|Gửi duyệt| R{Admin đồng ý?}
    R -->|Có| C
    P -.->|Nguồn được chọn khi bật AI cá nhân| AI[AI-003]
~~~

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
    W --> T(Đọc thuế suất mặc định)
```

Hai vai trò dùng chung các công cụ kế toán. Chỉ ADMIN vào /admin và /api/admin/**. Kiểm tra quyền tại API kể cả khi truy cập bằng URL trực tiếp. Trang chủ không tính chỉ số CRM hay công nợ. Các trang nghiệp vụ chưa tích hợp chỉ là điểm điều hướng.

## Kiến trúc và dữ liệu

Dùng React 19, TypeScript, Vite, Spring Boot 3 và Java 17 theo mã nguồn hiện tại. PostgreSQL 16 lưu dữ liệu, Flyway chạy migration theo thứ tự. MinIO đang phục vụ phần API tệp cơ bản. Giao diện kho và các nghiệp vụ tệp đầy đủ sẽ triển khai tiếp theo.

```mermaid
flowchart LR
    Browser[React SPA] -->|JSON qua /api| Server[Spring Boot]
    Server --> Auth[AUTH]
    Server --> Admin[ADM]
    Auth --> DB[(PostgreSQL)]
    Admin --> DB
    Browser --> Local[Ghim và lịch sử theo tài khoản]
    Server -.->|Cấp URL cho LIB| Files[(MinIO)]
    Browser -.->|Truyền tệp| Files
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

## Quy ước kiểm thử chung

- Mọi đường dẫn API đã có trong các đặc tả đều bắt đầu bằng /api. Dữ liệu thành công có ok=true và data nếu có. Lỗi nghiệp vụ có ok=false, code, message. UI xử lý cả phản hồi chỉ có mã HTTP.
- Dùng Bearer JWT, 401 khi hết phiên, 403 khi thiếu quyền, 400 nếu dữ liệu sai, 409 khi trùng thông tin và 429 khi vượt ngưỡng. Không ghi mật khẩu hay JWT vào nhật ký.
- Trình bày thời gian theo giờ Việt Nam, tiền theo đồng nguyên. Kiểm thử bàn phím và màn hình 375px, 1280px. Có thông báo lỗi và cách thử lại.
- [Các ca nghiệm thu](../testing/Acceptance.md) và các giả định ghi trong từng SRS là cơ sở để kế toán xem xét. Việc có tài liệu hoặc giao diện chưa xác nhận chức năng đã nghiệm thu.
