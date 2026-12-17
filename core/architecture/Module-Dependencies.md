# Phụ thuộc giữa các module (Module Dependencies)

Tài liệu phân tích sự phụ thuộc giữa các package backend (`com.accoffice.*`) và các feature frontend (`src/features/*`) ở trạng thái hiện tại (As-Is) và mục tiêu (To-Be).

## 1. Đánh giá phụ thuộc hiện tại (As-Is)

Qua rà soát mã nguồn `source/accoffice-backend` (`main` + local):

| Module | Phụ thuộc hiện tại | Vấn đề kiến trúc |
|---|---|---|
| `auth` | `common.security`, `common.config`, `common.event`, `users` / `auth_sessions` / `login_attempts` | Sạch, không phụ thuộc ngược vào module nghiệp vụ. |
| `admin` | `auth` (revoke session khi khóa/đổi quyền user), `common.*` | Hợp lý. `ActivityEventListener` nhận `ActivityEvent` qua Spring `ApplicationEventPublisher` nên tách lỏng được việc ghi log. |
| `tax` | `common.*`, `system_settings` (đọc qua `JdbcClient` trong `TaxLookupController`) | Đọc cấu hình trực tiếp bằng SQL thô thay vì qua service chung; chấp nhận được ở quy mô hiện tại nhưng nên tách `SettingsReadService` khi mở rộng. |
| `library` | `common.storage.MinioStorageService`, `common.event`, `db` (`library_cleanup`) | Chưa tách lớp lõi `storage` riêng; `FileService` đang vừa làm nghiệp vụ kho công ty (`section`, `BankDirectory`), vừa làm hạ tầng staging/cleanup MinIO. |
| `document` | `common.storage.MinioStorageService`, `JdbcClient` đọc `system_settings` | **Vi phạm đóng gói:** `TemplateController` tự gọi thẳng `MinioStorageService.putDocument` (không qua staging/outbox cleanup) và đọc thẳng bảng `system_settings`. |
| `signing` *(local)* | `common.storage.MinioStorageService`, bảng riêng `signing_history` | **Trùng lặp lưu trữ:** `SigningHistoryController` (local) tự quản lý `minio_key` riêng, tự gọi `putBytes`/`deleteObject` trực tiếp, bỏ qua outbox cleanup và không liên thông với nền tảng `LIB-006..013`. |
| `einvoice` | Chưa có phụ thuộc ngoài `common.response` | Đang là stub `/api/einvoice/tk01`. |

## 2. Module Dependency Diagram

Sơ đồ mục tiêu (To-Be) ép buộc phụ thuộc một chiều từ tầng nghiệp vụ xuống tầng nền tảng `storage` và `common`, **cấm phụ thuộc vòng**:

```mermaid
flowchart TD
    AUTH["auth (Đăng nhập, Session, Token)"] --> COMMON["common (Security, Exception, Events, Pagination)"]
    ADM["admin (Users, ActivityLog, Settings)"] --> AUTH
    ADM --> COMMON

    TAX["tax (VAT, MST, BHXH)"] --> ADM
    TAX --> COMMON

    STORAGE["storage (Nền tảng lưu trữ lõi: Files, Folders, Quotas, Versions, Outbox Cleanup, MinIO Adapter)"] --> ADM
    STORAGE --> COMMON

    LIB["library (Kho chung, Kho nội bộ, Tệp của tôi, Hướng dẫn Markdown)"] --> STORAGE
    DOC["document (Templates Word, Hợp đồng)"] --> STORAGE
    DOC --> TAX
    SIGN["signing (Ký số, Signing Links, Lịch sử thao tác)"] --> STORAGE
    INV["einvoice (Hóa đơn điện tử MS-Invoice)"] --> STORAGE

    AI["ai (RAG Orchestrator — Tương lai)"] --> STORAGE
    AI --> LIB
    AI --> TAX
    AI --> COMMON
```

## 3. Quy tắc ranh giới module (Architecture Guardrails)

1. **Một cửa vào MinIO duy nhất:** Chỉ module `storage` (cụ thể là `MinioStorageService` nằm trong phạm vi quản lý của `storage`) được phép tạo/đọc/xóa object vật lý trên MinIO. Các module `library`, `document`, `signing`, `einvoice`, `ai` **không** tự gọi `MinioClient` hay tự sinh `minio_key` tùy ý.
2. **Tách `business record` khỏi `physical file`:**
   - `templates`, `signing_links`, `signing_history` (nếu giữ), `einvoice_jobs` chỉ lưu nghiệp vụ của riêng mình và tham chiếu `file_id` (nullable `BIGINT FK -> files(id)`) khi có tệp gắn kèm.
   - Mọi thao tác đọc/tải/xóa/kiểm tra quyền tệp vật lý đều đi qua `StorageAccessService` của `storage`.
3. **Chống phụ thuộc vòng (`A -> B -> A`):**
   - `library`, `document`, `signing`, `einvoice` **không** gọi chéo lẫn nhau ở tầng Service. Nếu `document` cần chuyển bản xem trước sang `signing` (luồng `SIGN-002`) hoặc lưu sang *Tệp của tôi* (`LIB-011`), luồng điều phối đi qua `storage` (lưu tệp với `source_module = 'DOC'`) và trả về `fileId` để `signing` nhận `fileId` đó.
   - `admin` chỉ lắng nghe `ActivityEvent` (qua Spring Event) từ các module khác thay vì phụ thuộc ngược vào `library`/`document`/`signing`.
4. **Quy ước Frontend (`src/features/*`):**
   - Không import chéo component nội bộ giữa các feature (`features/signing` không import component của `features/documents` và ngược lại).
   - Các tiện ích dùng chung như `MoneyInput`, `httpClient` (`authFetch`, `apiFetch`), `formatVnd`, `foldVietnamese`, `renderWordPreview` nằm ở `src/shared/` hoặc `src/engines/`.
