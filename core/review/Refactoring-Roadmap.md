# Lộ trình Refactor & Triển khai (Refactoring Roadmap)

Kế hoạch chia làm **6 giai đoạn nhỏ, độc lập**, ưu tiên **ổn định lỗi local → hoàn thiện MVP → chuẩn hóa nền tảng lưu trữ chung → mở rộng kho cá nhân → chuẩn bị tích hợp AI RAG**.

## 1. Phân loại phạm vi tổng thể

| Nhóm | Giai đoạn | Các hạng mục / Mã chức năng |
|---|---|---|
| **Ổn định khẩn (Pre-merge)** | Giai đoạn 0 | Sửa bug `is_internal` (`FileService`), bỏ fallback `JWT_SECRET` cứng, sửa `FileService.cleanup()`, tắt auto-upload trái SRS ở `SigningHistory` local, đồng bộ Playwright tests |
| **Bắt buộc đáp ứng MVP** | Giai đoạn 1 | `DOC-003` (`PUT/DELETE /api/templates/{id}`, chọn NCC dùng chung), `LIB-003` (nạp 40 tệp NH thật), `SIGN-001/002/007` & `INV-001..004` (sau khi chốt nhà cung cấp ký số & MS-Invoice) |
| **Refactor kiến trúc** | Giai đoạn 2 | Trích xuất nền tảng `storage` dùng chung cho `library`, `document`, `signing`, `einvoice`, `ai`; hợp nhất `TemplateController` và `SigningHistory` về cùng `files` (`file_id`) |
| **Mở rộng sau MVP** | Giai đoạn 3 & 4 | `LIB-006..010` (Kho cá nhân, thư mục rỗng, quota giữ chỗ nguyên tử, thùng rác 30d, tệp tạm 7d) → `LIB-011..013` (Lưu opt-in từ DOC/SIGN/INV, công bố bản sao, bàn giao nghỉ việc) |
| **Dự kiến tương lai** | Giai đoạn 5 | `AI-002`, `AI-003` (RAG trên `LIB-005` + `TAX-005`, sau đó mở opt-in nguồn Tệp của tôi) |

---

## 2. Chi tiết từng giai đoạn triển khai

### Giai đoạn 0 — Ổn định nhánh local & dọn nợ Critical (Bắt buộc trước khi merge code local hiện tại)
- **Mục tiêu:** Khắc phục toàn bộ lỗi nghiêm trọng ở working tree local trước khi merge lên `main`.
- **Mã chức năng liên quan:** `AUTH-001`, `LIB-001`, `LIB-002`, `LIB-004`, `SIGN-003..006`.
- **File / Module dự kiến thay đổi:**
  - BE: `FileService.java` (sửa `internal` → `is_internal`, sửa `cleanup()` xử lý độc lập từng item), `application.yml` (chỉ bật secret fallback ở profile `dev`), quyết định tạm tách hoặc giữ metadata-only cho `SigningHistoryController.java` + `V5__signing_history.sql`.
  - FE: `PdfWorkspace.tsx` (bỏ auto-upload `Blob`, trả lại xử lý thuần client-side cho tới khi có `LIB-011` opt-in), `tests/library_editor.py`, `tests/word_print.py`.
- **Phụ thuộc:** Không phụ thuộc bên ngoài; cần Product Owner chốt giữ `localStorage` hay quay lại `sessionStorage` cho JWT.
- **Rủi ro:** Nếu môi trường local đã chạy `V5__signing_history.sql`, không sửa file `V5` mà xử lý chuyển tiếp ở `V7`.
- **Migration cần thiết:** Không thêm migration mới (chỉ chốt trạng thái `V5` và `V6`).
- **Test cần viết:** Integration test cho `/api/files/search`, `/api/files/folders`, `/api/articles/search`, `/api/articles/{id}`, `/api/auth/refresh`.
- **Điều kiện hoàn thành:** Toàn bộ endpoint tìm kiếm chạy không lỗi trên PostgreSQL thật; không tự động đẩy file PDF lên MinIO.
- **Điều kiện nghiệm thu:** `mvn test` và Playwright test pass 100% trên DB `_test`.
- **Rollback:** Revert các commit của nhánh sửa lỗi trước khi merge vào `main`.

---

### Giai đoạn 1 — Hoàn thiện các phần MVP còn thiếu (`DOC`, `LIB-003`, `SIGN`, `INV`)
- **Mục tiêu:** Đóng toàn bộ phần `PARTIAL` và `MISSING` trong phạm vi 38 chức năng MVP.
- **Mã chức năng liên quan:** `DOC-003`, `LIB-003`, `SIGN-001`, `SIGN-002`, `SIGN-007`, `INV-001..004`.
- **File / Module dự kiến thay đổi:**
  - `TemplateController.java` & `Workspace.tsx` (thêm `PUT/DELETE /api/templates/{id}`, dropdown NCC dùng chung).
  - `signing/` (`SigningController`, `SigningLink` entity, giao diện ký số), `einvoice/` (`EInvoiceController`, `EInvoicePage.tsx`).
- **Phụ thuộc:** Chốt hợp đồng/API với nhà cung cấp Chữ ký số (`SIGN-001/002`), MS-Invoice (`INV-001..003`), giải pháp chuyển `.doc/.odt` (`SIGN-007`), và bộ 40 tệp ngân hàng thật (`LIB-003`).
- **Rủi ro:** Độ trễ hoặc thay đổi đặc tả API từ bên thứ 3 (MS-Invoice, CA).
- **Migration cần thiết:** Không bắt buộc nếu dùng `signing_links` ở `V1`; có thể bổ sung bảng `einvoice_jobs` nếu MS-Invoice yêu cầu lưu lịch sử batch.
- **Test cần viết:** Mock integration test cho luồng ký số public token hết hạn/đã ký; test `PUT/DELETE /api/templates/{id}`.
- **Điều kiện hoàn thành:** Admin sửa/xóa được mẫu Word; ký số và hóa đơn điện tử chạy thông qua adapter tách biệt.
- **Điều kiện nghiệm thu:** Đạt đủ ca thử trong `Acceptance.md` cho `DOC`, `SIGN`, `INV`.
- **Rollback:** Tắt feature flag hoặc giữ stub `/api/einvoice/*` và `/api/signing/public/**` nếu đối tác lỗi.

---

### Giai đoạn 2 — Refactor Nền tảng Lưu trữ dùng chung (`Core Storage`)
- **Mục tiêu:** Tách module `com.accoffice.storage` làm lõi lưu trữ duy nhất cho `library`, `document`, `signing`, `einvoice`, `ai`.
- **Mã chức năng liên quan:** `LIB-001..004`, `DOC-002/003`, nền tảng cho `LIB-006..013`.
- **File / Module dự kiến thay đổi:**
  - BE: Tạo package `com.accoffice.storage` (`StorageService`, `StorageCleanupJob`, `StorageAccessPolicy`, `MinioStorageAdapter`); refactor `FileService`, `TemplateController`, `SigningHistoryController` gọi qua `StorageService` và dùng `file_id`.
- **Phụ thuộc:** Hoàn thành Giai đoạn 0.
- **Rủi ro:** Sai lệch quyền hoặc đường dẫn MinIO khi backfill `templates` sang `files`.
- **Migration cần thiết:** `V7__storage_core_foundation.sql` (thêm `scope`, `owner_id`, `status`, `current_version`, `source_module`, `expires_at`, `deleted_at`, `purge_after`, `CHECK` constraints, `file_id` FK).
- **Test cần viết:** Test đối chiếu số lượng bản ghi & kích thước trước/sau `V7`; test kiểm tra không còn object mồ côi khi `complete`/`delete` lỗi.
- **Điều kiện hoàn thành:** `FileService` và `TemplateController` đọc/ghi/xóa file qua `StorageService`; `MinioClient` chỉ được gọi trong `storage`.
- **Điều kiện nghiệm thu:** Toàn bộ test hồi quy `LIB-001..005` và `DOC-001..006` pass 100% không mất dữ liệu cũ.
- **Rollback:** Rollback JAR backend về bản cũ (schema `V7` chỉ mở rộng cột mới có default nên tương thích ngược).

---

### Giai đoạn 3 — Mở rộng Kho cá nhân, Thư mục, Quota, Thùng rác & Tệp tạm (`LIB-006..010`)
- **Mục tiêu:** Cung cấp không gian **Tệp của tôi** cho từng tài khoản với kiểm soát hạn mức và vòng đời tự động.
- **Mã chức năng liên quan:** `LIB-006`, `LIB-007`, `LIB-008`, `LIB-009`, `LIB-010`.
- **File / Module dự kiến thay đổi:**
  - BE: Controllers `/api/me/storage`, `/api/me/files`, `/api/me/folders`, `/api/me/uploads`, `/api/me/trash`, `/api/me/cleanup/{preview,confirm}`, `/api/admin/storage/quotas/{userId}`; job dọn `TEMPORARY` (7 ngày), `TRASH` (30 ngày) và `UPLOAD_SESSION` quá 24h.
  - FE: Feature `features/personal-storage/` (UI Tệp của tôi, thanh quota, thùng rác, dialog dọn dẹp 2 bước).
- **Phụ thuộc:** Hoàn thành Giai đoạn 2; PO chốt hạn mức mặc định (10 GiB), định dạng cho phép và thời hạn giữ.
- **Rủi ro:** Race condition khi upload song song vượt quota; khôi phục cây thư mục khi cha đã bị xóa.
- **Migration cần thiết:** `V8__personal_folders_and_quotas.sql` (`folders`, `storage_quotas`, `upload_sessions`, `storage_events`, unique index chống trùng tên).
- **Test cần viết:** Test concurrency 2 luồng giữ chỗ quota đồng thời (`409`); test cô lập user (`404`); test vòng đời `TEMPORARY` / `TRASH` / `PURGING`; test `preview -> confirm` chống lệch token.
- **Điều kiện hoàn thành:** Đáp ứng đầy đủ ca `01`–`12` trong `Acceptance-Personal.md`.
- **Điều kiện nghiệm thu:** Kiểm thử đa phiên (An, Bình, Admin) + giả lập đồng hồ hết hạn đạt 100%.
- **Rollback:** Tắt menu Tệp của tôi trên FE và khóa endpoint `/api/me/**`; giữ nguyên bảng/dữ liệu trên DB.

---

### Giai đoạn 4 — Lưu kết quả từ công cụ, Công bố bản sao & Bàn giao (`LIB-011..013`)
- **Mục tiêu:** Liên thông các công cụ nghiệp vụ (`DOC`, `SIGN`, `INV`) vào **Tệp của tôi** theo cơ chế opt-in và hoàn thiện vòng đời quản trị nhân sự.
- **Mã chức năng liên quan:** `LIB-011`, `LIB-012`, `LIB-013`.
- **File / Module dự kiến thay đổi:**
  - FE: Nút **"Lưu vào Tệp của tôi"** (chọn Tài liệu / Tạm 7 ngày) trên `Preview.tsx` (`DOC`), `PdfWorkspace.tsx` (`SIGN`), `EInvoicePage.tsx` (`INV`); giao diện Công bố & Admin Duyệt công bố; giao diện Bàn giao tài liệu.
  - BE: Endpoints `/api/me/publications`, `/api/admin/storage/publications`, `/api/admin/storage/transfers/{preview,confirm}`.
- **Phụ thuộc:** Hoàn thành Giai đoạn 3 (và Giai đoạn 1 nếu nối `INV-003`/`SIGN-001`).
- **Rủi ro:** Lỗi từng phần khi bàn giao khối lượng lớn; duyệt công bố trên phiên bản nguồn vừa bị sửa/xóa.
- **Migration cần thiết:** `V9__versions_publications_transfers.sql` (`file_versions`, `publication_requests`, `transfer_requests`, `transfer_items`).
- **Test cần viết:** Ca `13`–`18` trong `Acceptance-Personal.md` (idempotency lưu từ công cụ, bản sao độc lập khi công bố, chặn duyệt bản cũ, bàn giao lỗi từng phần & thử lại).
- **Điều kiện hoàn thành:** Lưu opt-in hoạt động từ `DOC`/`SIGN`; công bố và bàn giao có nhật ký đầy đủ.
- **Điều kiện nghiệm thu:** Đạt ca `13`–`18` của `Acceptance-Personal.md`.
- **Rollback:** Đóng nút lưu từ công cụ và endpoint `/publications`, `/transfers`.

---

### Giai đoạn 5 — Chuẩn bị & Tích hợp Trợ lý AI RAG (`AI-002`, `AI-003`)
- **Mục tiêu:** Triển khai Trợ lý hỏi đáp chỉ đọc trên `LIB-005` + `TAX-005` trước, sau đó mở rộng nguồn `Tệp của tôi` (opt-in từng tệp + version).
- **Mã chức năng liên quan:** `AI-002`, `AI-003` (kèm liên kết `LIB-006..013`).
- **File / Module dự kiến thay đổi:**
  - Infra: Chuyển image DB sang `pgvector/pgvector:pg16`.
  - BE: Module `com.accoffice.ai` (Chunker, Hybrid Search RRF, SSE Controller, Citation Verifier, Daily Quota).
  - FE: Chat drawer/page riêng với SSE streaming reader (`AbortController`) + mở nguồn trích dẫn `[1]`.
- **Phụ thuộc:** Hoàn thành Giai đoạn 2–4 (đặc biệt `file_versions` và sự kiện thu hồi quyền tức thì); PO chốt chính sách gửi dữ liệu ra mô hình ngoài.
- **Rủi ro:** Rò rỉ tài liệu mật/cá nhân khi tìm kiếm hoặc bịa citation.
- **Migration cần thiết:** `V10__ai_rag_foundation.sql` (cài `vector`, `pg_trgm`, 9 bảng `ai_*`).
- **Test cần viết:** Đủ 20 ca chức năng/bảo mật và bộ đo 100 câu trong `Acceptance-AI.md` + ca `19`–`20` trong `Acceptance-Personal.md`.
- **Điều kiện hoàn thành:** Đạt ngưỡng bộ đo 100 câu (**0 vi phạm quyền**, p95 ≤ 5s ý đầu / ≤ 20s toàn câu).
- **Điều kiện nghiệm thu:** Nghiệm thu theo `Acceptance-AI.md`.
- **Rollback:** Tắt module `ai` qua cấu hình; không ảnh hưởng tới bất kỳ nghiệp vụ kế toán MVP nào.
