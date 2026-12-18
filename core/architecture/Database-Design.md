# Thiết kế cơ sở dữ liệu (Database Design)

## Bổ sung AI Core — Flyway V11 đến V13

`V11__ai_core.sql` tạo các bảng hội thoại, tin nhắn, nguồn kiến thức, chunks, jobs, usage, quota và feedback. `V12__ai_knowledge_full_text.sql` thêm cột `tsvector` và GIN index. `V13__ai_pgvector.sql` bật extension `vector`, thêm `embedding_vector` kiểu không cố định dimension và backfill từ JSONB; JSONB vẫn được giữ làm bản tương thích. `V14` giữ citation khi chunk bị xóa. `V15__ai_rag_provenance_tombstone.sql` thêm cờ bất biến `knowledge_dependent`/`knowledge_invalidated`, đổi FK citation → source sang `ON DELETE SET NULL` và đánh dấu message khi source bị thu hồi/xóa. Chỉ các chunk cùng model và dimension với query mới tham gia cosine distance search; hybrid RRF kết hợp vector và full-text. Không tạo approximate index trước khi có benchmark. V13 yêu cầu PostgreSQL có pgvector; server không có extension phải dừng trước V13 và dùng profile keyword-only đã kiểm thử riêng, không chạy V13 rồi mới trông chờ V15 sửa được. Xem [AI-Core-Architecture](AI-Core-Architecture.md) để biết luồng index và fallback.

Tài liệu rà soát toàn bộ Flyway migrations hiện có (`V1–V6`), thiết kế ERD As-Is và To-Be, đồng thời đặc tả ràng buộc, chỉ mục, xử lý đồng thời và chiến lược mở rộng không gây overengineering.

## 1. Rà soát Flyway Migrations hiện có

| Migration | Trạng thái Git | Đối tượng tạo/sửa | Nhận xét kỹ thuật |
|---|---|---|---|
| `V1__init_core.sql` | Đã commit (`main`) | 9 bảng: `users`, `templates`, `files`, `articles`, `bhxh`, `mst_history`, `signing_links`, `system_settings`, `activity_log` | Thiếu toàn bộ `CHECK` constraint (`size >= 0`, `role IN (...)`, `status IN (...)`). Bảng `mst_history` và `signing_links` chưa có code sử dụng. |
| `V2__seed_settings.sql` | Đã commit (`main`) | Seed `default_vat_rate`, `vat_diff_packages` | Idempotent (`ON CONFLICT DO NOTHING`), an toàn. |
| `V3__accounts_and_sessions.sql` | Đã commit (`main`) | Thêm `users.email`, index `lower(username)`/`lower(email)`, bảng `auth_sessions`, `login_attempts`, seed `legal_entities` | `login_attempts` chưa có PK (chỉ có 3 index); chấp nhận được cho bảng append-only có dọn theo `ts`. |
| `V4__library_uploads.sql` | Đã commit (`main`) | Thêm `files.ready` + partial index `idx_files_pending`; bảng `library_cleanup` | Thiết kế outbox rất tốt. |
| `V5__signing_history.sql` | **Local untracked (đã chạy trên DB local: `success = t`)** | Bảng `signing_history(id, user_id, tool, filename, detail, mime, size, minio_key, created_at)` | Tự giữ `minio_key` riêng ngoài `files`; giữ nguyên file/checksum đã chạy, bổ sung `file_id` ở `V7`. |
| `V6__auth_refresh_tokens.sql` | **Local untracked (đã chạy trên DB local: `success = t`)** | Thêm `refresh_token_hash`, `refresh_expires_at` + partial unique index trên `auth_sessions` | Thiết kế tốt (lưu SHA-256 hash, hỗ trợ rotation); commit nguyên trạng ở Giai đoạn 0. |

---

## 2. ERD hiện tại (As-Is)

Sơ đồ dưới đây phản ánh chính xác toàn bộ bảng vật lý đang có trong `V1–V4` (và đánh dấu phần `V5–V6` ở local):

```mermaid
erDiagram
    USERS ||--o{ AUTH_SESSIONS : "có phiên (V3 + V6 local)"
    USERS ||--o{ LOGIN_ATTEMPTS : "chống dò mật khẩu (V3, khóa theo key)"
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
    LOGIN_ATTEMPTS {
        varchar key "V3: user:<name> hoặc ip:<addr>"
        timestamptz ts "append-only, 3 index, không PK"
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
    UPLOAD_SESSIONS o|--o| FILES : "active_file_id / completed_file_id"
    FILES ||--o{ STORAGE_EVENTS : "lịch sử lưu trữ"
    FILE_VERSIONS o|--o{ PUBLICATION_REQUESTS : "(source_version_id, source_file_id) MATCH FULL"
    FILES o|--o{ PUBLICATION_REQUESTS : "target_file_id"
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
        bigint active_file_id FK "chỉ có khi RESERVED"
        bigint completed_file_id FK "biên nhận bất biến"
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
        varchar source_file_name "snapshot audit"
        int source_version_no "snapshot audit"
        bigint source_size "snapshot audit"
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
        varchar file_name "snapshot audit"
        bigint file_size "snapshot audit"
        varchar relative_path "snapshot audit"
        varchar status
        text error_message
    }
```

---

## 4. Đánh giá nhu cầu từng bảng (tránh Overengineering)

| Bảng | Kết luận | Giải thích nghiệp vụ & kỹ thuật |
|---|---|---|
| `files` (mở rộng) | **Bắt buộc (`V7`/`V8`)** | Trung tâm dữ liệu dùng chung: thêm `scope`, `owner_id`, `folder_id`, `status`, `expires_at`, `deleted_at`, `purge_after`, `current_version`, `source_module`. |
| `folders` | **Cần (`V8`)** | Bắt buộc để hỗ trợ **thư mục rỗng** và kiểm tra trùng tên/di chuyển cây theo `LIB-007`, `LIB-009`. Với kho chung `LIB-001` hiện tại có thể tiếp tục dùng `prefix_path` hoặc đồng bộ dần. |
| `storage_quotas` | **Cần (`V8`)** | Bắt buộc cho `LIB-008`: lưu `quota_bytes`, `used_bytes`, `reserved_bytes` để khóa hàng nguyên tử `FOR UPDATE` thay vì `SUM(size)` toàn bảng mỗi lần upload. |
| `upload_sessions` | **Cần (`V8`)** | Bắt buộc để tách vòng đời giữ chỗ (`reserved_bytes`), idempotency khi retry mất mạng (`LIB-011`) và hết hạn 24h (`LIB-007`). |
| `file_versions` | **Cần ngay từ `V8`** | Bắt buộc có từ khi mở upload kho cá nhân (`V8`) để mọi lượt `complete` đều ghi `version_no = 1`, tránh thiếu version cho `TEMPORARY`/`TRASH` khi khôi phục, phục vụ `LIB-012` (duyệt đúng `source_version_id`) và `AI-003`. Không cần diff nhị phân phức tạp. |
| `storage_events` | **Nên tách gọn (`V8`)** | `activity_log` hiện tại hướng tới bảng Admin Audit chung (lọc theo user/action/ngày). `storage_events` đánh index theo `(file_id, created_at DESC)` phục vụ truy vết vòng đời từng tệp (kể cả sự kiện kết thúc `PURGED`), bàn giao, hỗ trợ và đồng bộ AI mà không làm phình `activity_log`. |
| `publication_requests` | **Cần cho `LIB-012` (`V9`)** | Quản lý trạng thái `PENDING / APPROVED / REJECTED / CANCELLED`, luôn tham chiếu `source_version_id` (`REFERENCES file_versions(id)`) và `target_file_id` độc lập. |
| `transfer_requests` + `transfer_items` | **Cần cho `LIB-013` (`V9`)** | Cần cho xem trước (preview) và xử lý/retry từng tệp khi bàn giao gặp lỗi một phần. |
| `business_document_refs` | **KHÔNG CẦN** | Tạo thêm bảng liên kết đa hình chung sẽ phức tạp hóa join và thiếu FK cứng ở PostgreSQL. Thay vào đó, chỉ cần thêm cột `file_id BIGINT REFERENCES files(id) ON DELETE SET NULL` trực tiếp trên `templates`, `signing_links` và `signing_history`. |

---

## 5. Đặc tả chi tiết ràng buộc, Index & Xử lý đồng thời

### 5.1. Ràng buộc chính (Constraints) & Toàn vẹn sở hữu
- **Bất biến Ownership & Scope (`files` và `folders`):**
  - `files`:
    - `CHECK (size >= 0)`
    - `CHECK (current_version >= 1)`
    - `CHECK (scope IN ('SHARED', 'INTERNAL', 'PERSONAL'))`
    - `CHECK ((scope = 'PERSONAL' AND owner_id IS NOT NULL) OR (scope IN ('SHARED', 'INTERNAL') AND owner_id IS NULL))`
    - `CHECK (status IN ('UPLOADING', 'READY', 'TEMPORARY', 'TRASH', 'PURGING', 'CANCELLED'))` *(Lưu ý: `PURGED` không phải giá trị lưu trong `files.status`; sau khi xóa MinIO xong, hàng `files` bị xóa hoặc kết thúc và ghi sự kiện `PURGED` vào `storage_events` — khớp với nút kết thúc `[*]` trên State Diagram).*
  - `folders`:
    - `CHECK (scope IN ('SHARED', 'INTERNAL', 'PERSONAL'))`
    - `CHECK ((scope = 'PERSONAL' AND owner_id IS NOT NULL) OR (scope IN ('SHARED', 'INTERNAL') AND owner_id IS NULL))`
    - `CHECK (parent_id IS NULL OR parent_id <> id)`
- **Toàn vẹn cùng chủ sở hữu (Same-Owner Integrity) giữa `folders`, `files`, `upload_sessions`:**
  - Trên `folders`: tạo composite unique `UNIQUE (id, owner_id)` và composite FK `(parent_id, owner_id) REFERENCES folders(id, owner_id)` (bảo đảm thư mục con không thể trỏ sang thư mục cha của người khác). Chống vòng lặp cây bằng kiểm tra `path` + CTE đệ quy trong service khi `PATCH /api/me/folders/{id}`.
  - Trên `files`: tạo composite unique `UNIQUE (id, owner_id)` và composite FK `(folder_id, owner_id) REFERENCES folders(id, owner_id)` (khi `folder_id IS NOT NULL`, tệp cá nhân chỉ có thể nằm trong thư mục của chính `owner_id`).
  - Trên `upload_sessions` **(tách kiểm tra tải dở khỏi biên nhận lịch sử để không chặn bàn giao — `P1-01`)**:
    - `active_file_id BIGINT` với `CHECK ((status = 'RESERVED' AND active_file_id IS NOT NULL) OR (status <> 'RESERVED' AND active_file_id IS NULL))` và composite FK `(active_file_id, user_id) REFERENCES files(id, owner_id)` — bảo đảm khi đang `RESERVED` phiên tải chỉ được gắn vào tệp thuộc chính `user_id`; khi `complete`/`cancel`/`expire` phải đặt `active_file_id = NULL`.
    - `completed_file_id BIGINT REFERENCES files(id) ON DELETE SET NULL` — giữ biên nhận bất biến về `user_id` người tải gốc mà không gắn ràng buộc với `files.owner_id`, nên sau khi hoàn tất upload vẫn bàn giao đổi `owner_id` sang tài khoản khác bình thường.
    - `CHECK (expected_size >= 0)`, `CHECK (expires_at > created_at)`, `CHECK (status IN ('RESERVED', 'COMPLETED', 'CANCELLED', 'EXPIRED'))`.
- **Phiên bản, Công bố, Bàn giao & Hạn mức (`P1-02`, `P1-03`):**
  - `file_versions`: `UNIQUE (file_id, version_no)`, **`UNIQUE (id, file_id)`**, `CHECK (version_no >= 1)`, `CHECK (size >= 0)`, FK `file_id REFERENCES files(id) ON DELETE CASCADE`.
  - `publication_requests` **(Phương án B — dùng duy nhất composite FK `MATCH FULL`, bỏ FK đơn trên `source_file_id`)**:
    - `source_file_id BIGINT` *(nullable, KHÔNG đặt FK đơn `REFERENCES files(id)` để tránh `ON DELETE SET NULL` xóa `source_file_id` trước khi composite FK xử lý `source_version_id`)*, `source_version_id BIGINT`, `target_file_id BIGINT REFERENCES files(id) ON DELETE SET NULL`, kèm các cột snapshot bất biến (`source_file_name`, `source_version_no`, `source_size`).
    - Duy nhất một composite FK: **`FOREIGN KEY (source_version_id, source_file_id) REFERENCES file_versions(id, file_id) MATCH FULL ON DELETE SET NULL`** — bảo đảm ở cấp DB: (1) mọi cặp đều phải khớp đúng `file_versions(id, file_id)`, (2) từ chối cặp chỉ có một ID (`(fileId, NULL)` hoặc `(NULL, versionId)`), và (3) khi purge `files` → `file_versions` cascade → tự động đặt **cả hai** `source_file_id` và `source_version_id` về `NULL`.
    - `CHECK (status <> 'PENDING' OR (source_file_id IS NOT NULL AND source_version_id IS NOT NULL))` (chặn xóa `files`/`file_versions` khi yêu cầu đang `PENDING`, nhưng cho phép purge sau khi đã `APPROVED`/`REJECTED`/`CANCELLED` mà vẫn giữ snapshot audit).
  - `transfer_items`: `file_id BIGINT REFERENCES files(id) ON DELETE SET NULL`, kèm snapshot (`file_name`, `file_size`, `relative_path`), và `CHECK (status NOT IN ('PENDING', 'IN_PROGRESS') OR file_id IS NOT NULL)` (chặn purge khi bàn giao đang mở, nhưng cho phép purge sau khi đã `TRANSFERRED`/`FAILED`).
  - `storage_quotas`: `CHECK (quota_bytes >= 0 AND used_bytes >= 0 AND reserved_bytes >= 0)`.
- **Unique partial indexes chống trùng tên & idempotency (cú pháp chuẩn PostgreSQL):**
  - Ở kho cá nhân (`scope = 'PERSONAL'`), tệp hoạt động (`status IN ('READY', 'TEMPORARY')`):
    `CREATE UNIQUE INDEX uq_personal_file_name ON files (owner_id, COALESCE(folder_id, 0), LOWER(name)) WHERE scope = 'PERSONAL' AND status IN ('READY', 'TEMPORARY');`
  - Ở bảng `upload_sessions`:
    `CREATE UNIQUE INDEX uq_upload_sessions_idempotency ON upload_sessions (user_id, idempotency_key) WHERE idempotency_key IS NOT NULL;`

### 5.2. Indexes hiệu năng
- `idx_files_shared_search ON files (section, is_internal, prefix_path, name) WHERE ready = TRUE AND scope IN ('SHARED', 'INTERNAL')`
- `idx_files_personal_browse ON files (owner_id, status, folder_id, name) WHERE scope = 'PERSONAL'`
- `idx_files_retention ON files (status, purge_after, expires_at) WHERE status IN ('TEMPORARY', 'TRASH', 'PURGING')`
- `idx_upload_sessions_expiry ON upload_sessions (status, expires_at) WHERE status = 'RESERVED'`
- `idx_articles_updated ON articles (updated_at DESC, id DESC)` (phục vụ `/api/articles/search`)

### 5.3. Transaction Boundary, Concurrency & Chính sách xóa

Đối với AI, `ai_message_sources.knowledge_source_id` không được làm mất provenance khi nguồn bị dọn. V15 giữ tombstone nguồn/chunk; V16 thêm `ai_message_dependencies` và `ai_conversation_summary_dependencies`, cùng trigger lan truyền `knowledge_invalidated` theo đồ thị message. Các FK phụ thuộc message dùng `ON DELETE CASCADE` vì message là bản ghi hội thoại bị xóa theo chính sách lưu trữ; cờ bất biến trên message và trạng thái nguồn là bằng chứng độc lập trong thời gian dữ liệu còn được phục vụ.
- **Concurrency trên Quota (1 tài khoản):** Mọi thao tác giữ chỗ (`POST /api/me/uploads`), hoàn tất (`complete`), hủy (`cancel`), xóa (`purging`) đều khóa hàng `SELECT ... FROM storage_quotas WHERE user_id = ? FOR UPDATE`.
- **Thứ tự khóa xác định chống Deadlock khi Bàn giao 2 tài khoản (`LIB-013`):**
  - Khi chuyển tệp từ `from_user_id` sang `to_user_id`, bắt buộc khóa 2 dòng trên `storage_quotas` theo thứ tự **`ORDER BY user_id ASC` với `FOR UPDATE`** (`SELECT * FROM storage_quotas WHERE user_id IN (?, ?) ORDER BY user_id ASC FOR UPDATE`), luôn khóa `user_id` nhỏ hơn trước để loại trừ hoàn toàn deadlock khi 2 giao dịch bàn giao chạy chéo nhau.
  - Khóa yêu cầu bàn giao (`transfer_requests`) và từng mục (`transfer_items`) trước khi cập nhật `owner_id` và quota để bảo đảm retry mục lỗi là idempotent (không trừ/cộng quota 2 lần).
  - Nếu người giao (`user_id = 101`) gửi lại request/Idempotency-Key cũ sau khi tệp đã bàn giao sang `205`: `upload_sessions` trả lại trạng thái `COMPLETED` cũ (không tạo bản sao, không trừ quota lần 2) và mọi truy vấn đọc/tải theo `files.owner_id == 101` đều trả `404`.
- **Concurrency trên Công bố & Dọn dẹp (`LIB-012`, `LIB-010` — `P1-03`):**
  - Duyệt công bố (`LIB-012`) khóa hàng `publication_requests` (`FOR UPDATE`) và hàng `files` nguồn (`FOR UPDATE OF f`), đồng thời nối **`file_versions fv ON fv.file_id = f.id AND fv.version_no = f.current_version`** để xác minh **`f.status = 'READY'` và `fv.id = pr.source_version_id`** (không dùng cột `current_version_id` không tồn tại) trước khi copy sang kho chung. Nếu bản nguồn đã đổi phiên bản (`current_version` tăng) hoặc rời trạng thái `READY` → trả `409 Conflict`.
  - Dọn tệp tạm chủ động (`LIB-010`) dùng `confirmation_token` chứa hash danh sách `(file_id, current_version)` — nếu danh sách hoặc version thay đổi trả `409 Conflict`.
- **Chính sách xóa dữ liệu & khóa ngoại tham chiếu `files(id)` (`P1-02`):**
  - Không xóa cứng tức thì khi người dùng bấm xóa: chuyển `status = 'TRASH'` (30 ngày) hoặc `status = 'PURGING'` (hết hạn tạm / xóa vĩnh viễn).
  - **Thứ tự bắt buộc trước khi đẩy `library_cleanup`:** Trong transaction khóa `files FOR UPDATE`, kiểm tra không còn `publication_requests` ở trạng thái `PENDING` và không còn `transfer_items` ở trạng thái `PENDING`/`IN_PROGRESS` trỏ tới tệp (nếu còn → từ chối `409 Conflict`, **tuyệt đối không xóa MinIO trước**). Sau khi đạt, mới đánh dấu `status = 'PURGING'` và đẩy key vào `library_cleanup`.
  - Sau khi `MinioStorageService.deleteObject` thành công trên từng key (tất cả version của tệp), ghi sự kiện `PURGED` vào `storage_events`, trừ `used_bytes`, rồi chạy `DELETE FROM files WHERE id = ?`.
  - Chính sách `ON DELETE` cho toàn bộ FK tham chiếu `files(id)` / `file_versions(id)`:
    - `templates.file_id`, `signing_links.file_id`, `signing_history.file_id`, `storage_events.file_id`, `upload_sessions.completed_file_id`, `publication_requests.target_file_id`, `transfer_items.file_id`: **`ON DELETE SET NULL`**.
    - `publication_requests.(source_version_id, source_file_id)`: **một composite FK duy nhất `REFERENCES file_versions(id, file_id) MATCH FULL ON DELETE SET NULL`** (không tạo FK đơn riêng trên `source_file_id`), bảo đảm sau khi yêu cầu đã đóng và tệp bị purge thì **cả hai** `source_file_id` và `source_version_id` cùng về `NULL` và giữ nguyên snapshot audit (`source_file_name`, `source_version_no`, `source_size`), trong khi `CHECK` constraint vẫn chặn xóa khi `publication_requests.status = 'PENDING'` (còn `PENDING`/`IN_PROGRESS` là điều kiện chặn của `transfer_items`).
    - `file_versions.file_id`: **`ON DELETE CASCADE`** (chỉ chạy khi xóa hẳn hàng `files` sau khi MinIO đã xóa sạch các object version và không còn yêu cầu mở).
