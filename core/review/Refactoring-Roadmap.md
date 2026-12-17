# Lộ trình Refactor & Triển khai (Refactoring Roadmap)

Kế hoạch chia thành **Giai đoạn 0 → Giai đoạn 4** cùng **các nhánh MVP song song (Track 1A/1B/1C)**, bảo đảm **ổn định lỗi local → dựng nền tảng Core Storage (`V7` Compatibility Release) ngay không chờ đối tác → mở rộng kho cá nhân (`V8–V9`) → chuẩn bị AI RAG (`V10`)**.

## 1. Phân loại phạm vi: Bắt buộc MVP vs Đề xuất kỹ thuật vs Quyết định PO

| Nhóm công việc | Bắt buộc đáp ứng MVP | Đề xuất cải tiến kỹ thuật (Refactor / Enhancement) | Cần Product Owner quyết định |
|---|---|---|---|
| **Ổn định & Bảo mật (`GĐ 0`)** | Sửa bug SQL `is_internal` (`LIB-001/004`), tắt auto-upload trái SRS ở `PdfWorkspace` (`SIGN-003..006`), giữ nguyên checksum `V5/V6` | Sửa `FileService.cleanup()` tách transaction từng item (`LIB-002`), tách `JWT_SECRET` dev vs prod, đồng bộ `word_print.py` | Giữ `localStorage` + refresh token hay quay lại `sessionStorage` (`AUTH-001`) |
| **Lưu trữ lõi (`GĐ 1` — `V7`)** | — | Tách `com.accoffice.storage`, đưa `TemplateController` & `SigningHistory` về `files` (`file_id`), tạo **Compatibility Release** lọc cứng `scope IN ('SHARED','INTERNAL')` | Chính sách chuyển tiếp hoặc dọn dữ liệu `signing_history` local cũ |
| **Hoàn thiện MVP (`Track 1A/1B/1C`)** | - Kiểm chứng `DOC-001..006` trên mẫu thật (checkbox, bảng, hợp đồng nhiều trang, tiếng Việt, sửa tay)<br>- Kéo-thả **đổi thứ tự** ghép PDF (`SIGN-003`)<br>- Nạp 40 tệp NH thật (`LIB-003` data gap)<br>- `INV-004` (khi có album mẫu & báo giá)<br>- `SIGN-001/002/007`, `INV-001..003` (khi có đối tác) | - `DOC-003` mở rộng: `PUT/DELETE /api/templates/{id}`, dropdown NCC dùng chung, nhập dữ liệu thử tùy chỉnh *(ngoài câu chữ bắt buộc của `SRS-DOC.md:15`)* | - Phương án fallback tra MST cá nhân cho **`TAX-004`** (do cổng Cục Thuế có CAPTCHA)<br>- Chốt có làm phần mở rộng `DOC-003` (`PUT/DELETE`) không<br>- Chốt đối tác CA (`SIGN-001/002`), bộ chuyển `.doc/.odt` (`SIGN-007`), MS-Invoice (`INV-001..003`) |
| **Kho cá nhân (`GĐ 2–3` — `V8–V9`)** | — *(Ngoài 38 mã MVP)* | `LIB-006..010` (`V8` gồm sẵn `file_versions`) → `LIB-011..013` (`V9`) | Hạn mức mặc định (10 GiB), định dạng cho phép, thời hạn tạm/thùng rác, quy trình bàn giao nghỉ việc |
| **Trợ lý AI RAG (`GĐ 4` — `V10`)** | — *(Định hướng tương lai)* | `AI-002`, `AI-003`: Pilot `LIB-005` + `TAX-005` đo từ khóa/`pg_trgm` trước → quyết định vector → mở opt-in `Tệp của tôi` | Cho phép/cấm gửi trích đoạn ra LLM ngoài, hạn mức câu/ngày, duyệt lại `LIB-005` |

---

## 2. Chi tiết từng giai đoạn triển khai

### Giai đoạn 0 — Ổn định nhánh local & dọn nợ Critical (Bắt buộc trước khi merge code local)
- **Mục tiêu:** Khắc phục toàn bộ lỗi nghiêm trọng ở working tree local và đóng kiểm chứng `DOC` trước khi merge lên `main`.
- **Mã chức năng liên quan:** `AUTH-001`, `ADM-001`, `LIB-001`, `LIB-002`, `LIB-004`, `DOC-001..006`, `SIGN-003..006`.
- **File / Module dự kiến thay đổi:**
  - BE: Commit nguyên trạng `V5__signing_history.sql` và `V6__auth_refresh_tokens.sql` (vì đã chạy trên DB local, giữ nguyên checksum); sửa `FileService.java` (`internal` → `is_internal`, tách `cleanup()` độc lập từng item); giới hạn `JWT_SECRET` fallback chỉ ở profile `dev` (`application.yml`); tạm dừng nhận `file` tự động upload ở `SigningHistoryController` (hoặc giữ metadata-only tới khi có `LIB-011`).
  - FE: Bỏ auto-upload `Blob` ở `PdfWorkspace.tsx`; đồng bộ `tests/library_editor.py`, `tests/word_print.py`.
- **Phụ thuộc:** Không phụ thuộc đối tác ngoài; PO chốt cơ chế lưu token (`localStorage` vs `sessionStorage`).
- **Rủi ro:** Sửa nhầm file `V5`/`V6` đã chạy sẽ làm Flyway lỗi checksum trên DB local.
- **Migration cần thiết:** Không thêm migration mới (chỉ commit nguyên trạng `V5`, `V6`).
- **Test cần viết:** Integration test `/api/files/search`, `/api/files/folders`, `/api/articles/search`, `/api/articles/{id}`, `/api/auth/refresh`, `ADM-001` role-change revocation; bộ test E2E/integration cho `DOC-001..006` trên mẫu thật (checkbox, bảng, hợp đồng nhiều trang, tiếng Việt, sửa tay).
- **Điều kiện hoàn thành & nghiệm thu:** `mvn test`, `npm.cmd test`, và Playwright pass 100% trên DB `_test`; không còn lỗi SQL `internal`; không tự động upload PDF.
- **Rollback:** Revert các commit sửa lỗi trên nhánh trước khi merge vào `main`.

---

### Giai đoạn 1 — Refactor Nền tảng Lưu trữ dùng chung (`Core Storage` — Compatibility Release `V7`)
> **Ưu tiên chạy ngay sau Giai đoạn 0**, không bị chặn bởi tiến độ tích hợp đối tác thứ 3 (`SIGN-001/002`, `INV-001..003`).
- **Mục tiêu:** Trích xuất `com.accoffice.storage` làm lõi lưu trữ duy nhất cho `library`, `document`, `signing`, `einvoice`, `ai`; phát hành **Compatibility Release** chặn cứng `scope`/`owner_id` để làm điểm rollback an toàn cho mọi giai đoạn sau.
- **Mã chức năng liên quan:** `LIB-001..004`, `DOC-002/003`, nền tảng bắt buộc cho `LIB-006..013`.
- **File / Module dự kiến thay đổi:**
  - BE: Tạo `com.accoffice.storage` (`StorageService`, `StorageCleanupJob` lọc theo `scope`, `StorageAccessPolicy`, `MinioStorageAdapter`); refactor `FileService`, `TemplateController`, `SigningHistoryController` gọi qua `StorageService` và dùng `file_id`; ép mọi endpoint `/api/files*` lọc `scope IN ('SHARED', 'INTERNAL') AND owner_id IS NULL`.
- **Phụ thuộc:** Hoàn thành Giai đoạn 0.
- **Rủi ro:** Sai lệch quyền hoặc mất liên kết object khi backfill `templates` sang `files`, hoặc backend cũ ghi làm lệch cột `scope`/`status` khi rollback.
- **Migration cần thiết:** `V7__storage_core_foundation.sql` (mở rộng `files` với `scope`, `owner_id`, `status`, `current_version`, `source_module`, `expires_at`, `deleted_at`, `purge_after`, `CHECK` constraints, `UNIQUE (id, owner_id)`; thêm `file_id` FK nullable cho `templates`, `signing_links`, `signing_history`; backfill **chỉ kho công ty**; cài trigger `sync_files_legacy_columns`). **Chưa** chuyển tệp `signing_history` sang `PERSONAL` tại `V7`.
- **Test cần viết:** Test đối chiếu số bản ghi/byte `templates` trước & sau `V7`; test vòng `nâng V7 → lùi bản cũ → ghi nội bộ/tải dở/sửa bản ghi cũ → nâng lại V7` (`0` dòng lệch); **ma trận test rollback 2 `USER` + 1 `ADMIN`**; test không tạo object mồ côi khi `complete`/`delete` lỗi.
- **Điều kiện hoàn thành & nghiệm thu:** `MinioClient` chỉ gọi trong `storage`; toàn bộ test hồi quy `LIB-001..005`, `DOC-001..006` và ma trận cô lập `scope` pass 100%.
- **Rollback:** Trước khi phát sinh bất kỳ bản ghi `PERSONAL` nào, nếu lùi về bản trước `V7` phải chặn ghi (hoặc duy trì trigger `sync_files_legacy_columns` + đối soát `0` dòng lệch trước khi bật lại `V7`). Sau GĐ 1, đây là phiên bản tối thiểu được phép rollback về.

---

### Nhánh song song hoàn thiện MVP còn thiếu (Track 1A / 1B / 1C — độc lập với GĐ 1/GĐ 2)
Có thể thực hiện song song theo mức độ sẵn sàng dữ liệu và đối tác:
- **Track 1A — Hạng mục MVP nội bộ (không chờ đối tác):**
  1. **`DOC-001..006` (Kiểm chứng MVP) & Đề xuất `DOC-003`:** Hoàn tất kiểm thử thực tế trên mẫu công ty; nếu PO duyệt mở rộng `DOC-003`, bổ sung `PUT/DELETE /api/templates/{id}`, dropdown NCC dùng chung và nhập dữ liệu thử tùy chỉnh.
  2. **`SIGN-003` (MVP):** Bổ sung kéo-thả để **đổi thứ tự** tệp PDF trong `MergePdfPanel` (ngoài nút Lên/Xuống hiện có).
  3. **`LIB-003` (Dữ liệu):** Nạp bộ 40 tệp mẫu ngân hàng thật (phần mềm đã `đã check`).
  4. **`TAX-004` (Track riêng):** Xác nhận phương án xử lý MST cá nhân (tối ưu UX fallback mở cổng Cục Thuế hoặc adapter riêng nếu có giải pháp hợp lệ).
- **Track 1B — Phụ thuộc dữ liệu nội bộ (`INV-004`):**
  - Xây dựng album mẫu hóa đơn và bảng báo giá theo 5 nhà cung cấp (không phụ thuộc API MS-Invoice).
- **Track 1C — Phụ thuộc đối tác thứ 3 (`SIGN-001/002/007`, `INV-001..003`):**
  - Triển khai qua adapter tách biệt (`SigningController`, `EInvoiceController`) sau khi PO ký kết/cấp tài khoản với nhà cung cấp Chữ ký số, MS-Invoice và chốt công cụ chuyển `.doc/.odt`.
- **Rollback các Track:** Đóng feature flag từng desk/endpoint stub mà không ảnh hưởng `Core Storage`.

---

### Giai đoạn 2 — Mở rộng Kho cá nhân, Thư mục, `file_versions`, Quota, Thùng rác & Tệp tạm (`LIB-006..010`)
- **Mục tiêu:** Cung cấp không gian **Tệp của tôi** cho từng tài khoản với kiểm soát hạn mức nguyên tử và vòng đời tự động.
- **Mã chức năng liên quan:** `LIB-006`, `LIB-007`, `LIB-008`, `LIB-009`, `LIB-010`.
- **File / Module dự kiến thay đổi:**
  - BE: Controllers `/api/me/storage`, `/api/me/files`, `/api/me/folders`, `/api/me/uploads`, `/api/me/trash`, `/api/me/cleanup/{preview,confirm}`, `/api/admin/storage`, `/api/admin/storage/{userId}/quota`; worker dọn `TEMPORARY` (7 ngày), `TRASH` (30 ngày) và `upload_sessions` (24 giờ, tách biệt worker 2 giờ kho công ty).
  - FE: Feature `features/personal-storage/` (UI Tệp của tôi, thanh quota, thùng rác, dialog dọn dẹp 2 bước phân biệt `estimatedFreedBytes` vs `actualFreedBytes`).
- **Phụ thuộc:** Hoàn thành Giai đoạn 1 (`Compatibility Release`); PO chốt hạn mức mặc định, định dạng và thời hạn lưu.
- **Rủi ro:** Race condition khi upload song song vượt quota; khôi phục cây thư mục khi cha đã mất.
- **Migration cần thiết:** `V8__personal_folders_and_quotas.sql` (`folders`, `storage_quotas`, `upload_sessions` tách `active_file_id`/`completed_file_id`, `storage_events`, `file_versions` với `UNIQUE(id, file_id)` + backfill version 1 cho `READY`/`TEMPORARY`/`TRASH`, composite FK cùng `owner_id`, `CREATE UNIQUE INDEX ...`; **chỉ sau đó mới chuyển tiếp `signing_history` có `minio_key` sang `PERSONAL` + cập nhật quota**).
- **Test cần viết:** 6 ca kiểm tra chuyển `signing_history` (trống, chỉ metadata, có tệp, trùng tên, thiếu object, chạy lại idempotent + đối soát byte/version/quota); concurrency 2 luồng giữ chỗ quota (`409`); cô lập `owner_id` trả `404`; vòng đời `TEMPORARY`/`TRASH`/`PURGING`; `complete` đua với hết hạn 24h; `preview -> confirm` chống lệch token.
- **Điều kiện hoàn thành & nghiệm thu:** Đạt ca `01`–`12` trong `Acceptance-Personal.md`.
- **Rollback:** Tắt menu Tệp của tôi trên FE và khóa `/api/me/**`; **mốc cấm rollback về bản trước `V7` tính từ bản ghi `PERSONAL` đầu tiên (kể cả bản chuyển tự động từ `signing_history`)** — chỉ được rollback về tối thiểu Compatibility Release (GĐ 1).

---

### Giai đoạn 3 — Lưu kết quả từ công cụ, Công bố bản sao & Bàn giao (`LIB-011..013`)
- **Mục tiêu:** Liên thông `DOC`, `SIGN`, `INV` vào **Tệp của tôi** theo cơ chế opt-in và hoàn thiện quy trình công bố/bàn giao.
- **Mã chức năng liên quan:** `LIB-011`, `LIB-012`, `LIB-013`.
- **File / Module dự kiến thay đổi:**
  - FE: Nút **"Lưu vào Tệp của tôi"** (opt-in Tài liệu / Tạm 7 ngày) trên `Preview.tsx` (`DOC`), `PdfWorkspace.tsx` (`SIGN`), `EInvoicePage.tsx` (`INV`); UI Công bố & Duyệt; UI Bàn giao.
  - BE: Endpoints `/api/me/publications`, `/api/admin/storage/publications/{id}/decision`, `/api/admin/storage/transfers/{preview,confirm}` (ràng buộc `previewToken` với danh sách `(fileId, version)` và khóa `storage_quotas ORDER BY user_id ASC FOR UPDATE`).
- **Phụ thuộc:** Hoàn thành Giai đoạn 2 (và Track 1C nếu nối `INV-003`/`SIGN-001`).
- **Rủi ro:** Deadlock khi bàn giao 2 chiều; lỗi từng phần khi bàn giao khối lượng lớn; duyệt công bố trên phiên bản cũ.
- **Migration cần thiết:** `V9__publications_and_transfers.sql` (`publication_requests` dùng `source_version_id`, `transfer_requests`, `transfer_items`).
- **Test cần viết:** Ca `13`–`18` trong `Acceptance-Personal.md` (idempotency lưu từ công cụ, bản sao độc lập khi công bố, chặn duyệt bản cũ, bàn giao đồng thời chống deadlock & retry mục lỗi).
- **Điều kiện hoàn thành & nghiệm thu:** Đạt ca `13`–`18` của `Acceptance-Personal.md`.
- **Rollback:** Đóng nút lưu từ công cụ và endpoint `/publications`, `/transfers`.

---

### Giai đoạn 4 — Chuẩn bị & Tích hợp Trợ lý AI RAG (`AI-002`, `AI-003`)
- **Mục tiêu:** Triển khai Pilot chỉ đọc trên `LIB-005` + `TAX-005` (đo từ khóa + `pg_trgm` trước), sau đó mới đánh giá bổ sung vector và mở nguồn `Tệp của tôi` (opt-in theo `(file_id, version_id)`).
- **Mã chức năng liên quan:** `AI-002`, `AI-003` (kèm liên kết `LIB-006..013`).
- **File / Module dự kiến thay đổi:**
  - BE: Module `com.accoffice.ai` (Chunker, Search/RRF, SSE Controller, Citation Verifier kiểm tra quyền cả lúc mở lại lịch sử, Daily Quota).
  - FE: Chat drawer/page riêng với SSE reader (`AbortController`) + mở nguồn trích dẫn `[1]`.
- **Phụ thuộc:** Hoàn thành GĐ 1–3 (`file_versions` và cơ chế thu hồi quyền tức thì); PO chốt chính sách gửi dữ liệu ra LLM ngoài; hoàn tất benchmark từ khóa/`pg_trgm` và test backup/restore trước khi chọn công nghệ vector.
- **Rủi ro:** Rò rỉ tài liệu cá nhân hoặc mở lại trích dẫn của nguồn đã bị thu hồi.
- **Migration cần thiết:** `V10__ai_rag_foundation.sql` (`pg_trgm` + các bảng `ai_*` bao gồm `ai_conversation_sources`; cột vector chỉ thêm sau khi chốt kết quả benchmark và đường rollback image DB).
- **Test cần viết:** Đủ 20 ca trong `Acceptance-AI.md` + ca `19`–`20` trong `Acceptance-Personal.md` + kiểm thử thu hồi nguồn khi mở lại hội thoại cũ.
- **Điều kiện hoàn thành & nghiệm thu:** Đạt ngưỡng bộ đo 100 câu (**0 vi phạm quyền**, p95 ≤ 5s ý đầu / ≤ 20s toàn câu).
- **Rollback:** Tắt module `ai` qua cấu hình; hoàn toàn không ảnh hưởng nghiệp vụ kế toán MVP.
