# Kế hoạch kiểm thử hồi quy (Regression Test Plan)

Tài liệu định nghĩa ma trận kiểm thử bắt buộc chạy trước mỗi đợt merge vào `main` và sau khi tái cấu trúc nền tảng lưu trữ, tách bạch rõ **test đang có sẵn** và **test mới cần bổ sung**.

## 1. Các lớp kiểm thử (Hiện có vs Cần viết mới)

| Lớp test | Công cụ & Lệnh chạy | Đã có sẵn trong repo | Cần viết bổ sung (theo Giai đoạn) |
|---|---|---|---|
| **Backend Unit Tests** | `mvn test -q` tại `source/accoffice-backend` | `PasswordPolicyTest`, `BootstrapAdminTest`, `BusinessLookupTest` | `StorageServiceTest`, `QuotaLockTest`, `FileVersionTest`, `TransferOrderLockTest` (GĐ 1–3) |
| **Backend Integration Tests** | `TEST_DB_URL=jdbc:postgresql://localhost:5432/accoffice_test mvn test` | `AccountIntegrationTest`: auth lockout 5→10→15 phút, logout, RBAC `/api/admin/**`, BHXH import/conflict `409`, Library `is_internal` cơ bản, Articles CRUD cơ bản | - GĐ 0: `/api/files/search` & `/folders` (bắt lỗi `is_internal`), `/api/articles/search` & `/{id}`, `/api/auth/refresh`, **`ADM-001` thu hồi phiên khi đổi role**<br>- GĐ 1: Backfill `templates`/`signing_history` + **ma trận rollback không rò rỉ tệp `PERSONAL`**<br>- GĐ 2–3: Personal Storage `404` & `409`, `preview -> confirm`, transfer concurrency |
| **Frontend Unit & Build** | `npm.cmd run build` (`tsc -b && vite build`) + `npm.cmd test` (`tests/tax.test.mjs`) | TypeScript build, `vatCalculator`, `unitPriceCalculator`, `difference` (`htechvn` formula) | Test `DOC` (`docxEngine` checkbox/bảng/tiếng Việt, `word.ts` `.doc` guard), test kéo-thả đổi thứ tự `SIGN-003` (GĐ 0 / Track 1A) |
| **Frontend E2E (Playwright)** | `python tests/tab_navigation.py`, `tests/library_editor.py`, `tests/word_print.py`, `docs/core/testing/browser_check.py` | Giữ state `<Activity>`, responsive `375px`/`1366px`, Upload chọn thư mục/`BankSelect`/`MarkdownEditor`, `word_print.py` (`SIGN-007`) | Đồng bộ `sessionStorage`/`localStorage` trong `library_editor.py` & `word_print.py` (GĐ 0); **bộ test E2E `DOC-001..006`** trên mẫu thật (checkbox, bảng, hợp đồng nhiều trang, tiếng Việt, sửa tay) |

---

## 2. Kịch bản kiểm thử trọng tâm cho các vùng rủi ro cao

### 2.1. Bảo mật, Phân quyền & An toàn Rollback
1. **Kho nội bộ (`LIB-004`):** `USER` gọi `GET /api/files/search?internal=true`, `GET /api/files/folders?internal=true` phải trả rỗng; gọi `GET /api/files/{id}/content` hoặc `/download-url` của tệp nội bộ phải trả `403`.
2. **Kho cá nhân (`LIB-006`, GĐ 2):** User B gọi `GET/PATCH/POST/DELETE` bằng `fileId` / `folderId` của User A → bắt buộc trả **`404`** (kể cả khi User B là `ADMIN` không có phiên hỗ trợ hợp lệ).
3. **Ma trận kiểm thử Rollback & Nâng cấp lại (GĐ 1 — bắt buộc trước khi mở `LIB-006`):**
   - **Vòng rollback có ghi (Mốc A — chưa có `PERSONAL`):** Nâng `V7` → lùi về logic backend trước `V7` → ghi mới 1 tệp nội bộ (`is_internal=TRUE, ready=TRUE`), 1 tệp tải dở (`is_internal=FALSE, ready=FALSE`), sửa `is_internal`/`ready` trên bản ghi cũ → nâng lại `V7` và chạy truy vấn đối soát → `0` dòng lệch, không lộ tệp nội bộ thành `SHARED`, không biến tệp dở thành `READY`.
   - **Chống rò rỉ dữ liệu `PERSONAL` (Mốc B):** Thiết lập DB có sẵn tệp `PERSONAL` của User An (`owner_id = An`). Dùng User Bình (`USER`) và `ADMIN` kiểm tra trên bản backend mục tiêu rollback (`Compatibility Release`):
     - `GET /api/files`, `GET /api/files/search` (`internal=true/false`), `GET /api/files/folders`: không lộ tên tệp/thư mục của An.
     - `GET /api/files/{id}/content`, `/download-url`, `PATCH /api/files/{id}`, `DELETE /api/files/{id}`: bị từ chối (`403`/`404`).
     - Worker dọn `ready = FALSE` (2 giờ) chạy không đụng vào tệp/phiên `PERSONAL`.
4. **Chuyển tiếp `signing_history` (GĐ 2 — sau khi `V8` tạo đủ bảng):**
   - Kiểm thử đủ 6 ca: bảng trống, chỉ có metadata (`minio_key IS NULL`), có tệp hợp lệ, trùng tên cùng chủ, thiếu object trên MinIO, chạy lại job lần 2 (idempotent). Đối soát tổng byte, `version_no = 1` và `storage_quotas.used_bytes` từng chủ.
4. **Thu hồi phiên khi đổi vai trò (`ADM-001`):** Admin hạ quyền 1 `ADMIN` xuống `USER` → mọi `accessToken`/`refreshToken` đang sống của tài khoản đó bị thu hồi ngay (`401`).
5. **XSS & An toàn tài liệu:** Markdown chứa `<script>`, `javascript:` bị vô hiệu hóa; `.docx` chứa `vbaProject.bin`, `embeddings/`, `../` bị từ chối `400`; `.doc` cũ đổi đuôi `.docx` bị chặn sớm với thông báo tiếng Việt.
6. **Refresh Token & JWT Secret (GĐ 0):** Dùng lại `refreshToken` cũ sau khi rotate → trả `401` và thu hồi phiên; profile production không khởi động được nếu thiếu `JWT_SECRET`.

### 2.2. Xử lý đồng thời, Retry, Bàn giao & Nhất quán DB ↔ MinIO
1. **Race condition Quota (`LIB-008`):** 2 request `POST /api/me/uploads` gửi song song với tổng dung lượng vượt `quota_bytes` → 1 request thành công (`200`), 1 request thất bại (`409`), `reserved_bytes` không vượt `quota_bytes`.
2. **Idempotent Retry & Fault Recovery:**
   - Gửi lặp `POST /api/me/uploads` cùng `Idempotency-Key` hoặc lặp `POST /api/me/uploads/{id}/complete` → trả đúng kết quả ban đầu, không tạo 2 row `files` và không giữ/trừ quota 2 lần.
   - Đua giữa hết hạn `upload_sessions` (24h) và gọi `complete` → chỉ 1 bên thắng, không vừa trả `reserved_bytes` vừa tạo tệp `READY`.
   - Giả lập `MinioStorageService.verifyAndCopy` thành công nhưng DB rollback → reconciliation phát hiện/dọn object mồ côi an toàn.
3. **Cleanup Batch Fault Tolerance:** Giả lập 1 key trong `library_cleanup` lỗi khi gọi MinIO → các key hợp lệ khác trong cùng chu kỳ vẫn được xóa và đánh dấu xong trên DB, không rollback cả batch; chạy lại job lần 2 hoàn toàn idempotent.
4. **Bàn giao sau upload, Đồng thời & Lỗi từng phần (`LIB-013`, `P1-01`):**
   - Tải lên hoàn tất (`upload_sessions.status = 'COMPLETED'`, `active_file_id = NULL`, `completed_file_id = fileId`) → bàn giao đổi `owner_id` từ An (`101`) sang Bình (`205`) thành công; người giao (`101`) gửi lại request/Idempotency-Key cũ trả `COMPLETED` cũ (không nhân bản, không trừ quota lần 2) và truy vấn tệp trả `404` cho `101`.
   - Hai giao dịch bàn giao chạy song song theo chiều ngược nhau (`An → Bình` và `Bình → An`) → khóa `storage_quotas ORDER BY user_id ASC FOR UPDATE`, không xảy ra deadlock.
   - Bàn giao 5 tệp có 1 tệp lỗi → 4 tệp thành công đổi `owner_id` + quota đúng, 1 tệp lỗi giữ nguyên quyền cũ, bấm thử lại chỉ xử lý mục lỗi và không trừ/cộng quota 2 lần.
5. **Công bố đúng phiên bản & Dọn dẹp sau đóng yêu cầu (`LIB-010`, `LIB-012`, `P1-02`, `P1-03`):**
   - Hai tệp `A` và `B` cùng `version_no = 1` nhưng khác `file_versions.id` → cố gắn `source_version_id` của `B` vào yêu cầu công bố của `A` phải bị chặn ở DB (`foreign_key_violation`).
   - Cố chèn cặp khóa chỉ có một ID (`(source_file_id, NULL)` hoặc `(NULL, source_version_id)`) vào `publication_requests` phải bị chặn ở DB (`foreign_key_violation` do `MATCH FULL`).
   - Sửa/nâng cấp phiên bản tệp (`current_version` tăng) hoặc xóa bản nguồn sau khi đã bấm `preview` hoặc gửi công bố → thao tác `confirm`/`decision` trả `409 Conflict`.
   - Dọn tệp (`DELETE FROM files`) khi `publication_requests` đang `PENDING` hoặc `transfer_items` đang `PENDING`/`IN_PROGRESS` phải bị chặn (`check_violation`); sau khi đã đóng (`APPROVED`/`REJECTED`/`CANCELLED`/`TRANSFERRED`/`FAILED`), dọn tệp thành công, `file_versions` cascade sạch, **cả `source_file_id` và `source_version_id` đều chuyển về `NULL`**, lịch sử đã đóng giữ nguyên snapshot audit (`source_file_name`, `source_version_no`, `file_name`), và chạy lại job sau sự cố vẫn an toàn.

### 2.3. Kiểm thử AI Revocation & Backup/Restore (GĐ 1 & GĐ 4)
1. **Thời điểm thu hồi nguồn AI (`AI-003`):**
   - Admin rút/sửa bài `LIB-005`, chủ kho đưa tệp vào `TRASH`/xóa, hoặc bàn giao `LIB-013` đổi `owner_id` → nguồn bị vô hiệu hóa ngay trong transaction; khi mở lại hội thoại cũ (`GET /api/ai/messages/{id}/sources/{ref}`), citation của nguồn đã thu hồi bị chặn/ẩn trích đoạn.
2. **Backup & Restore thực tế PostgreSQL + MinIO:** Chạy `pg_dump -Fc` kèm sao lưu toàn bộ nội dung MinIO (`mc mirror --preserve` hoặc snapshot volume `accouting-office_minio_data` khi dừng ghi) ở cùng một mốc thời gian; diễn tập `pg_restore` + khôi phục MinIO ra môi trường `_test`, tải thử tệp từ các vùng (`library/`, `templates/`, `users/`) đối chiếu byte/SHA-256 và chạy Reconciliation Job DB ↔ MinIO khớp 100%.

---

## 3. Checklist trước khi tạo Merge Request (MR)

- [ ] `git status` không lẫn file tạm, `.env`, `private-notes`, `daily-report`, `tsconfig.tsbuildinfo`.
- [ ] Backend `mvn test` pass (cả unit test và integration test trên DB `_test` khi có sửa API/SQL/Migration).
- [ ] Frontend `tsc -b && vite build` và `npm.cmd test` pass 100%.
- [ ] Các Playwright test (`library_editor.py`, `word_print.py`, `tab_navigation.py`) đồng bộ với cơ chế lưu token và đường dẫn API hiện hành.
- [ ] Nếu có Flyway migration mới: không chỉnh sửa checksum/nội dung các file `V1..Vn` đã chạy trước đó; đã kiểm tra backup/restore trên DB có dữ liệu cũ.
