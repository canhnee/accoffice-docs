# Danh sách nợ kỹ thuật (Technical Debt)

Tổng hợp toàn bộ nợ kỹ thuật phát hiện qua rà soát `accoffice-backend`, `accoffice-frontend` và `V1–V6` (tách bạch giữa code trên `main` và code local chưa commit).

---

## 1. Mức độ Nghiêm trọng (Critical)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-01** | **Bug SQL cột `internal` thay vì `is_internal`** *(Local)* | `FileService.java` (`listFolders`, `search`) | Bảng `files` (`V1__init_core.sql`) đặt tên cột là `is_internal`, nên gọi `/api/files/search` hoặc `/api/files/folders` sẽ lỗi 500 `column "internal" does not exist`. **Phải sửa trước khi merge.** |
| **TD-02** | **Tự động upload tệp PDF trái SRS & mất file khi rollback** *(Local)* | `PdfWorkspace.tsx`, `signingHistoryApi.ts`, `SigningHistoryController.java` (`create`, `clearAll`), `V5__signing_history.sql` | (1) `PdfWorkspace.tsx` tự đẩy mọi kết quả PDF lên MinIO trái với `SRS-SIGN` (client-side) và `LIB-011` (opt-in), gây treo UI lúc upload.<br>(2) `clearAll()` xóa MinIO **trước** `deleteAllInBatch`, nếu DB rollback thì mất trắng file vật lý.<br>(3) Tự giữ `minio_key` riêng ngoài `files`, không có quota hay xóa tệp quá top 50. **Ngừng tự động upload và chuyển sang dùng `file_id` của nền tảng `storage`.** |
| **TD-03** | **Khóa JWT fallback cứng trong `application.yml`** *(Local)* | `source/accoffice-backend/src/main/resources/application.yml` | Bản local đổi fallback `app.jwt.secret` từ `${random.uuid}` sang chuỗi cứng `accoffice-dev-jwt-secret-key-...`. Nếu môi trường triển khai quên cấu hình `JWT_SECRET`, kẻ tấn công có thể giả mạo JWT. **Chỉ dùng fallback cứng trong profile `dev`, production phải bắt buộc fail-fast khi thiếu `JWT_SECRET`.** |

---

## 2. Mức độ Cao (High)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-04** | **Batch rollback trong `FileService.cleanup()`** *(`main`)* | `FileService.java` (`cleanup()`) | Vòng lặp xóa 100 object MinIO nằm trong cùng 1 `@Transactional`. Nếu object thứ 50 lỗi, cả batch DB rollback dù 49 object trước đã xóa trên MinIO. **Tách giao dịch xóa từng item hoặc ghi trạng thái lỗi/backoff mà không rollback các item đã xóa xong.** |
| **TD-05** | **Rủi ro orphan object ở `FileService.complete()` và `TemplateController.publish()`** *(`main`)* | `FileService.java` (`complete`), `TemplateController.java` (`publish`) | `complete()` chạy `verifyAndCopy` sang `library/<uuid>` bên trong `@Transactional`: nếu commit DB thất bại, object đích mồ côi vì `library_cleanup` chỉ giữ `staging/...`. `publish()` không có outbox nếu `deleteObject` bù lỗi thất bại. **Đưa key đích vào cơ chế đối chiếu/outbox khi bắt đầu copy.** |
| **TD-06** | **Test E2E Playwright lệch với thay đổi local** *(Local)* | `tests/library_editor.py`, `tests/word_print.py` | Cả 2 file test vẫn gán `sessionStorage.setItem('accoffice_token', ...)` (local đã đổi sang `localStorage`) và `library_editor.py` vẫn mock `/api/files?section=` + `/api/articles` cũ. **Cập nhật test song song khi chốt thiết kế Auth/Library.** |
| **TD-07** | **Lưu access/refresh token ở `localStorage`** *(Local)* | `httpClient.ts` (`setSessionTokens`) | Chuyển từ `sessionStorage` sang `localStorage` giúp giữ phiên đa tab nhưng tăng bề mặt phơi nhiễm nếu xảy ra XSS. **Cần rà soát chặt CSP/sanitization (đặc biệt `Markdown`, `docx-preview`) hoặc chuyển refresh token sang `HttpOnly` cookie ở pha harden bảo mật.** |

---

## 3. Mức độ Trung bình (Medium)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-08** | **Thiếu `CHECK` constraints trong `V1–V6`** | `V1__init_core.sql` → `V6__auth_refresh_tokens.sql` | Chưa có check `size >= 0`, `role IN ('USER','ADMIN')`, `category IN (...)` ở tầng DB. **Bổ sung ở `V7+` cho các cột/bảng mới và hiện hữu.** |
| **TD-09** | **Bảng chết chưa sử dụng (`mst_history`, `signing_links`)** | `V1__init_core.sql` | Đã tạo trong schema từ V1 nhưng chưa có entity/repository/service. **Đánh dấu rõ: `signing_links` giữ cho Đợt 5 (`SIGN-001`), `mst_history` xem xét bỏ hoặc dùng nếu cần lịch sử tra MST.** |
| **TD-10** | **`TemplateController` thiếu `PUT`/`DELETE` và gọi thẳng MinIO + SQL** | `TemplateController.java`, `Workspace.tsx` | Admin chưa sửa cấu hình hoặc xóa mẫu đã công bố; chưa chọn lại nhà cung cấp cũ. **Chuyển qua `storage` và bổ sung `PUT`/`DELETE /api/templates/{id}`.** |
| **TD-11** | **`ensureBucketExists()` tạo network RTT thừa** *(Local)* | `MinioStorageService.java` (`putBytes`) | Gọi `bucketExists` trước mọi lần `putBytes`. **Kiểm tra 1 lần lúc startup hoặc cache boolean trong service.** |
| **TD-12** | **Bundle Frontend lớn & nén ZIP trùng lặp** | `vite build` output (`PdfWorkspace` ~916 kB, `index` ~523 kB); `PdfWorkspace.tsx` (`PdfToPngPanel`) | Chunk chính vượt 500 kB; `PdfToPngPanel` nén ZIP lại lần 2 khi người dùng bấm Tải về. **Cache Blob ZIP đã tạo và tách `manualChunks` (`pdf-lib`, `docxtemplater`, `react-markdown`) trong `vite.config.ts`.** |

---

## 4. Mức độ Thấp (Low)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-13** | **File placeholder dư thừa** | `source/accoffice-frontend/src/engines/pdf/pdfToolkit.ts` | Chỉ chứa `export const PDF_TOOLS_READY = true`, đã bị thay thế bởi `pdfTools.ts`. **Xóa ở đợt dọn dẹp tiếp theo.** |
| **TD-14** | **Thiếu integration test cho API mới** | `AccountIntegrationTest.java` | Chưa test tự động cho `/api/templates`, `/api/files/search`, `/api/files/folders`, `/api/articles/search`, `/api/auth/refresh`. **Bổ sung theo `Regression-Test-Plan.md`.** |
