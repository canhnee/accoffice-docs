# Đánh giá kiến trúc & Gap Analysis (Review)

Thư mục này tổng hợp kết quả rà soát đối chiếu toàn bộ mã nguồn (`accoffice-backend`, `accoffice-frontend`), cơ sở dữ liệu (`V1–V6`) và tài liệu SRS hiện hành tính đến ngày **17/12/2026**.

## 1. Tóm tắt kết quả rà soát (48 chức năng duy nhất)

Mỗi mã chức năng được gán **đúng một nhãn chính trên nhánh `main`**. Các vấn đề phát sinh ở **code local chưa commit** và **đề xuất refactor kiến trúc** được tách riêng ở mục cảnh báo để không làm trùng số đếm.

### 1.1. 38 chức năng MVP (trạng thái trên `main`)

| Nhãn kỹ thuật | Ý nghĩa | Số lượng (`main`) | Danh sách mã chi tiết |
|---|---|---:|---|
| `MATCH` | Đáp ứng đặc tả & có bằng chứng kiểm chứng | **22** | `AUTH-001, 003, 004, 005` (4), `DASH-001, 002, 003` (3), `ADM-001, 003, 005` (3), `TAX-001, 002, 003, 005, 006` (5), `LIB-001, 002, 004, 005` (4), `SIGN-004, 005, 006` (3) |
| `PARTIAL` | Đáp ứng một phần | **5** | `TAX-004` (thiếu tra cứu cá nhân tự động), `LIB-003` *(phần mềm đạt & đã check; thiếu dữ liệu 40 tệp NH thật)*, `DOC-003` (thiếu kiểm chứng mẫu thật; phần `PUT/DELETE` là đề xuất mở rộng), `SIGN-003` (thiếu kéo-thả đổi thứ tự), `SIGN-007` (mới hỗ trợ `.docx`, chưa hỗ trợ `.doc`/`.odt`) |
| `UNVERIFIED` | Chưa đủ bằng chứng kiểm thử để kết luận `MATCH` | **5** | `DOC-001, 002, 004, 005, 006` *(thiếu kiểm thử mẫu thật có checkbox, bảng, hợp đồng nhiều trang, tiếng Việt, sửa tay; `word_print.py:32` chỉ kiểm thử `SIGN-007`)* |
| `MISSING` | Chưa triển khai (mới có khung/stub) | **6** | `SIGN-001, 002`, `INV-001, 002, 003, 004` |
| `CONFLICT` | Code và đặc tả mâu thuẫn trên `main` | **0** | — |
| **Tổng MVP** | | **38** | `22 + 5 + 5 + 6 + 0 = 38` mã duy nhất |

### 1.2. 10 chức năng mở rộng ngoài MVP (`LIB-006..013` & `AI-002..003`)

| Nhóm | Số lượng | Trạng thái (`main`) | Ghi chú |
|---|---:|---|---|
| `LIB-006..013` | **8** | `MISSING` | Chưa triển khai nền tảng kho cá nhân; `SigningHistoryController` local tạo một phần lưu trữ cá nhân nhưng sai kiến trúc. |
| `AI-002`, `AI-003` | **2** | `MISSING` | Chưa triển khai; đã có đặc tả và bộ test `Acceptance-AI.md`. |
| **Tổng ngoài MVP** | **10** | **10 `MISSING`** | `38 + 10 = 48` mã toàn bộ |

### 1.3. Cờ cảnh báo riêng trên code local chưa commit & Refactors (không cộng vào bảng 48 mã)

- **`CONFLICT` ở local chưa commit:**
  - `LIB-001`, `LIB-004`: `FileService.search()` và `listFolders()` viết sai tên cột `internal` thay vì `is_internal` (`FileService.java` dòng 63, 66, 113, 116, 159, 162, 170, 182 — đã xác minh qua `EXPLAIN`).
  - `SIGN-003..006`, `LIB-011`: `PdfWorkspace.tsx` + `SigningHistoryController.java` tự động upload mọi file PDF kết quả lên MinIO, trái nguyên tắc client-side của `SRS-SIGN` và opt-in của `LIB-011`.
- **`REFACTOR` kiến trúc cần thực hiện:** `AUTH-001` (JWT secret fallback & `localStorage`), `LIB-002` (`FileService.cleanup()` batch transaction), `DOC-002/003` (gọi `MinioStorageService` trực tiếp thay vì qua `storage`), `SIGN-003..006` (tách `signing_history` khỏi lưu trữ vật lý).

---

## 2. Danh mục tài liệu Review

| Tài liệu | Nội dung chính |
|---|---|
| [Gap-Analysis.md](Gap-Analysis.md) | Đối chiếu chi tiết từng mã trong 48 chức năng (SRS, BE, FE, DB, API, RBAC, Test, `main` vs local) |
| [Technical-Debt.md](Technical-Debt.md) | Danh sách nợ kỹ thuật phân loại `Critical / High / Medium / Low` kèm bằng chứng cụ thể |
| [Refactoring-Roadmap.md](Refactoring-Roadmap.md) | Kế hoạch triển khai theo giai đoạn, ưu tiên Core Storage sau ổn định local và tách nhánh `SIGN`/`INV`/`TAX-004` |
| [Regression-Test-Plan.md](Regression-Test-Plan.md) | Kế hoạch kiểm thử hồi quy (tách test hiện có vs test cần viết mới, rollback, concurrency, AI revocation) |
| [Review-Resolution.md](Review-Resolution.md) | Bảng đối chiếu xử lý 100% các findings (P0, P1, module, chất lượng tài liệu) từ đợt review độc lập |
