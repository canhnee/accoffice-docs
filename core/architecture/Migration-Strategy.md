# Chiến lược chuyển đổi & Migration (Migration Strategy)

Tài liệu quy định lộ trình thay đổi cơ sở dữ liệu Flyway và dữ liệu MinIO bảo đảm **không sửa các migration đã áp dụng (`V1–V4`)**, **không mất dữ liệu hiện có**, và **có phương án rollback rõ ràng**.

## 1. Xử lý các migration local chưa commit (`V5`, `V6`)

Hiện tại ở `source/accoffice-backend/src/main/resources/db/migration/` có 2 file untracked:
- `V5__signing_history.sql` (tạo bảng `signing_history` có cột `minio_key`)
- `V6__auth_refresh_tokens.sql` (mở rộng `auth_sessions` thêm `refresh_token_hash`, `refresh_expires_at`)

**Quyết định xử lý trước khi đẩy lên `main`:**
1. **`V6__auth_refresh_tokens.sql`:** Giữ nguyên cấu trúc (chỉ bổ sung cột nullable + partial unique index trên `auth_sessions`, hoàn toàn tương thích ngược với dữ liệu phiên cũ).
2. **`V5__signing_history.sql`:**
   - **Nếu môi trường local/dev đã chạy Flyway áp dụng `V5`:** Không sửa file `V5` đã chạy; ở `V7+` khi hợp nhất vào `files`, thêm cột `file_id BIGINT REFERENCES files(id) ON DELETE SET NULL`, chuyển dữ liệu tệp cũ (nếu có) sang `files` (`scope = 'PERSONAL'`, `source_module = 'SIGN'`), rồi mới bỏ/ngừng dùng `signing_history.minio_key`.
   - **Nếu chưa merge `V5` lên bất kỳ môi trường chung nào:** Nên bỏ cột `minio_key` ngay trong thiết kế `signing_history` (thay bằng `file_id` nullable FK hoặc chỉ giữ lịch sử metadata nhẹ ở `V5`), tránh tạo song song 2 cơ chế quản lý object MinIO.

---

## 2. Trình tự Migration đề xuất (`V7` → `V10`)

Áp dụng mô hình **Expand → Backfill → Switch → Cleanup** (mỗi bước tương ứng một giai đoạn nhỏ, rollback độc lập):

| Phiên bản | Giai đoạn | Thay đổi DDL & Dữ liệu | Rủi ro & Kiểm soát |
|---|---|---|---|
| **`V7__storage_core_foundation.sql`** | Giai đoạn 2 (Core Storage) | - Mở rộng `files`: thêm `scope VARCHAR(20) NOT NULL DEFAULT 'SHARED'`, `owner_id BIGINT REFERENCES users(id)`, `status VARCHAR(20) NOT NULL DEFAULT 'READY'`, `current_version INT NOT NULL DEFAULT 1`, `source_module VARCHAR(30)`, `expires_at TIMESTAMPTZ`, `deleted_at TIMESTAMPTZ`, `purge_after TIMESTAMPTZ` + các `CHECK` constraint.<br>- Backfill từ dữ liệu cũ: `UPDATE files SET scope = CASE WHEN is_internal THEN 'INTERNAL' ELSE 'SHARED' END, status = CASE WHEN ready THEN 'READY' ELSE 'UPLOADING' END`.<br>- Thêm cột `file_id BIGINT REFERENCES files(id)` (nullable) vào `templates` và `signing_links`. | An toàn 100%, không khóa dài vì dữ liệu hiện tại nhỏ, mọi cột mới đều có default hoặc nullable. |
| **`V8__personal_folders_and_quotas.sql`** | Giai đoạn 3 (`LIB-006..010`) | - Tạo bảng `folders`, `storage_quotas`, `upload_sessions`, `storage_events`.<br>- Thêm `folder_id BIGINT REFERENCES folders(id)` trên `files` + unique partial index `uq_personal_file_name`.<br>- Seed `storage_quotas` (`10 GiB`) cho toàn bộ `users` hiện có.<br>- Thêm setting `default_personal_quota_bytes` vào `system_settings`. | Tạo unique index sau khi xác nhận không có dữ liệu `PERSONAL` trùng tên. |
| **`V9__versions_publications_transfers.sql`** | Giai đoạn 4 (`LIB-011..013`) | - Tạo `file_versions`, `publication_requests`, `transfer_requests`, `transfer_items`.<br>- Backfill `file_versions` (`version_no = 1`) cho toàn bộ `files` đang `READY`. | Idempotent, chỉ insert bản ghi version chưa tồn tại. |
| **`V10__ai_rag_foundation.sql`** | Giai đoạn 5 (`AI-002..003`) | - Yêu cầu trước: nâng image DB lên `pgvector/pgvector:pg16` (kiểm thử trước trên DB `_test`).<br>- Tạo `CREATE EXTENSION IF NOT EXISTS vector; CREATE EXTENSION IF NOT EXISTS pg_trgm;`.<br>- Tạo nhóm bảng `ai_source`, `ai_index_job`, `ai_chunk`, `ai_conversation`, `ai_message`, `ai_citation`, `ai_summary_source`, `ai_usage`, `ai_feedback`. | Tách hoàn toàn với dữ liệu kế toán hiện tại; lỗi không ảnh hưởng tới MVP. |

---

## 3. Backfill & Đối chiếu tính nhất quán PostgreSQL ↔ MinIO

1. **Backfill `templates` → `files` (Giai đoạn 2):**
   - Với mỗi row trong `templates` chưa có `file_id`, tạo 1 row tương ứng trong `files` (`section = 'templates'`, `scope = 'SHARED'`, `minio_key = templates.minio_key`, `ready = TRUE`, `status = 'READY'`, `size` lấy từ `MinioClient.statObject` trong batch migration tool khi khởi động hoặc script kiểm tra).
   - Giữ nguyên object key `templates/{uuid}.docx` trên MinIO (không di chuyển vật lý để tránh downtime).
2. **Script kiểm tra đối chiếu (`Reconciliation Job` / Dry-run):**
   - Chiều DB → MinIO: kiểm tra mọi `files` có `status IN ('READY', 'TEMPORARY', 'TRASH')` đều tồn tại object tương ứng trên MinIO với `size` khớp.
   - Chiều MinIO → DB: liệt kê các prefix `library/`, `users/`, `staging/` không có trong `files` và không nằm trong `library_cleanup` để báo cáo cho Admin xử lý (không tự động xóa bừa bãi).

---

## 4. Phương án Backup & Rollback

### 4.1. Trước mỗi lần chạy Migration trên môi trường thật
1. Dừng lưu lượng ghi (bảo trì ngắn) và chạy `pg_dump -Fc` lưu snapshot PostgreSQL trước migration.
2. Ghi nhận danh sách object hiện có hoặc snapshot volume `accouting-office_minio_data`.
3. Chạy thử migration mới trên bản sao DB `_test` có dữ liệu giống thật.

### 4.2. Kịch bản Rollback khi có sự cố
- **Lỗi ngay khi Flyway chạy migration mới (`V7`/`V8`/`V9`):** Flyway thực thi mỗi file SQL trong transaction trên PostgreSQL → tự động rollback toàn bộ DDL nếu lỗi giữa chừng.
- **Lỗi logic ở code ứng dụng sau khi migration thành công:**
  - Vì thiết kế theo nguyên tắc **Expand-first** (chỉ thêm bảng mới/cột nullable/default, chưa xóa cột cũ `is_internal`, `prefix_path`, `ready` hay object MinIO cũ), có thể **rollback phiên bản JAR/Docker backend về bản trước đó ngay lập tức** mà hệ thống cũ vẫn chạy bình thường trên DB đã mở rộng.
  - Chỉ xóa cột cũ (`DROP COLUMN`) ở một migration dọn dẹp riêng sau khi bản mới đã chạy ổn định ít nhất 1–2 chu kỳ kiểm thử.
