# Kế hoạch kiểm thử hồi quy (Regression Test Plan)

Tài liệu định nghĩa ma trận kiểm thử bắt buộc chạy trước mỗi đợt merge vào `main` và sau khi tái cấu trúc nền tảng lưu trữ.

## 1. Các lớp kiểm thử

| Lớp test | Công cụ & Lệnh chạy | Phạm vi bao phủ |
|---|---|---|
| **Backend Unit Tests** | `mvn test -q` tại `source/accoffice-backend` | `PasswordPolicyTest`, `BootstrapAdminTest`, `BusinessLookupTest`, `SigningHistoryControllerTest` (mở rộng thêm `StorageServiceTest`, `QuotaLockTest`). |
| **Backend Integration Tests** | `TEST_DB_URL=jdbc:postgresql://localhost:5432/accoffice_test mvn test` | `AccountIntegrationTest`:Auth lockout 5→10→15 phút, logout/refresh, RBAC `/api/admin/**`, BHXH import/conflict `409`, Library `is_internal` & `/search` & `/folders`, Articles `/search` & `/{id}`, Templates `POST/PUT/DELETE`, Personal Storage `404` & `409`. |
| **Frontend Unit & Build** | `npm.cmd run build` (`tsc -b && vite build`) + `npm.cmd test` (`tests/tax.test.mjs`) | Kiểu TypeScript toàn app, bundle Vite, các phép tính `vatCalculator`, `unitPriceCalculator`, `difference` (làm tròn nửa lên, `htechvn` formula). |
| **Frontend E2E (Playwright)** | `python tests/tab_navigation.py`, `tests/library_editor.py`, `tests/word_print.py`, `docs/core/testing/browser_check.py` | Giữ state `<Activity>`, điều hướng/responsive `375px` & `1366px`, Upload chọn thư mục/BankSelect/MarkdownEditor, in A4 DOCX không tràn trang. |

---

## 2. Kịch bản kiểm thử trọng tâm cho các vùng rủi ro cao

### 2.1. Bảo mật & Phân quyền (RBAC + Anti-Enumeration)
1. **Kho nội bộ (`LIB-004`):** `USER` gọi `GET /api/files/search?internal=true`, `GET /api/files/folders?internal=true` phải trả rỗng; gọi thẳng `GET /api/files/{id}/content` của tệp nội bộ phải trả `403`.
2. **Kho cá nhân (`LIB-006`, Giai đoạn 3):** User B gọi `GET/PATCH/DELETE` hoặc `download` bằng `fileId` / `folderId` của User A → bắt buộc trả **`404`** (kể cả khi User B là `ADMIN` không có phiên hỗ trợ hợp lệ).
3. **XSS & An toàn tài liệu:** Bài viết Markdown chứa `<script>`, link `javascript:` bị vô hiệu hóa; file `.docx` chứa `vbaProject.bin`, `embeddings/`, `../` bị từ chối `400`; file `.doc` cũ đổi đuôi `.docx` bị chặn sớm với thông báo tiếng Việt.
4. **Refresh Token & JWT Secret (Giai đoạn 0):** Dùng lại `refreshToken` cũ sau khi đã rotate → trả `401` (hoặc thu hồi phiên); profile production không khởi động được nếu thiếu `JWT_SECRET`.

### 2.2. Xử lý đồng thời & Tính nhất quán DB ↔ MinIO
1. **Race condition Quota (`LIB-008`):** 2 request `POST /api/me/uploads` gửi song song với tổng dung lượng vượt `quota_bytes` → 1 request thành công (`200`), 1 request thất bại (`409`), `reserved_bytes` không vượt `quota_bytes`.
2. **Cleanup Batch Fault Tolerance:** Giả lập 1 key trong `library_cleanup` lỗi khi gọi MinIO → các key hợp lệ khác trong cùng chu kỳ vẫn được xóa và đánh dấu xong trên DB, không bị rollback dây chuyền.
3. **Idempotency Upload (`LIB-011`):** Gửi lặp `POST /api/me/uploads` cùng `Idempotency-Key` → không tạo 2 row `files` và không giữ chỗ quota 2 lần.
4. **Công bố & Dọn dẹp xung đột (`LIB-010`, `LIB-012`):** Sửa/xóa bản nguồn sau khi đã bấm `preview` hoặc gửi công bố → thao tác `confirm` / `decision` trả `409 Conflict` yêu cầu xem lại.

---

## 3. Checklist trước khi tạo Merge Request (MR)

- [ ] `git status` không lẫn file tạm, `.env`, `private-notes`, `tsconfig.tsbuildinfo`.
- [ ] Backend `mvn test` pass (cả unit test và integration test trên DB `_test` khi có sửa API/SQL/Migration).
- [ ] Frontend `tsc -b && vite build` và `npm.cmd test` pass 100%.
- [ ] Các Playwright test (`library_editor.py`, `word_print.py`, `tab_navigation.py`) đồng bộ với cơ chế lưu token (`sessionStorage` / `localStorage`) và đường dẫn API hiện hành.
- [ ] Nếu có Flyway migration mới: không chỉnh sửa các file `V1..Vn` đã merge trước đó; đã kiểm tra trên DB có dữ liệu cũ.
