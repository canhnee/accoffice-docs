# Đặc tả API (API Specification)

Tài liệu tổng hợp **toàn bộ API hiện tại** (tách bạch giữa code đã merge trên `main` và thay đổi local chưa commit) và **API dự kiến** cho nền tảng lưu trữ dùng chung, hoàn thiện `DOC`, `SIGN`, `INV` và `AI`.

**Quy ước chung:**
- Base path: `/api`
- Format JSON chuẩn: thành công `{ "ok": true, "data": ... }`; lỗi `{ "ok": false, "code": "...", "message": "..." }` (trừ luồng stream binary `/content`, `/original` và SSE `/messages`).
- Xác thực: `Authorization: Bearer <accessToken>` (trừ `/api/auth/login`, `/api/auth/refresh`, `/api/signing/public/**`).

---

## 1. Danh mục API hiện tại (`main` + Local chưa commit)

### 1.1. Auth, Admin & Tax (Đã có trên `main` + bổ sung local)

| Method & Endpoint | Mục đích | Auth / Quyền | Request / Params | Response & HTTP Status | Trạng thái |
|---|---|---|---|---|---|
| `POST /api/auth/login` | Đăng nhập & cấp phiên | Public | `{ username, password }` | `200` (`accessToken`, `user`; local thêm `refreshToken`), `401`, `403`, `429` | `main` (local sửa DTO) |
| `POST /api/auth/refresh` | Xoay vòng access & refresh token | Public | `{ refreshToken }` | `200` (`accessToken`, `refreshToken`, `user`), `401` | **Local** |
| `POST /api/auth/logout` | Đăng xuất (`?all=true` mọi thiết bị) | Authenticated | Query `all` (`boolean`) | `200` `null`, `401` | `main` |
| `GET /api/auth/me` | Kiểm tra phiên & lấy profile | Authenticated | — | `200` (`id, username, fullName, role`), `401` | `main` |
| `POST /api/auth/change-password` | Đổi mật khẩu & thu hồi mọi phiên | Authenticated | `{ currentPassword, newPassword }` | `200`, `400`, `401` | `main` |
| `GET /api/admin/users`, `POST /api/admin/users`, `PUT /api/admin/users/{id}` | Quản lý tài khoản (`ADM-001`) | `ADMIN` | Body tạo/sửa tài khoản (`PUT` nhận path `id`) | `200`, `400`, `403`, `409` | `main` |
| `GET /api/admin/activity` | Xem nhật ký phân trang (`ADM-003`) | `ADMIN` | `page, size, userId, action, from, to` *(BE mặc định `size=50`; FE gửi `size=15`)* | `200` `PageResponse<ActivityLog>`, `400`, `403` | `main` |
| `GET /api/settings/vat` | Đọc thuế suất VAT mặc định | Authenticated | — | `200` `Integer` (`0/5/8/10`) | `main` |
| `GET/PUT /api/admin/settings` | Cấu hình VAT, gói, pháp nhân (`ADM-005`) | `ADMIN` | `{ vatRate, packages, legalEntities }` | `200`, `400`, `403` | `main` |
| `GET /api/tax/packages` | Đọc bảng giá gói (`TAX-003`, `DOC-005`) | Authenticated | — | `200` `List<Price>` | `main` |
| `GET /api/tax/mst/{mst}` | Tra MST doanh nghiệp qua VietQR (`TAX-004`) | Authenticated | Path `mst` (`10` hoặc `10-3` số) | `200`, `400`, `404`, `429`, `502` | `main` |
| `GET /api/tax/bhxh/provinces` | Danh sách tỉnh/thành phố BHXH | Authenticated | — | `200` `List<Province>` | `main` |
| `GET /api/tax/bhxh` | Danh sách xã/cơ quan theo tỉnh (`TAX-005`) | Authenticated | Query `province` | `200` `List<Commune>` | `main` |
| `POST /api/admin/bhxh/import` | Preview/Commit CSV BHXH (`TAX-006`) | `ADMIN` | Multipart `file, replace, revision?` | `200` `Preview`, `400`, `409` | `main` |

### 1.2. Library, Document, Signing & E-Invoice

| Method & Endpoint | Mục đích | Auth / Quyền | Request / Params | Response & HTTP Status | Trạng thái & Lưu ý |
|---|---|---|---|---|---|
| `GET /api/files/banks` | Danh mục mã ngân hàng | Authenticated | — | `200` `Map<code, name>` | `main` |
| `GET /api/files` | Lấy danh sách tệp theo `section` | Authenticated (lọc `is_internal`) | `section` | `200` `List<FileItemResponse>` | `main` (chỉ giữ tương thích) |
| `GET /api/files/search` | Tìm kiếm & phân trang kho công ty | Authenticated | `section, internal, folder, q, page, size` | `200` `FilePageResponse` | **Local ⚠️ Bug SQL `internal`** |
| `GET /api/files/folders` | Lấy danh sách đường dẫn thư mục | Authenticated | `section, internal` | `200` `List<String>` | **Local ⚠️ Bug SQL `internal`** |
| `POST /api/files/presign` | Cấp URL PUT trực tiếp MinIO (`LIB-002`) | `ADMIN` | `{ section, prefixPath, fileName, mime, size, internal }` | `200` `{ id, objectKey, uploadUrl }`, `400` | `main` |
| `POST /api/files/{id}/complete` | Xác nhận upload & copy sang `library/` | `ADMIN` + `createdBy == actor` | Path `id` | `200` `FileItemResponse`, `403`, `404` | `main` |
| `PATCH /api/files/{id}` & `/folder` | Sửa/di chuyển tệp hoặc cả nhánh thư mục | `ADMIN` | Body `FileLocation` / `FolderMove` | `200`, `400`, `404` | `main` |
| `GET /api/files/{id}/download-url` | Kiểm tra quyền đọc & trả đường dẫn tải | Authenticated (`readable`) | Path `id` | `200` `{ url: "/api/files/{id}/content" }`, `403`, `404` | `main` |
| `GET /api/files/{id}/content` | Tải stream nhị phân tệp | Authenticated (`readable`) | Path `id` | `200` stream, `403`, `404` | `main` |
| `DELETE /api/files/{id}` | Xóa tệp hoặc hủy upload (`?cancel=true`) | `ADMIN` | Query `cancel` | `200`, `404`, `409` | `main` |
| `GET /api/articles` | Lấy toàn bộ bài hướng dẫn (nặng) | Authenticated | — | `200` `List<Article>` | `main` |
| `GET /api/articles/search` | Tìm & phân trang danh sách bài nhẹ | Authenticated | `q, page, size` | `200` `ArticlePage` (`Summary`) | **Local** |
| `GET /api/articles/{id}` | Lấy chi tiết 1 bài (`bodyMarkdown`) | Authenticated | Path `id` | `200` `Article`, `404` | **Local** |
| `POST /api/articles[/{id}]`, `DELETE` | Tạo/sửa/xóa bài hướng dẫn | `ADMIN` | `{ title, bodyMarkdown }` | `200`, `400`, `403`, `404` | `main` |
| `GET /api/templates`, `/entities`, `/{id}/original` | Đọc mẫu Word, pháp nhân A, file gốc | Authenticated | Path `id` | `200` JSON hoặc `byte[]`, `404` | `main` |
| `POST /api/templates` | Kiểm tra `.docx` & công bố mẫu | `ADMIN` | Multipart `config` (JSON) + `file` | `200` `Template`, `400` | `main` (thiếu `PUT/DELETE`) |
| `GET /api/signing/health` | Trạng thái module `signing` | Authenticated | — | `200` `{ module, status }` | `main` (stub) |
| `GET /api/signing/history` | Lấy tối đa 50 mục lịch sử PDF gần nhất | Authenticated (`actor.id()`) | — | `200` `List<HistoryItem>` | **Local (Cần refactor)** |
| `POST /api/signing/history` | Tạo mục lịch sử & tự upload blob tới 50 MB | Authenticated (`actor.id()`) | Multipart `tool, filename, detail, file?` | `200` `HistoryItem`, `400` | **Local ⚠️ Mâu thuẫn SRS-SIGN & LIB-011** |
| `PATCH /api/signing/history/{id}` | Đổi tên hiển thị mục lịch sử | Authenticated (`userId == actor.id()`) | `{ filename }` | `200` `HistoryItem`, `400`, `404` | **Local (Cần refactor)** |
| `GET /api/signing/history/{id}/content` | Tải tệp từ lịch sử xử lý PDF | Authenticated (`userId == actor.id()`) | Path `id`, query `filename?` | `200` stream, `404` | **Local (Cần refactor)** |
| `DELETE /api/signing/history/{id}` | Xóa 1 mục lịch sử & object MinIO | Authenticated (`userId == actor.id()`) | Path `id` | `200` `null`, `404` | **Local (Cần refactor)** |
| `DELETE /api/signing/history` | Xóa toàn bộ lịch sử PDF của tài khoản | Authenticated (`actor.id()`) | — | `200` `null` | **Local (Cần refactor)** |
| `GET /api/einvoice/tk01` | Stub tra TK01-MS | Authenticated | Query `code` | `200` `READY_TO_IMPLEMENT` | `main` (stub) |

---

## 2. Đặc tả API dự kiến (To-Be)

### 2.1. Đề xuất mở rộng quản trị mẫu `DOC` (`DOC-003`)

> **Phân biệt phạm vi:** `SRS-DOC` không yêu cầu bắt buộc sửa/xóa mẫu đã công bố, nên hai endpoint dưới đây là **đề xuất mở rộng kỹ thuật** phục vụ vận hành và cần Product Owner xác nhận trước khi triển khai.

| Method & Endpoint | Mục đích | Quyền | Request & Validation | Response & Lỗi |
|---|---|---|---|---|
| `PUT /api/templates/{id}` | Sửa tên, loại, nhà cung cấp, `fields_json` của mẫu (không cần upload lại `.docx`) | `ADMIN` | `{ name, category: FORM\|CONTRACT, provider, fields[] }` (validate key duy nhất, cấm tên biến hệ thống) | `200` `Template`, `400`, `403`, `404` |
| `DELETE /api/templates/{id}` | Xóa mẫu Word & đưa object MinIO vào `library_cleanup` | `ADMIN` | Path `id` | `200` `null`, `403`, `404` |

### 2.2. Nền tảng Lưu trữ cá nhân (`LIB-006..013`) — Thống nhất theo [SRS-LIB-Personal.md](../srs/SRS-LIB-Personal.md#8-api-kho-cá-nhân)

**Quy ước chung kho cá nhân:**
- Phiên hết hạn trả `401`; thiếu quyền quản trị trả `403`; không tìm thấy hoặc không sở hữu tệp/thư mục trả **cùng mã `404`** (chống lộ ID).
- Xung đột phiên bản, hạn mức, trùng tên hoặc trạng thái không hợp lệ trả `409` kèm mã nguyên nhân.
- Giới hạn mỗi tệp tối đa `5 GiB` (trừ cấu hình riêng), hỗ trợ `Idempotency-Key` cho tạo phiên upload và xác nhận giao dịch.

| Method & Endpoint | Mục đích | Quyền | Request & Validation | Response & Concurrency / Status |
|---|---|---|---|---|
| `GET /api/me/storage` | Thống kê dung lượng & hạn mức (`LIB-008`) | Authenticated (`owner`) | — | `200` `{ quotaBytes, usedBytes, reservedBytes, remainingBytes, breakdown: { docs, drafts, generated, temp, trash } }` |
| `GET /api/me/folders`, `POST /api/me/folders`, `PATCH /api/me/folders/{id}` | Liệt kê cây, tạo thư mục rỗng, đổi tên/di chuyển thư mục cùng chủ (`LIB-007`) | Authenticated (`owner`) | `{ parentId?, name }` (cấm `/`, `..`, trùng tên cùng cha; cấm chuyển vào con cháu) | `200` `FolderDto`, `400`, `404` (nếu không sở hữu), `409` (trùng tên / vòng lặp) |
| `GET /api/me/files` | Tìm kiếm & phân trang tệp cá nhân (`status = READY\|TEMPORARY`) | Authenticated (`owner`) | `folderId?, status?, q?, page, size` | `200` `PageResponse<PersonalFileDto>` |
| `POST /api/me/uploads` | Tạo upload session & giữ chỗ quota nguyên tử (`LIB-007`, `008`, `011`) | Authenticated (`owner`) | Header `Idempotency-Key`; Body `{ folderId?, fileName, mime, size (<= 5 GiB), retention: PERMANENT\|TEMPORARY, sourceModule?, conflictPolicy: RENAME\|FAIL }` | `200` `{ uploadId, uploadUrl, fileId, expiresAt }`. Lock `storage_quotas FOR UPDATE`; trả `409` nếu thiếu quota (`needFreeBytes`) hoặc trùng tên khi `FAIL`. |
| `POST /api/me/uploads/{id}/complete` | Xác nhận upload lên MinIO (`verifyAndCopy`) & chốt dung lượng | Authenticated (`owner`) | Path `id` (`uploadId`) | `200` `PersonalFileDto` (kèm `versionNo = 1`), `404`, `409` (size/ETag không khớp hoặc phiên hết hạn) |
| `DELETE /api/me/uploads/{id}` | Hủy upload dở & trả `reserved_bytes` | Authenticated (`owner`) | Path `id` (`uploadId`) | `200`, `404` |
| `GET /api/me/files/{id}/content`, `PATCH /api/me/files/{id}` | Xem/tải qua backend, đổi tên/đổi thư mục/giữ lại từ tệp tạm (`LIB-006`, `007`, `010`) | Authenticated (`owner`) | `PATCH`: `{ folderId?, name?, keepPermanent?: boolean }` | `200`, `404` (nếu không phải `owner`), `409` (trùng tên / trạng thái không hợp lệ) |
| `POST /api/me/trash` | Đưa tệp hoặc cây thư mục đang hoạt động vào thùng rác 30 ngày (`LIB-009`) | Authenticated (`owner`) | `{ fileIds?: number[], folderIds?: number[] }` | `200` `{ movedFiles, movedFolders }`, `404`, `409` |
| `GET /api/me/trash`, `POST /api/me/trash/{id}/restore`, `DELETE /api/me/trash/{id}` | Xem thùng rác, khôi phục về thư mục hợp lệ, xóa vĩnh viễn (`LIB-009`) | Authenticated (`owner`) | `restore`: `{ targetFolderId?, conflictPolicy: RENAME\|FAIL }` | `200`, `404`, `409` (cha đã mất hoặc trùng tên) |
| `POST /api/me/cleanup/preview`, `POST /api/me/cleanup/confirm` | Xem trước & xác nhận dọn tệp tạm/thùng rác an toàn (`LIB-010`) | Authenticated (`owner`) | `preview`: `{ scope }`; `confirm`: `{ confirmationToken }` | `preview`: `200` `{ confirmationToken, expiresAt, items: [{ fileId, version, size }], estimatedFreedBytes }`; `confirm`: `200` `{ deletedCount, actualFreedBytes, failedItems[] }`; `409` nếu phạm vi hoặc version thay đổi |
| `POST /api/me/publications`, `GET /api/me/publications`, `DELETE /api/me/publications/{id}` | Gửi, xem danh sách và rút yêu cầu công bố bản sao ra kho chung (`LIB-012`) | Authenticated (`owner`) | `{ fileId, targetSection: SHARED\|INTERNAL, targetPrefix, reason }` | `200`, `400`, `404`, `409` (đã có yêu cầu chờ cho cùng version hoặc tệp là tạm/thùng rác) |
| `GET /api/admin/storage`, `PUT /api/admin/storage/{userId}/quota` | Thống kê dung lượng toàn hệ thống (không trả nội dung tệp) và đặt hạn mức ngoại lệ (`LIB-008`) | `ADMIN` | `PUT`: `{ quotaBytes }` (`>= 0`) | `200`, `400`, `403`, `404` |
| `GET /api/admin/storage/publications`, `POST /api/admin/storage/publications/{id}/decision` | Xem hàng chờ & duyệt/từ chối đúng phiên bản đã gửi (`LIB-012`) | `ADMIN` | `{ approve: boolean, reason? }` | `200`, `403`, `404`, `409` (bản nguồn đổi version/xóa/tài khoản khóa) |
| `POST /api/admin/storage/transfers/preview`, `POST /api/admin/storage/transfers/confirm` | Xem trước & xác nhận bàn giao gắn chặt danh sách `(fileId, version)` (`LIB-013`) | `ADMIN` | `preview`: `{ fromUserId, toUserId, fileIds[], reason }`; `confirm`: `{ previewToken, retryFailedOnly?: boolean }` | `preview`: `200` `{ previewToken, expiresAt, items: [{ fileId, version, size, relativePath }], totalBytes, receiverRemainingBytes }`; `confirm`: `200` `{ succeeded[], failed[] }`; `400`, `403`, `409` (hết hạn token, đổi version/quyền/quota) |

### 2.3. AI Core đã bổ sung trên nhánh PROMPT 04 (`AI-001..003`)

Bảng API đề xuất cũ bên dưới chỉ làm tài liệu tham chiếu; endpoint đang triển khai, payload, quyền và giới hạn được ghi trong [AI-Core-Architecture.md](AI-Core-Architecture.md#endpoint-map). Chưa chạy kiểm thử tích hợp backend.

| Method & Endpoint | Mục đích | Quyền | Request / Response | Status |
|---|---|---|---|---|
| `GET/POST /api/ai/conversations` & `DELETE /{id}` | Danh sách, tạo mới, xóa hội thoại riêng (`AI-002`) | Authenticated (`owner`) | `POST`: `{ title?, scope: AUTO\|GUIDES\|BHXH }` | `200`, `404` |
| `POST /api/ai/conversations/{id}/messages` | Gửi câu hỏi (tối đa 4.000 ký tự) & stream SSE đã kiểm chứng nguồn | Authenticated (`owner`) | `{ requestId, question, scope, personalFileRefs?: [{fileId, version}] }` → SSE events: `status`, `answer`, `sources`, `done`, `error` | `200` (SSE), `400`, `404`, `429` (hết lượt ngày) |
| `POST /api/ai/messages/{id}/stop` & `/feedback` | Dừng sinh câu trả lời hoặc gửi phản hồi (`Sai nguồn`/`Thiếu bước`/`Đã giải quyết`) | Authenticated (`owner`) | `{ type, note? }` | `200`, `404` |
| `GET /api/ai/messages/{id}/sources/{ref}` | Mở đoạn trích dẫn `[1]` kèm kiểm tra quyền thời điểm mở | Authenticated (`owner` + quyền đọc nguồn) | Path `id, ref` | `200`, `403`, `404` |
| `GET /api/admin/ai/sources`, `POST /articles/{id}/toggle`, `POST /reindex` | Chọn bài `LIB-005` cho AI & kích hoạt lập chỉ mục idempotent | `ADMIN` | `{ enabled, version }` | `200`, `403`, `409` |
