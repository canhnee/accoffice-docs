# Thiết kế cơ sở dữ liệu (Database Design)

Tài liệu rà soát toàn bộ Flyway migrations hiện có (`V1–V6`), thiết kế ERD As-Is và To-Be, đồng thời đặc tả ràng buộc, chỉ mục, xử lý đồng thời và chiến lược mở rộng không gây overengineering.

## 1. Rà soát Flyway Migrations hiện có

| Migration | Trạng thái Git | Đối tượng tạo/sửa | Nhận xét kỹ thuật |
|---|---|---|---|
| `V1__init_core.sql` | Đã commit (`main`) | 9 bảng: `users`, `templates`, `files`, `articles`, `bhxh`, `mst_history`, `signing_links`, `system_settings`, `activity_log` | Thiếu toàn bộ `CHECK` constraint (`size >= 0`, `role IN (...)`, `status IN (...)`). Bảng `mst_history` và `signing_links` chưa có code sử dụng. |
| `V2__seed_settings.sql` | Đã commit (`main`) | Seed `default_vat_rate`, `vat_diff_packages` | Idempotent (`ON CONFLICT DO NOTHING`), an toàn. |
| `V3__accounts_and_sessions.sql` | Đã commit (`main`) | Thêm `users.email`, index `lower(username)`/`lower(email)`, bảng `auth_sessions`, `login_attempts`, seed `legal_entities` | `login_attempts` chưa có PK (chỉ có 3 index); chấp nhận được cho bảng append-only có dọn theo `ts`. |
| `V4__library_uploads.sql` | Đã commit (`main`) | Thêm `files.ready` + partial index `idx_files_pending`; bảng `library_cleanup` | Thiết kế outbox rất tốt. |
| `V5__signing_history.sql` | **Local untracked** | Bảng `signing_history(id, user_id, tool, filename, detail, mime, size, minio_key, created_at)` | Tự giữ `minio_key` riêng ngoài `files`; nên chuyển sang tham chiếu `file_id` nullable khi refactor nền tảng lưu trữ chung. |
| `V6__auth_refresh_tokens.sql` | **Local untracked** | Thêm `refresh_token_hash`, `refresh_expires_at` + partial unique index trên `auth_sessions` | Thiết kế tốt (lưu SHA-256 hash, hỗ trợ rotation). |

---

## 2. ERD hiện tại (As-Is)

Sơ đồ dưới đây phản ánh chính xác toàn bộ bảng vật lý đang có trong `V1–V4` (và đánh dấu phần `V5–V6` ở local):

```mermaid
erDiagram
    USERS ||--o{ AUTH_SESSIONS : "có phiên (V3 + V6 local)"
    USERS o|--o{ ACTIVITY_LOG : "thực hiện"
    USERS o|--o{ SYSTEM_SETTINGS : "cập nhật"
    USERS o|--o{ TEMPLATES : "tạo mẫu"
    USERS o|--o{ FILES : "created_by"
    USERS o|--o{ ARTICLES : "viết bài"
    USERS o|--o{ MST_HISTORY : "chưa dùng"
    USERS o|--o{ SIGNING_LINKS : "chưa dùng"
    USERS ||--o{ SIGNING_HISTORY : "local V5"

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
        varchar refresh_token_hash "local V6"
        timestamptz refresh_expires_at "local V6"
    }
    FILES {
        bigint id PK
        varchar section
        varchar prefix_path
        varchar name
        bigint size
        varchar minio_key UK
        boolean is_internal
        boolean ready "V4"
        bigint created_by FK
    }
    LIBRARY_CLEANUP {
        varchar object_key PK
        timestamptz remove_after
    }
    TEMPLATES {
        bigint id PK
        varchar name
        varchar category
        varchar minio_key UK
        jsonb fields_json
        bigint created_by FK
    }
    SIGNING_HISTORY {
        bigint id PK
        bigint user_id FK
        varchar tool
        varchar filename
        bigint size
        varchar minio_key "local V5"
    }
    ARTICLES {
        bigint id PK
        varchar title
        text body_markdown
        bigint created_by FK
        timestamptz updated_at
    }
    BHXH {
        bigint id PK
        varchar ma_tinh
        varchar ma_xa
        varchar ma_cq
    }
```

---

## 3. ERD đề xuất (To-Be)

Thiết kế mở rộng có chọn lọc để phục vụ nền tảng lưu trữ chung (`LIB`, `DOC`, `SIGN`, `INV`) và sẵn sàng cho `LIB-006..013`, `AI-002..003`:

```mermaid
erDiagram
    USERS ||--|| STORAGE_QUOTAS : "có hạn mức"
    USERS ||--o{ FOLDERS : "sở hữu (PERSONAL)"
    USERS ||--o{ FILES : "owner_id"
    FOLDERS ||--o{ FOLDERS : "parent_id"
    FOLDERS o|--o{ FILES : "folder_id"
    FILES ||--o{ FILE_VERSIONS : "các phiên bản"
    USERS ||--o{ UPLOAD_SESSIONS : "phiên tải lên"
    UPLOAD_SESSIONS o|--o| FILES : "target_file_id"
    FILES ||--o{ STORAGE_EVENTS : "lịch sử lưu trữ"
    FILES ||--o{ PUBLICATION_REQUESTS : "source_file_id"
    USERS ||--o{ TRANSFER_REQUESTS : "from/to user"
    TRANSFER_REQUESTS ||--o{ TRANSFER_ITEMS : "chi tiết từng tệp"
    FILES ||--o{ TRANSFER_ITEMS : "file_id"
    FILES o|--o| TEMPLATES : "file_id (tham chiếu)"
    FILES o|--o| SIGNING_LINKS : "file_id / signed_file_id"
    FILES o|--o| SIGNING_HISTORY : "file_id (opt-in)"

    STORAGE_QUOTAS {
        bigint user_id PK,FK
        bigint quota_bytes
        bigint used_bytes
        bigint reserved_bytes
        timestamptz updated_at
    }
    FOLDERS {
        bigint id PK
        varchar scope
        bigint owner_id FK
        bigint parent_id FK
        varchar name
        varchar path
        varchar status
    }
    FILES {
        bigint id PK
        varchar scope
        varchar section
        bigint owner_id FK
        bigint created_by FK
        bigint folder_id FK
        varchar prefix_path
        varchar name
        varchar mime
        bigint size
        varchar minio_key UK
        boolean is_internal
        boolean ready
        varchar status
        int current_version
        varchar source_module
        timestamptz expires_at
        timestamptz deleted_at
        timestamptz purge_after
    }
    FILE_VERSIONS {
        bigint id PK
        bigint file_id FK
        int version_no
        varchar minio_key
        bigint size
        varchar sha256
        bigint created_by FK
        timestamptz created_at
    }
    UPLOAD_SESSIONS {
        uuid id PK
        bigint user_id FK
        bigint target_file_id FK
        varchar staging_key
        bigint expected_size
        varchar idempotency_key
        varchar status
        timestamptz expires_at
    }
    STORAGE_EVENTS {
        bigint id PK
        bigint file_id FK
        bigint actor_id FK
        varchar event_type
        jsonb detail_json
        timestamptz created_at
    }
    PUBLICATION_REQUESTS {
        bigint id PK
        bigint source_file_id FK
        bigint source_version_id FK
        bigint target_file_id FK
        varchar target_section
        varchar target_prefix
        varchar status
        bigint requested_by FK
        bigint reviewed_by FK
    }
    TRANSFER_REQUESTS {
        bigint id PK
        bigint from_user_id FK
        bigint to_user_id FK
        bigint initiated_by FK
        varchar status
        text reason
    }
    TRANSFER_ITEMS {
        bigint id PK
        bigint transfer_id FK
        bigint file_id FK
        varchar status
        text error_message
    }
```

---

## 4. Đánh giá nhu cầu từng bảng (tránh Overengineering)

| Bảng | Kết luận | Giải thích nghiệp vụ & kỹ thuật |
|---|---|---|
| `files` (mở rộng) | **Bắt buộc** | Trung tâm dữ liệu dùng chung: thêm `scope`, `owner_id`, `folder_id`, `status`, `expires_at`, `deleted_at`, `purge_after`, `current_version`, `source_module`. |
| `folders` | **Cần (từ Phase 3)** | Bắt buộc để hỗ trợ **thư mục rỗng** và kiểm tra trùng tên/di chuyển cây theo `LIB-007`, `LIB-009`. Với kho chung `LIB-001` hiện tại có thể tiếp tục dùng `prefix_path` hoặc đồng bộ dần. |
| `storage_quotas` | **Cần (từ Phase 3)** | Bắt buộc cho `LIB-008`: lưu `quota_bytes`, `used_bytes`, `reserved_bytes` để khóa hàng nguyên tử `FOR UPDATE` thay vì `SUM(size)` toàn bảng mỗi lần upload. |
| `upload_sessions` | **Cần (từ Phase 3)** | Bắt buộc để tách vòng đời giữ chỗ (`reserved_bytes`), idempotency khi retry mất mạng (`LIB-011`) và hết hạn 24h (`LIB-007`). |
| `file_versions` | **Cần (từ Phase 4)** | Cần tối thiểu cho `LIB-012` (Admin duyệt đúng phiên bản đã gửi, phát hiện nguồn đổi giữa chừng) và `AI-003` (truy vết `version_id` đang lập chỉ mục). Không cần diff nhị phân phức tạp. |
| `storage_events` | **Nên tách gọn** | `activity_log` hiện tại hướng tới bảng Admin Audit chung (lọc theo user/action/ngày). `storage_events` đánh index theo `(file_id, created_at DESC)` phục vụ truy vết vòng đời từng tệp, bàn giao, hỗ trợ và đồng bộ AI mà không làm phình `activity_log`. |
| `publication_requests` | **Cần cho `LIB-012`** | Quản lý trạng thái `PENDING / APPROVED / REJECTED / CANCELLED`, giữ `source_version_id` và `target_file_id` độc lập. |
| `transfer_requests` + `transfer_items` | **Cần cho `LIB-013`** | Cần cho xem trước (preview) và xử lý/retry từng tệp khi bàn giao gặp lỗi một phần. |
| `business_document_refs` | **KHÔNG CẦN** | Tạo thêm bảng liên kết đa hình chung sẽ phức tạp hóa join và thiếu FK cứng ở PostgreSQL. Thay vào đó, chỉ cần thêm cột `file_id BIGINT REFERENCES files(id)` trực tiếp trên `templates`, `signing_links` và `signing_history`. |

---

## 5. Đặc tả chi tiết ràng buộc, Index & Xử lý đồng thời

### 5.1. Ràng buộc chính (Constraints)
- **Check constraints đề xuất cho các migration mới:**
  - `files`: `CHECK (size >= 0)`, `CHECK (scope IN ('SHARED', 'INTERNAL', 'PERSONAL'))`, `CHECK (status IN ('UPLOADING', 'READY', 'TEMPORARY', 'TRASH', 'PURGING', 'CANCELLED'))`.
  - `storage_quotas`: `CHECK (quota_bytes >= 0 AND used_bytes >= 0 AND reserved_bytes >= 0)`.
  - `upload_sessions`: `CHECK (expected_size >= 0)`, `CHECK (status IN ('RESERVED', 'COMPLETED', 'CANCELLED', 'EXPIRED'))`.
- **Unique constraints chống trùng tên trong cùng thư mục:**
  - Ở kho cá nhân (`scope = 'PERSONAL'`), tệp hoạt động (`status IN ('READY', 'TEMPORARY')`):
    `CREATE UNIQUE INDEX uq_personal_file_name ON files (owner_id, COALESCE(folder_id, 0), LOWER(name)) WHERE scope = 'PERSONAL' AND status IN ('READY', 'TEMPORARY');`
  - Ở bảng `upload_sessions`: `UNIQUE (user_id, idempotency_key) WHERE idempotency_key IS NOT NULL`.

### 5.2. Indexes hiệu năng
- `idx_files_shared_search ON files (section, is_internal, prefix_path, name) WHERE ready = TRUE AND scope IN ('SHARED', 'INTERNAL')`
- `idx_files_personal_browse ON files (owner_id, status, folder_id, name) WHERE scope = 'PERSONAL'`
- `idx_files_retention ON files (status, purge_after, expires_at) WHERE status IN ('TEMPORARY', 'TRASH', 'PURGING')`
- `idx_upload_sessions_expiry ON upload_sessions (status, expires_at) WHERE status = 'RESERVED'`
- `idx_articles_updated ON articles (updated_at DESC, id DESC)` (phục vụ `/api/articles/search`)

### 5.3. Transaction Boundary, Concurrency & Chính sách xóa
- **Concurrency trên Quota:** Mọi thao tác giữ chỗ (`POST /uploads`), hoàn tất (`complete`), hủy (`cancel`), xóa (`purging`) đều khóa hàng `SELECT ... FROM storage_quotas WHERE user_id = ? FOR UPDATE`.
- **Concurrency trên Công bố & Dọn dẹp:**
  - Duyệt công bố (`LIB-012`) khóa hàng `files` nguồn (`FOR UPDATE`) để xác minh `status = 'READY'` và `current_version == source_version_no` trước khi copy.
  - Dọn tệp tạm chủ động (`LIB-010`) dùng `confirmation_token` chứa hash danh sách `(file_id, current_version)` — nếu danh sách hoặc version thay đổi trả `409 Conflict`.
- **Chính sách xóa dữ liệu:**
  - Không xóa cứng tức thì khi người dùng bấm xóa: chuyển `status = 'TRASH'` (30 ngày) hoặc `status = 'PURGING'` (hết hạn tạm / xóa vĩnh viễn).
  - Chỉ giải phóng `used_bytes` sau khi `MinioStorageService.deleteObject` thành công; xóa hàng `files` (hoặc giữ log sự kiện `storage_events` tách biệt nếu cần audit dài hạn — khi đó FK `storage_events.file_id` dùng `ON DELETE SET NULL` để không mất lịch sử audit).
