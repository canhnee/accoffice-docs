# Chiến lược chuyển đổi & Migration (Migration Strategy)

Tài liệu quy định lộ trình thay đổi cơ sở dữ liệu Flyway và dữ liệu MinIO bảo đảm **không sửa các migration đã áp dụng (`V1–V6`)**, **không mất dữ liệu hiện có**, **không rò rỉ dữ liệu cá nhân khi rollback**, và **có phương án đối chiếu an toàn**.

## 1. Xác nhận hiện trạng `V1–V6` trên cơ sở dữ liệu local

Kết quả kiểm tra trực tiếp `flyway_schema_history` trên PostgreSQL local (`accouting-office-postgres-1`, DB `accoffice`) ngày 17/12/2026 cho thấy:
- `V1` (`init core`), `V2` (`seed settings`), `V3` (`accounts and sessions`), `V4` (`library uploads`), `V5` (`signing history`), và `V6` (`auth refresh tokens`) **đều đã được Flyway áp dụng thành công (`success = t`)**.
- Hai file `V5__signing_history.sql` và `V6__auth_refresh_tokens.sql` hiện mới nằm ở working tree local của `accoffice-backend` (chưa commit lên `main`).

**Quy tắc bắt buộc ở Giai đoạn 0:**
1. **Giữ nguyên nội dung và checksum của `V5` và `V6` đã chạy** — tuyệt đối không sửa file `V5` hay `V6` sau khi đã áp dụng, tránh lỗi `FlywayValidateException` (checksum mismatch).
2. Commit nguyên trạng `V5__signing_history.sql` và `V6__auth_refresh_tokens.sql` vào lịch sử Git của `accoffice-backend` trong đợt ổn định Giai đoạn 0 (cùng với việc tắt cơ chế auto-upload trái SRS ở frontend/controller).
3. Mọi thay đổi DDL mở rộng hoặc hợp nhất dữ liệu đều đặt trong **`V7+`**.

---

## 2. Trình tự Migration đề xuất (`V7` → `V10`)

Áp dụng mô hình **Expand → Backfill → Switch → Cleanup** (mỗi bước tương ứng một giai đoạn nhỏ, kiểm thử độc lập):

| Phiên bản | Giai đoạn | Thay đổi DDL & Dữ liệu | Rủi ro & Kiểm soát |
|---|---|---|---|
| **`V7__storage_core_foundation.sql`** | Giai đoạn 1 (Core Storage — Compatibility Release) | - Mở rộng `files`: thêm `scope VARCHAR(20) NOT NULL DEFAULT 'SHARED'`, `owner_id BIGINT REFERENCES users(id)`, `status VARCHAR(20) NOT NULL DEFAULT 'READY'`, `current_version INT NOT NULL DEFAULT 1`, `source_module VARCHAR(30)`, `expires_at TIMESTAMPTZ`, `deleted_at TIMESTAMPTZ`, `purge_after TIMESTAMPTZ` + các `CHECK` constraint.<br>- Backfill từ dữ liệu cũ: `UPDATE files SET scope = CASE WHEN is_internal THEN 'INTERNAL' ELSE 'SHARED' END, status = CASE WHEN ready THEN 'READY' ELSE 'UPLOADING' END`.<br>- Thêm cột `file_id BIGINT REFERENCES files(id) ON DELETE SET NULL` (nullable) vào `templates`, `signing_links`, và **`signing_history`**. | An toàn 100%, không khóa dài vì dữ liệu hiện tại nhỏ, mọi cột mới đều có default hoặc nullable. Cho phép chuyển tiếp dữ liệu `signing_history` cũ sang `files` trước khi ngừng dùng `signing_history.minio_key`. |
| **`V8__personal_folders_and_quotas.sql`** | Giai đoạn 2 (`LIB-006..010`) | - Tạo bảng `folders`, `storage_quotas`, `upload_sessions`, `storage_events`, và **`file_versions`** (tạo ngay trước khi mở ghi kho cá nhân).<br>- Thêm `folder_id BIGINT REFERENCES folders(id)` trên `files`, composite unique/FK bảo toàn cùng `owner_id`, và partial unique index `uq_personal_file_name`.<br>- Backfill `file_versions` (`version_no = 1`) cho **toàn bộ `files` đang ở `status IN ('READY', 'TEMPORARY', 'TRASH')`** (không bỏ sót `TEMPORARY`/`TRASH` khi khôi phục hoặc giữ lại về sau).<br>- Seed `storage_quotas` (`10 GiB`) cho toàn bộ `users` hiện có và setting `default_personal_quota_bytes` vào `system_settings`. | Đặt `file_versions` ở `V8` bảo đảm mọi upload `complete` ngay từ khi bật kho cá nhân đều ghi nhận `version_no = 1` và mọi tệp khôi phục/giữ lại đều có version trước khi sang `V9` (`LIB-012`). |
| **`V9__publications_and_transfers.sql`** | Giai đoạn 3 (`LIB-011..013`) | - Tạo `publication_requests`, `transfer_requests`, `transfer_items`. | Phụ thuộc `file_versions` đã có từ `V8`; idempotent. |
| **`V10__ai_rag_foundation.sql`** | Giai đoạn 4 (`AI-002..003`) | - Kích hoạt `pg_trgm` trên PostgreSQL 16 hiện tại (`CREATE EXTENSION IF NOT EXISTS pg_trgm;`).<br>- Tạo nhóm bảng `ai_source`, `ai_index_job`, `ai_chunk`, `ai_conversation`, **`ai_conversation_sources`**, `ai_message`, `ai_citation`, `ai_summary_source`, `ai_usage`, `ai_feedback`.<br>- **Lưu ý vector:** Chưa mặc định ép chuyển sang `pgvector/pgvector:pg16` trong migration này; chỉ bổ sung cột/extension vector sau khi đo benchmark tìm từ khóa/trigram ở bước thử nghiệm, kiểm thử backup/restore và chuẩn bị rollback image DB. | Tách hoàn toàn với dữ liệu kế toán hiện tại; lỗi không ảnh hưởng tới MVP. |

### Chuyển tiếp dữ liệu `signing_history` (trong Giai đoạn 1 — `V7`)
Khi hợp nhất `signing_history` về nền tảng lưu trữ chung:
1. **Phân loại 2 nhóm bản ghi hiện có trong `signing_history`:**
   - **Nhóm chỉ có metadata (`minio_key IS NULL` hoặc rỗng):** Giữ `file_id = NULL`, không tạo bản ghi trong `files`, không tính vào quota.
   - **Nhóm đã có tệp vật lý (`minio_key IS NOT NULL`):** Kiểm tra trước migration (đếm số dòng, tổng byte, kiểm tra `statObject` trên MinIO), tạo bản ghi tương ứng trong `files` (`scope = 'PERSONAL'`, `owner_id = signing_history.user_id`, `status = 'READY'`, `source_module = 'SIGN'`), gán `signing_history.file_id` và `file_versions` (`version_no = 1`) — giữ nguyên hoặc copy có kiểm chứng object sang `users/{userId}/objects/{uuid}`.
2. Sau khi xác minh đối chiếu số dòng và dung lượng khớp 100%, ứng dụng ngừng đọc/ghi `signing_history.minio_key` (chỉ giữ để đối soát trước khi dọn ở migration Cleanup riêng sau này).

---

## 3. Giai đoạn chuyển tiếp: Cột song song, Worker 2h vs 24h & Đối chiếu MinIO

### 3.1. Nguồn chân lý khi song song cột cũ (`is_internal`, `ready`) và mới (`scope`, `status`)
Trong giai đoạn chuyển tiếp `V7` (trước khi `DROP COLUMN` cũ ở đợt dọn dẹp sau), hệ thống duy trì nguyên tắc:
- **Nguồn chân lý đọc & phân quyền:** Backend bản mới **chỉ đọc theo `scope` và `status`** (kết hợp `owner_id`), không dựa vào `is_internal` hay `ready` để cấp quyền.
- **Dual-write tương thích:** Khi ghi ở kho công ty (`SHARED`, `INTERNAL`), backend ghi đồng thời `is_internal = (scope == 'INTERNAL')` và `ready = (status == 'READY')`. Khi ghi tệp `PERSONAL`, backend đặt `is_internal = TRUE` và `ready = (status == 'READY')` nhưng mọi API kho công ty (`/api/files*`) đều lọc cứng `scope IN ('SHARED', 'INTERNAL') AND owner_id IS NULL`.

### 3.2. Phân vùng Cleanup Worker (2 giờ vs 24 giờ)
- **Worker dọn upload dở kho công ty (quá 2 giờ):** Bắt buộc lọc **`WHERE scope IN ('SHARED', 'INTERNAL') AND status = 'UPLOADING'`** (hoặc `ready = FALSE AND scope IN ('SHARED', 'INTERNAL')`). Tuyệt đối không quét vào bản ghi `scope = 'PERSONAL'` để tránh xóa nhầm tệp cá nhân đang upload hợp lệ (vốn có hạn phiên tới 24 giờ).
- **Worker dọn upload session kho cá nhân (quá 24 giờ):** Quét trên `upload_sessions` với `status = 'RESERVED' AND expires_at < now()`, trả `reserved_bytes` trong transaction khóa quota và đẩy `staging_key` vào `library_cleanup`.

### 3.3. Backfill `templates` & Kiểm tra đối chiếu DB ↔ MinIO (Report-Only)
1. **Backfill `templates` → `files` (Giai đoạn 1):**
   - Với mỗi row `templates` chưa có `file_id`, tạo 1 row trong `files` (`section = 'templates'`, `scope = 'SHARED'`, `owner_id = NULL`, `minio_key = templates.minio_key`, `ready = TRUE`, `status = 'READY'`, `size` lấy từ `MinioClient.statObject`). Giữ nguyên object key `templates/{uuid}.docx` trên MinIO.
2. **Reconciliation Job (chỉ xuất báo cáo — report-only, không tự động xóa):**
   - **Chiều DB → MinIO:** Kiểm tra mọi `files` có `status IN ('READY', 'TEMPORARY', 'TRASH')` và mọi `file_versions` đang tham chiếu đều có object trên MinIO với `size` khớp.
   - **Chiều MinIO → DB:** Liệt kê toàn bộ object trong các prefix `library/`, `users/`, `staging/`, `templates/`, `signing-history/` và đối chiếu với tất cả bảng hợp lệ gồm: `files.minio_key`, `file_versions.minio_key`, `upload_sessions.staging_key` (đang `RESERVED`), `templates.minio_key`, `signing_history.minio_key` (trong giai đoạn chuyển tiếp), và `library_cleanup.object_key`. Các object dư thừa chỉ được ghi báo cáo để Admin kiểm tra, không tự xóa hàng loạt.
3. **Kịch bản cạnh tranh & phục hồi bắt buộc kiểm thử trong giai đoạn chuyển tiếp:**
   - Hết hạn `upload_sessions` (24h) xảy ra đúng lúc client gọi `complete`.
   - `MinioStorageService.verifyAndCopy` thành công nhưng transaction DB rollback (phát hiện qua reconciliation hoặc đăng ký trước object đích vào cleanup dự phòng).
   - Lỗi MinIO ở 1 item trong batch `library_cleanup` (các item khác trong batch vẫn hoàn tất, item lỗi chỉ lùi `remove_after`).
   - Chạy lại reconciliation job và cleanup job nhiều lần (idempotent, không trừ quota âm hoặc xóa nhầm).

---

## 4. Phương án Backup & Rollback an toàn (Chống rò rỉ dữ liệu cá nhân)

### 4.1. Trước mỗi lần chạy Migration trên môi trường thật
1. Chuyển sang chế độ bảo trì ngắn (dừng lưu lượng ghi) và chạy `pg_dump -Fc` lưu snapshot PostgreSQL trước migration.
2. Snapshot volume `accouting-office_minio_data` (hoặc ghi danh sách object + ETag).
3. Chạy thử toàn bộ migration và reconciliation trên bản sao DB `_test` có dữ liệu giống thật; kiểm tra khôi phục bằng `pg_restore` định kỳ.

### 4.2. Quy tắc Rollback theo 2 mốc thời điểm (Khắc phục lỗ hổng rò rỉ dữ liệu)

> [!CAUTION]
> **Rủi ro P0 nếu rollback sai phiên bản:** Trên nhánh `main` hiện tại, `FileService.java` (dòng 41, 133–135) chỉ lọc theo `ready` và `is_internal`, hoàn toàn bỏ qua `scope` và `owner_id`. Nếu đã có tệp `PERSONAL` trong bảng `files`:
> - Đặt `is_internal = false` → mọi user khác sẽ đọc được tệp cá nhân qua `/api/files`.
> - Đặt `is_internal = true` → mọi `ADMIN` khác sẽ đọc được tệp cá nhân, vi phạm `SRS-LIB-Personal` (chỉ chủ kho mới được đọc).

Do đó, bắt buộc tách rõ **2 mốc rollback**:
1. **Mốc A — Trước khi có bất kỳ tệp `PERSONAL` nào được ghi vào DB (chỉ mới chạy `V7` cho `SHARED`/`INTERNAL`):**
   - Nếu có lỗi ở `V7`, có thể rollback JAR backend về bản `main` trước `V7` (vì mọi row `files` hiện có đều là kho công ty và cột cũ vẫn nguyên vẹn).
2. **Mốc B — Đã triển khai "Compatibility Release" (`V7`) và bắt đầu có ghi tệp `PERSONAL` (`V8+`):**
   - **CẤM tuyệt đối rollback về bản backend `main` cũ chưa hiểu `scope`/`owner_id`.**
   - Bắt buộc phát hành và xác nhận **Compatibility Release** (`V7`: mọi truy vấn `/api/files*`, `/search`, `/folders`, `/download-url`, `/content`, `PATCH`, `DELETE` và worker 2h đều lọc cứng `scope IN ('SHARED', 'INTERNAL') AND owner_id IS NULL`) **trước khi** mở tính năng ghi kho cá nhân (`V8`).
   - Khi có sự cố ở `V8`/`V9`, chỉ được rollback về tối thiểu là **bản Compatibility Release** (hoặc bản tắt feature flag `/api/me/**` nhưng vẫn giữ lớp lọc `scope`/`owner_id` ở `/api/files*`).
   - Không `DROP COLUMN` cột cũ ở các bản trung gian; chỉ xóa cột thừa sau khi hệ thống mới vận hành ổn định qua ít nhất 1–2 chu kỳ kiểm thử.

### 4.3. Ma trận kiểm thử bắt buộc chứng minh không rò rỉ khi Rollback
Trước khi bật `LIB-006..013`, phải chạy kiểm thử trên phiên bản mục tiêu làm điểm rollback (dùng 2 tài khoản `USER`: An, Bình và 1 tài khoản `ADMIN` trên dữ liệu có sẵn tệp `PERSONAL` của An):

| Kịch bản kiểm thử | Tài khoản thử | Kết quả bắt buộc |
|---|---|---|
| `GET /api/files`, `GET /api/files/search` (kể cả `internal=true`/`false`) | Bình (`USER`), `ADMIN` | Không thấy tệp `PERSONAL` của An |
| `GET /api/files/folders` | Bình (`USER`), `ADMIN` | Không lộ đường dẫn thư mục cá nhân của An |
| `GET /api/files/{id}/content`, `GET /api/files/{id}/download-url` (ID tệp của An) | Bình (`USER`), `ADMIN` | Từ chối (`403` hoặc `404`), không trả stream/URL |
| `PATCH /api/files/{id}`, `DELETE /api/files/{id}` (ID tệp của An) | `ADMIN` | Từ chối (`403` hoặc `404`), không sửa/xóa được tệp cá nhân |
| Worker dọn `ready = FALSE` (chu kỳ 2 giờ) | Hệ thống | Không đụng vào upload session hoặc tệp `PERSONAL` |
