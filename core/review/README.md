# Đánh giá kiến trúc & Gap Analysis (Review)

Thư mục này tổng hợp kết quả rà soát đối chiếu toàn bộ mã nguồn (`accoffice-backend`, `accoffice-frontend`), cơ sở dữ liệu (`V1–V6`) và tài liệu SRS hiện hành tính đến ngày **17/12/2026**.

## 1. Tóm tắt kết quả rà soát (48 chức năng)

### 1.1. 38 chức năng MVP (theo `Feature-Catalog.csv` & `MVP-Scope.md`)

| Nhãn kỹ thuật | Ý nghĩa | Số lượng (trên `main`) | Danh sách mã |
|---|---|---:|---|
| `MATCH` | Đáp ứng đặc tả & luồng nghiệp vụ | **21** | `AUTH-001, 003, 004, 005` (4), `DASH-001, 002, 003` (3), `ADM-001, 003, 005` (3), `TAX-001, 002, 003, 005, 006` (5), `LIB-001, 002, 004, 005` (4), `DOC-001, 002, 004, 005, 006` *(lưu ý ở local)* — **Cụ thể chi tiết tại bảng bên dưới** |
| `PARTIAL` | Đáp ứng một phần | **4** | `TAX-004`, `LIB-003`, `DOC-003`, `SIGN-007` |
| `MISSING` | Chưa triển khai (mới có khung/stub) | **6** | `SIGN-001, 002`, `INV-001, 002, 003, 004` |
| `CONFLICT` | Code và đặc tả mâu thuẫn | **0** trên `main` *(**4** nếu tính local `SIGN-003..006` tự động upload + bug `LIB`)* | Xem cột Local chưa commit trong [Gap-Analysis.md](Gap-Analysis.md) |
| `REFACTOR` | Cần cải tổ kiến trúc | — | Gắn kèm cho `DOC-002/003` (qua `TemplateController`), `LIB` cleanup và `SIGN` local |

*Lưu ý đếm chính xác trong 38 mã MVP (trạng thái trên `main` trước các thay đổi local chưa commit):*
- **`MATCH` (28 mã):** `AUTH` (4), `DASH` (3), `ADM` (3), `TAX` (5: `001, 002, 003, 005, 006`), `LIB` (4: `001, 002, 004, 005`), `DOC` (5: `001, 002, 004, 005, 006`), `SIGN` (4: `003, 004, 005, 006`).
- **`PARTIAL` (4 mã):** `TAX-004` (thiếu tra cứu cá nhân tự động), `LIB-003` (thiếu bộ 40 tệp ngân hàng thật), `DOC-003` (thiếu API sửa/xóa mẫu & chọn lại nhà cung cấp), `SIGN-007` (mới hỗ trợ `.docx` qua in A4, chưa hỗ trợ `.doc`/`.odt`).
- **`MISSING` (6 mã):** `SIGN-001`, `SIGN-002`, `INV-001`, `INV-002`, `INV-003`, `INV-004`.
- **Cảnh báo ở code local chưa commit:** Bản local hiện có **bug SQL nghiêm trọng** ở `FileService.java` (viết cột `internal` thay vì `is_internal` làm lỗi `/api/files/search` & `/folders`) và **mâu thuẫn `SRS-SIGN` + `LIB-011`** ở `PdfWorkspace.tsx` + `SigningHistoryController.java` (tự động upload mọi file PDF xử lý lên MinIO).

### 1.2. 10 chức năng mở rộng ngoài MVP (`LIB-006..013` & `AI-002..003`)
- **`LIB-006..013` (8 mã):** `MISSING` (chưa triển khai nền tảng kho cá nhân; riêng `SigningHistoryController` local tạo một phần lưu trữ cá nhân nhưng sai kiến trúc nên cần `REFACTOR` hợp nhất vào `storage`).
- **`AI-002`, `AI-003` (2 mã):** `MISSING` (chưa triển khai; đã có tài liệu thiết kế và bộ test `Acceptance-AI.md`).

## 2. Danh mục tài liệu Review

| Tài liệu | Nội dung chính |
|---|---|
| [Gap-Analysis.md](Gap-Analysis.md) | Đối chiếu chi tiết từng mã trong 48 chức năng (SRS, BE, FE, DB, API, RBAC, Test, `main` vs local) |
| [Technical-Debt.md](Technical-Debt.md) | Danh sách nợ kỹ thuật phân loại `Critical / High / Medium / Low` kèm bằng chứng cụ thể |
| [Refactoring-Roadmap.md](Refactoring-Roadmap.md) | Kế hoạch triển khai 6 giai đoạn (0 → 5), đầy đủ phụ thuộc, rủi ro, migration, test và rollback |
| [Regression-Test-Plan.md](Regression-Test-Plan.md) | Kế hoạch kiểm thử hồi quy Backend, Frontend, E2E, Bảo mật và Nhất quán DB ↔ MinIO |
