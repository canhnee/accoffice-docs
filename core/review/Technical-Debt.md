# Danh sách nợ kỹ thuật (Technical Debt)

Tổng hợp toàn bộ nợ kỹ thuật phát hiện qua rà soát `accoffice-backend`, `accoffice-frontend` và `V1–V6` (tách bạch giữa code trên `main` và code local chưa commit).

---

## 1. Mức độ Nghiêm trọng (Critical)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-01** | **Bug SQL cột `internal` thay vì `is_internal`** *(Đã xử lý GĐ 0)* | `FileService.java` (`listFolders`, `search`) | Đã sửa toàn bộ 8 vị trí `internal` → `is_internal`, bổ sung tìm kiếm không dấu PostgreSQL và xác minh qua `Phase0StabilizationIntegrationTest` (chờ review MR). |
| **TD-02** | **Tự động upload tệp PDF trái SRS & mất file khi rollback** *(Đã xử lý GĐ 0)* | `PdfWorkspace.tsx`, `signingHistoryApi.ts`, `SigningHistoryController.java`, `V5__signing_history.sql` | Đã tắt hoàn toàn auto-upload `Blob`, chuyển `POST /api/signing/history` sang metadata-only, đưa `DELETE` vào outbox `library_cleanup` trong `@Transactional`, và kiểm chứng bằng `SigningHistoryControllerTest` + Playwright `pdf_no_upload.py` (chờ review MR). Việc hợp nhất `file_id` thực hiện ở GĐ 1 (`V7`). |
| **TD-03** | **Khóa JWT fallback cứng trong `application.yml`** *(Đã xử lý GĐ 0)* | `source/accoffice-backend/src/main/resources/application.yml`, `JwtTokenProvider.java` | Đã bỏ fallback chuỗi cứng ở `application.yml`; `JwtTokenProvider` fail-fast khi thiếu `JWT_SECRET` ở môi trường thật (`DEV_LOGIN_ENABLED=false`) và chỉ sinh khóa ngẫu nhiên runtime ở `dev`/`test` (`FileCleanupTest`). |

---

## 2. Mức độ Cao (High)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-04** | **Batch rollback trong `FileService.cleanup()`** *(Đã xử lý GĐ 0)* | `FileService.java` (`cleanup()`), `MinioStorageService.java` | Đã bỏ `@Transactional` bao trùm network I/O, dùng `TransactionTemplate` cho từng bước ngắn, bỏ qua object đang được tệp hoạt động tham chiếu, xử lý `NoSuchKey`/`NoSuchBucket` idempotent, lỗi 1 object đẩy lùi `remove_after + 10 phút` không dừng batch (`FileCleanupTest`). |
| **TD-05** | **Rủi ro orphan object ở `FileService.complete()` và `TemplateController.publish()`** *(`main`)* | `FileService.java` (`complete`), `TemplateController.java` (`publish`) | `complete()` chạy `verifyAndCopy` sang `library/<uuid>` bên trong `@Transactional`: nếu commit DB thất bại, object đích mồ côi vì `library_cleanup` chỉ giữ `staging/...`. `publish()` không có outbox nếu `deleteObject` bù lỗi thất bại. **Đưa vào GĐ 1 (`Core Storage`).** |
| **TD-06** | **Test E2E Playwright lệch với thay đổi local** *(Đã xử lý GĐ 0)* | `tests/library_editor.py`, `tests/word_print.py`, `tests/pdf_no_upload.py` | Đã đồng bộ sang `localStorage`, `/files/search`, `/files/folders`, `/articles/search`, sửa lỗi `main.tsx` xóa `accoffice_token` khi khởi động, và bổ sung kiểm tra network không gửi file ở công cụ PDF (3/3 pass trên `127.0.0.1:5179`). |
| **TD-07** | **Lưu access/refresh token ở `localStorage`** *(Chờ PO chốt)* | `httpClient.ts` (`setSessionTokens`), `AppShell.tsx` | Giữ phiên đa tab (tối ưu trải nghiệm) nhưng tăng bề mặt phơi nhiễm nếu xảy ra XSS. Đã bổ sung `queryClient.clear()` và reset tab khi logout/đổi tài khoản, nhưng **cần Product Owner quyết định giữ `localStorage` hay chuyển refresh token sang `HttpOnly` cookie / `sessionStorage`**. |

---

## 3. Mức độ Trung bình (Medium)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-08** | **Thiếu `CHECK` constraints trong `V1–V6`** | `V1__init_core.sql` → `V6__auth_refresh_tokens.sql` | Chưa có check `size >= 0`, `role IN ('USER','ADMIN')`, `category IN (...)` ở tầng DB. **Bổ sung ở `V7+` cho các cột/bảng mới và hiện hữu.** |
| **TD-09** | **Bảng chết chưa sử dụng (`mst_history`, `signing_links`)** | `V1__init_core.sql` | Đã tạo trong schema từ V1 nhưng chưa có entity/repository/service. **Đánh dấu rõ: `signing_links` giữ cho Đợt 5 (`SIGN-001`), `mst_history` xem xét bỏ hoặc dùng nếu cần lịch sử tra MST.** |
| **TD-10** | **`TemplateController` thiếu `PUT`/`DELETE` và gọi thẳng MinIO + SQL** | `TemplateController.java`, `Workspace.tsx` | Admin chưa sửa cấu hình hoặc xóa mẫu đã công bố; chưa chọn lại nhà cung cấp cũ. **Chuyển qua `storage` và bổ sung `PUT`/`DELETE /api/templates/{id}`.** |
| **TD-11** | **`ensureBucketExists()` tạo network RTT thừa** *(Đã xử lý GĐ 0)* | `MinioStorageService.java` | Đã cache cờ `volatile boolean bucketReady` sau lần kiểm tra đầu tiên. |
| **TD-12** | **Bundle Frontend lớn & nén ZIP trùng lặp** | `vite build` output (`PdfWorkspace` ~916 kB, `index` ~523 kB); `PdfWorkspace.tsx` (`PdfToPngPanel`) | Chunk chính vượt 500 kB; `PdfToPngPanel` nén ZIP lại lần 2 khi người dùng bấm Tải về. **Cache Blob ZIP đã tạo và tách `manualChunks` (`pdf-lib`, `docxtemplater`, `react-markdown`) trong `vite.config.ts`.** |

---

## 4. Mức độ Thấp (Low)

| ID | Vấn đề | Vị trí cụ thể | Ảnh hưởng & Hướng xử lý |
|---|---|---|---|
| **TD-13** | **File placeholder dư thừa** | `source/accoffice-frontend/src/engines/pdf/pdfToolkit.ts` | Chỉ chứa `export const PDF_TOOLS_READY = true`, đã bị thay thế bởi `pdfTools.ts`. **Xóa ở đợt dọn dẹp tiếp theo.** |
| **TD-14** | **Thiếu integration test cho API mới** *(Đã xử lý phần GĐ 0)* | `Phase0StabilizationIntegrationTest.java`, `FileCleanupTest.java` | Đã bổ sung integration test cho `/files`, `/files/search`, `/files/folders`, `/files/{id}/content`, `/download-url`, `/articles/search`, `/articles/{id}`, `/auth/refresh` & revocation, `SigningHistory` metadata-only & ownership. Còn `/api/templates` `DOC` đóng ở track `DOC`. |
