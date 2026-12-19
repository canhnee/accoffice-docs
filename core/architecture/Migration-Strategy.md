# Chiến lược chuyển đổi & Migration (Migration Strategy)

## AI V13–V20 upgrade runbook

`V13__ai_pgvector.sql` là migration bất biến và yêu cầu extension `vector` có sẵn. Trước khi nâng cấp, chạy `flyway validate` và đối chiếu checksum với bản phát hành (V13 chuẩn từ baseline `2f5f886`). Database đã chạy V13 chuẩn và V14/V15 sẽ migrate tiến lên V16 bình thường; V16 thêm đồ thị provenance liên thông.

Nếu checksum là `-1662369139` (biến thể V13 đã sửa trong 04.1) thay vì checksum chuẩn `-365220519`, dừng triển khai, sao lưu và kiểm tra schema/backup. Không tự động repair, không sửa SQL lịch sử và không tắt validation. Chỉ người vận hành được ủy quyền mới có thể dùng `flyway repair` sau khi xác nhận biến thể đã thực sự áp dụng đúng schema và ghi lại checksum/backup; sau đó chạy migrate tiến và kiểm tra dữ liệu hội thoại, citation, quota, bài viết và tài khoản. Rollback an toàn là khôi phục cả ứng dụng và database từ backup trước migration, không hạ image PostgreSQL trên volume đã chạy V13.

PostgreSQL không có pgvector được hỗ trợ riêng ở profile keyword-only trước V13; không được chạy V13 trên profile đó. Nếu hệ thống cần V13, phải triển khai image PostgreSQL có pgvector rồi mới migrate. Kiểm thử cô lập bắt buộc gồm DB sạch, V13 chuẩn, V13 biến thể + V14, DB đã có V15/V16 và PostgreSQL không có pgvector; tuyệt đối không dùng volume production.

### Xử lý riêng biến thể V13 trước khi nâng cấp

1. Dừng ghi, sao lưu và phục hồi thử trên PostgreSQL 16 có pgvector. Dùng đúng bộ migration của bản phát hành. Kiểm tra lịch sử Flyway, chỉ tiếp tục quy trình này khi lỗi duy nhất là V13 đã áp dụng với checksum `-1662369139`.
2. Kiểm tra `pg_extension`, kiểu cột `ai_document_chunks.embedding_vector`, định nghĩa chỉ mục `idx_ai_chunks_vector_model_source` và bản ghi có embedding JSONB nhưng vector trống. Nếu cả cột và chỉ mục đều thiếu, chạy nguyên file chuẩn `V13__ai_pgvector.sql` trong một giao dịch bằng psql với `--single-transaction --set ON_ERROR_STOP=1 --file` trên bản phục hồi. Nếu đã đủ thì không chạy lại. Nếu chỉ thiếu một phần hoặc kiểu dữ liệu sai, dừng để đối chiếu schema và lập phương án riêng.
3. Xác nhận extension vector, cột kiểu vector, chỉ mục và dữ liệu đã khớp V13. Chỉ sau khi được duyệt mới dùng Flyway repair với cùng schema và locations. Kiểm tra chỉ checksum V13 đổi thành `-365220519`. Migrate, validate đến V20 và đối chiếu dữ liệu. Không tự động repair trong ứng dụng.
4. V17 xử lý phụ thuộc cũ theo hướng thận trọng. Các câu sau lượt RAG không xác định được nguồn có thể bị ẩn. V18 hỗ trợ nguồn FILE. V19 lan truyền thu hồi khi thay đổi quyền tệp, tài khoản hoặc danh mục BHXH. V20 loại lượt tra cứu cá nhân mới khỏi ngữ cảnh Gateway. Nếu kiểm tra thất bại, khôi phục bản sao lưu và phiên bản ứng dụng tương ứng.

## V11–V13 AI Core

`V11__ai_core.sql` tạo bảng AI; `V12__ai_knowledge_full_text.sql` thêm tìm kiếm full-text; `V13__ai_pgvector.sql` bật extension `vector`, thêm cột vector dimension-flexible và backfill từ JSONB. Không sửa migration đã chạy. Compose build PostgreSQL 16 Alpine kèm pgvector 0.8.7; giữ nguyên tên project và named volumes. Trước khi nâng DB đang dùng, bắt buộc tạo và xác nhận backup có thể phục hồi; sau khi V13 chạy, không thể quay về image PostgreSQL không có pgvector. Ứng dụng giữ JSONB song song, lọc vector theo model và dimension, dùng full-text khi embedding không khả dụng; không tạo ANN index trước khi có benchmark. Migration V1–V13 được xác nhận bằng test DB sạch cô lập.

**Nâng cấp/rollback:** build image bằng `docker compose -f docs/docker-compose.yaml build postgres`; kiểm tra backup riêng và xác nhận image mới khởi động với cùng PostgreSQL major version. Chỉ sau khi đã duyệt triển khai mới recreate riêng service postgres trên named volume hiện có; không chạy `down -v`, không đổi project name. Nếu cần rollback ứng dụng sau V13, giữ image có pgvector và schema V13. Chỉ khôi phục image/schema cũ cùng lúc từ backup trước migration trong cửa sổ bảo trì đã lên kế hoạch. Không dùng hạ cấp image trên volume đã khởi tạo bởi image mới.

Tài liệu quy định lộ trình thay đổi cơ sở dữ liệu Flyway và dữ liệu MinIO bảo đảm **không sửa các migration đã áp dụng (`V1–V6`)**, **không mất dữ liệu hiện có**, **không rò rỉ dữ liệu cá nhân khi rollback**, và **có phương án sao lưu/khôi phục thực tế**.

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
| **`V7__storage_core_foundation.sql`** | Giai đoạn 1 (Core Storage — Compatibility Release) | - Mở rộng `files`: thêm `scope VARCHAR(20) NOT NULL DEFAULT 'SHARED'`, `owner_id BIGINT REFERENCES users(id)`, `status VARCHAR(20) NOT NULL DEFAULT 'READY'`, `current_version INT NOT NULL DEFAULT 1`, `source_module VARCHAR(30)`, `expires_at TIMESTAMPTZ`, `deleted_at TIMESTAMPTZ`, `purge_after TIMESTAMPTZ` + `CHECK` constraints + `UNIQUE (id, owner_id)`.<br>- Backfill **chỉ dữ liệu kho công ty**: `UPDATE files SET scope = CASE WHEN is_internal THEN 'INTERNAL' ELSE 'SHARED' END, status = CASE WHEN ready THEN 'READY' ELSE 'UPLOADING' END`.<br>- Thêm cột `file_id BIGINT REFERENCES files(id) ON DELETE SET NULL` (nullable) vào `templates`, `signing_links`, và `signing_history`.<br>- Tạo trigger **`sync_files_legacy_columns`** (`BEFORE INSERT OR UPDATE ON files`) để nếu phải lùi về backend trước `V7` trong giai đoạn chưa có `PERSONAL`, mọi ghi `is_internal`/`ready` vẫn tự đồng bộ `scope`/`status`. | **Không** tạo bản ghi `PERSONAL`, **không** ghi `file_versions`, và **chưa** chuyển tệp `signing_history` ở `V7`. Rủi ro khóa bảng thấp trên dữ liệu nhỏ hiện tại; bắt buộc kiểm thử vòng rollback có ghi trước khi lên `V8`. |
| **`V8__personal_folders_and_quotas.sql`** | Giai đoạn 2 (`LIB-006..010`) | - Tạo bảng `folders`, `storage_quotas`, `upload_sessions` (tách `active_file_id` và `completed_file_id`), `storage_events`, và `file_versions` (kèm `UNIQUE (file_id, version_no)` và `UNIQUE (id, file_id)`).<br>- Thêm `folder_id BIGINT` + composite FK `(folder_id, owner_id) REFERENCES folders(id, owner_id)` và `uq_personal_file_name`.<br>- Backfill `file_versions` (`version_no = 1`) cho `files` ở `READY`/`TEMPORARY`/`TRASH` và seed `storage_quotas` (`10 GiB`).<br>- **Chỉ sau khi `V8` tạo xong bảng ownership + quota + version và backend đạt tối thiểu Compatibility Release `V7`:** chạy chuyển tiếp dữ liệu `signing_history` có `minio_key` sang `files` (`PERSONAL`) + `file_versions` + cộng `storage_quotas.used_bytes`. | **Mốc cấm rollback về backend cũ (trước `V7`) tính ngay từ bản ghi `PERSONAL` đầu tiên — kể cả bản ghi tạo tự động khi chuyển `signing_history` ở `V8`.** Đã kiểm chứng DDL trên PostgreSQL 16 biệt lập. |
| **`V9__publications_and_transfers.sql`** | Giai đoạn 3 (`LIB-011..013`) | - Tạo `publication_requests` (chỉ dùng một composite FK `(source_version_id, source_file_id) REFERENCES file_versions(id, file_id) MATCH FULL ON DELETE SET NULL`, bỏ FK đơn trên `source_file_id`, kèm snapshot audit và `CHECK` bảo vệ `PENDING`), `transfer_requests`, `transfer_items` (`ON DELETE SET NULL` + snapshot audit + `CHECK` bảo vệ `PENDING`/`IN_PROGRESS`). | Phụ thuộc `file_versions` đã có từ `V8`; không chặn dọn tệp sau khi yêu cầu đã đóng; đã kiểm chứng DDL trên PostgreSQL 16 biệt lập. |
| **`V10__ai_rag_foundation.sql`** | Giai đoạn 4 (`AI-002..003`) | - Kích hoạt `pg_trgm` trên PostgreSQL 16 hiện tại (`CREATE EXTENSION IF NOT EXISTS pg_trgm;`).<br>- Tạo nhóm bảng `ai_source`, `ai_index_job`, `ai_chunk`, `ai_conversation`, **`ai_conversation_sources`**, `ai_message`, `ai_citation`, `ai_summary_source`, `ai_usage`, `ai_feedback`.<br>- **Lưu ý vector:** Chưa mặc định ép chuyển sang `pgvector/pgvector:pg16` trong migration này; chỉ bổ sung cột/extension vector sau khi đo benchmark tìm từ khóa/trigram ở bước thử nghiệm, kiểm thử backup/restore và chuẩn bị rollback image DB. | Tách hoàn toàn với dữ liệu kế toán hiện tại; lỗi không ảnh hưởng tới MVP. |

### Chuyển tiếp dữ liệu `signing_history` (thực hiện trong Giai đoạn 2 — sau khi `V8` tạo xong bảng ownership, quota và `file_versions`)
1. **Điều kiện tiên quyết:** Đã chạy xong DDL `V8` (`folders`, `storage_quotas`, `file_versions`, `storage_events`) và đã triển khai Compatibility Release (`V7+`). Tuyệt đối **không** chuyển tệp `signing_history` sang `PERSONAL` tại `V7`.
2. **Phân loại 2 nhóm bản ghi hiện có trong `signing_history`:**
   - **Nhóm chỉ có metadata (`minio_key IS NULL` hoặc rỗng):** Giữ `file_id = NULL`, không tạo bản ghi trong `files`, không tạo `file_versions`, không tính vào quota.
   - **Nhóm đã có tệp vật lý (`minio_key IS NOT NULL`):** Kiểm tra trước migration (đếm số dòng, tổng byte, kiểm tra `statObject` trên MinIO), tạo bản ghi trong `files` (`scope = 'PERSONAL'`, `owner_id = signing_history.user_id`, `status = 'READY'`, `source_module = 'SIGN'`, `current_version = 1`), chèn `file_versions` (`version_no = 1`), gán `signing_history.file_id`, cộng `storage_quotas.used_bytes` theo từng chủ sở hữu, xử lý trùng tên (thêm hậu tố hoặc gắn vào thư mục mặc định) và đối soát tổng byte + số phiên bản.
3. **6 ca kiểm thử bắt buộc trước khi chạy chuyển tiếp thật:** (a) bảng `signing_history` trống; (b) chỉ có dòng metadata-only; (c) có tệp MinIO hợp lệ; (d) trùng tên cùng chủ sở hữu; (e) dòng DB trỏ tới object bị thiếu trên MinIO (báo cáo lỗi rõ ràng, không tạo `READY` mồ côi); (f) chạy lại migration/job lần 2 (idempotent, không nhân đôi `files` hay cộng quota 2 lần).
4. **Ngừng `minio_key` cũ:** Chỉ sau khi đối soát số dòng, tổng byte, phiên bản và quota khớp 100%, ứng dụng mới ngừng đọc/ghi `signing_history.minio_key`.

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

## 4. Phương án Backup & Rollback an toàn (Chống rò rỉ & lệch cột)

### 4.1. Trước mỗi lần chạy Migration trên môi trường thật (Backup & Restore MinIO thực tế)
1. Chuyển sang chế độ bảo trì ngắn (dừng lưu lượng ghi và tạm dừng mọi worker nền) rồi chạy `pg_dump -Fc` lưu snapshot PostgreSQL trước migration.
2. **Sao lưu thực tế toàn bộ nội dung MinIO cùng mốc thời gian với `pg_dump`** (không thay thế bằng danh sách key/ETag vì danh sách chỉ đối chiếu được, không khôi phục được nội dung đã mất):
   - Dùng `mc mirror --preserve` sang kho backup ngoài Docker volume (hoặc copy/snapshot vật lý toàn bộ volume `accouting-office_minio_data` khi đang dừng ghi), kèm xuất manifest (`objectKey, size, ETag/SHA-256`) để đối chiếu toàn vẹn.
3. **Diễn tập khôi phục (Restore Drill) trên môi trường `_test` trước khi chuyển thật:**
   - Khôi phục DB từ `pg_dump -Fc` và khôi phục dữ liệu MinIO từ bản sao lưu sang bucket/volume thử nghiệm.
   - Tải thử ngẫu nhiên tệp từ các vùng (`library/`, `templates/`, `users/`), kiểm tra byte/SHA-256 và chạy Reconciliation Job giữa DB ↔ MinIO khớp 100%.

### 4.2. Quy tắc Rollback theo 2 mốc thời điểm (Khắc phục rò rỉ & lệch cột khi backend cũ ghi)

> [!CAUTION]
> **Rủi ro P0 nếu rollback sai phiên bản hoặc để backend cũ ghi tự do:**
> 1. **Rò rỉ dữ liệu `PERSONAL`:** Trên nhánh `main` hiện tại, `FileService.java` (dòng 41, 133–135) chỉ lọc theo `ready` và `is_internal`, hoàn toàn bỏ qua `scope` và `owner_id`. Nếu đã có bất kỳ tệp `PERSONAL` nào (kể cả tệp được chuyển tự động từ `signing_history` ở `V8`), việc lùi về bản cũ sẽ làm lộ tệp cá nhân cho user khác hoặc `ADMIN`.
> 2. **Lệch `scope`/`status` khi backend cũ ghi sau rollback:** Bản trước `V7` chỉ ghi `is_internal` và `ready`. Nếu `V7` đặt mặc định `scope = 'SHARED', status = 'READY'` mà không đồng bộ cột khi backend cũ `INSERT`/`UPDATE`, thì sau khi nâng cấp lại (khi `V7` không chạy lại), tệp nội bộ có thể bị đọc thành `SHARED` và tệp tải dở bị đọc thành `READY`.

Do đó, bắt buộc tuân thủ **2 mốc rollback**:
1. **Mốc A — Chưa có bất kỳ bản ghi `PERSONAL` nào trong `files` (mới chạy `V7`, chưa chuyển `signing_history` có tệp và chưa mở `V8`):**
   - Nếu buộc phải lùi về bản backend trước `V7`, phải chọn **1 trong 2 biện pháp bắt buộc**:
     - *(Ưu tiên)* **Chặn ghi (read-only) + tắt worker dọn dẹp** trên bản cũ trong thời gian khắc phục; **HOẶC**
     - *(Nếu buộc cho phép ghi)* **Duy trì trigger `sync_files_legacy_columns` (cài sẵn ở `V7`)** tự động đồng bộ `is_internal` ↔ `scope` (`SHARED`/`INTERNAL`) và `ready` ↔ `status` (`UPLOADING`/`READY`) trên cả `INSERT` và `UPDATE`, **kèm truy vấn đối soát 0 dòng lệch bắt buộc** trước khi bật lại bản `V7+`:
       ```sql
       SELECT COUNT(*) FROM files
       WHERE scope IN ('SHARED', 'INTERNAL')
         AND ((scope = 'INTERNAL') <> is_internal OR (status = 'READY') <> ready);
       ```
2. **Mốc B — Từ thời điểm phát sinh bản ghi `PERSONAL` đầu tiên (bao gồm bản ghi tạo tự động khi chuyển tiếp `signing_history` ở `V8` hoặc khi user upload ở `LIB-006..013`):**
   - **CẤM tuyệt đối rollback về bản backend `main` cũ chưa hiểu `scope`/`owner_id`.**
   - Bắt buộc đã phát hành và xác nhận **Compatibility Release (`V7`)** trước đó. Khi có sự cố ở `V8`/`V9`, chỉ được rollback về tối thiểu là **Compatibility Release (`V7`)** (hoặc tắt `/api/me/**` nhưng giữ nguyên lớp lọc `scope IN ('SHARED','INTERNAL') AND owner_id IS NULL`).
   - Không `DROP COLUMN` cột cũ ở các bản trung gian; chỉ dọn cột thừa sau khi hệ thống mới ổn định qua ít nhất 1–2 chu kỳ kiểm thử.

### 4.3. Ma trận kiểm thử bắt buộc cho Rollback & Nâng cấp lại
1. **Vòng rollback có ghi ở Mốc A (đã kiểm chứng trên PostgreSQL 16 biệt lập):**
   - Nâng `V7` → lùi về logic backend cũ → ghi mới 1 tệp nội bộ (`is_internal=TRUE, ready=TRUE`), ghi mới 1 tệp tải dở (`is_internal=FALSE, ready=FALSE`), sửa `is_internal` và `ready` trên bản ghi cũ → nâng lại `V7` và chạy truy vấn đối soát → **0 dòng lệch**, không lộ tệp nội bộ thành `SHARED`, không biến tệp dở thành `READY`.
2. **Chống rò rỉ dữ liệu `PERSONAL` khi rollback về Compatibility Release (`V7`)** *(dùng 2 `USER` An/Bình + 1 `ADMIN` trên DB có sẵn tệp `PERSONAL` của An)*:

| Kịch bản kiểm thử | Tài khoản thử | Kết quả bắt buộc |
|---|---|---|
| `GET /api/files`, `GET /api/files/search` (`internal=true`/`false`) | Bình (`USER`), `ADMIN` | Không thấy tệp `PERSONAL` của An |
| `GET /api/files/folders` | Bình (`USER`), `ADMIN` | Không lộ đường dẫn thư mục cá nhân của An |
| `GET /api/files/{id}/content`, `GET /api/files/{id}/download-url` (ID tệp của An) | Bình (`USER`), `ADMIN` | Từ chối (`403` hoặc `404`), không trả stream/URL |
| `PATCH /api/files/{id}`, `DELETE /api/files/{id}` (ID tệp của An) | `ADMIN` | Từ chối (`403` hoặc `404`), không sửa/xóa được tệp cá nhân |
| Worker dọn `ready = FALSE` (chu kỳ 2 giờ) | Hệ thống | Không đụng vào upload session hoặc tệp `PERSONAL` |
