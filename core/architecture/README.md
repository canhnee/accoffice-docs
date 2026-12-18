# Kiến trúc hệ thống AccOffice

## AI Core PROMPT 04

Xem [AI-Core-Architecture.md](AI-Core-Architecture.md) cho bảy sơ đồ và mô tả triển khai Gateway, OCR, Chat, RAG, quyền, V11–V12 và các phần chưa được kiểm chứng.

Thư mục này chứa tài liệu Architecture Review và thiết kế kiến trúc mục tiêu cho AccOffice, đối chiếu giữa hiện trạng triển khai thực tế và bộ đặc tả hiện hành (`MVP 38 chức năng`, mở rộng `LIB-006..013`, định hướng `AI-002..003`).

## 1. Bối cảnh rà soát (Baseline ngày 17/12/2026)

Để đảm bảo tính chính xác, mọi phân tích đều tách bạch rõ **code đã hợp nhất trên nhánh `main`** và **code đang sửa dở ở working tree local chưa commit**:

| Thành phần | Commit `main` | Thay đổi local chưa commit (đáng chú ý) |
|---|---|---|
| `source/accoffice-backend` | `2807beb` | Refresh token + `V6__auth_refresh_tokens.sql`; tìm kiếm phân trang `/files/search`, `/files/folders`, `/articles/search`, `/articles/{id}`; `SigningHistoryController` + `V5__signing_history.sql`; `MinioStorageService.putBytes` |
| `source/accoffice-frontend` | `b79c890` | `httpClient.ts` (`localStorage` + `POST /auth/refresh`); phân trang `Files.tsx` & `Guides.tsx`; gom tab `DocumentsPage.tsx` + `word.ts`; `PdfWorkspace.tsx` + `signingHistoryApi.ts` tự động upload kết quả PDF lên backend; chỉnh sửa nhỏ `Activity.tsx`, `Users.tsx` |
| `docs` | `97eb598` (`main`) | Thư mục mẫu kiểm thử `core/testing/doc-samples/` (local untracked); đợt khắc phục Prompt 01B trên nhánh `docs/architecture-review-remediation` |

## 2. Danh mục tài liệu kiến trúc

| Tài liệu | Nội dung chính |
|---|---|
| [System-Architecture.md](System-Architecture.md) | Kiến trúc mục tiêu Modular Monolith, đánh giá PostgreSQL 16 & MinIO, System Context & Component Diagram |
| [Module-Dependencies.md](Module-Dependencies.md) | Ranh giới module, ma trận phụ thuộc As-Is vs To-Be, quy tắc chống phụ thuộc vòng |
| [Storage-Architecture.md](Storage-Architecture.md) | Nền tảng lưu trữ dùng chung (LIB, DOC, SIGN, INV, AI), đánh giá `SigningHistory` local, quota, vòng đời, MinIO tree |
| [Database-Design.md](Database-Design.md) | Rà soát `V1–V6`, ERD As-Is & To-Be, thiết kế bảng/index/constraint, xử lý đồng thời |
| [Permission-Matrix.md](Permission-Matrix.md) | Ma trận phân quyền RBAC + Ownership + Support Session, quy tắc 401/403/404, Use Case Diagram |
| [API-Specification.md](API-Specification.md) | Danh mục API hiện tại (`main` vs local) và API dự kiến cho nền tảng lưu trữ, DOC, AI |
| [Migration-Strategy.md](Migration-Strategy.md) | Lộ trình Flyway `V5–V6` & `V7+`, backfill dữ liệu cũ, nhất quán DB ↔ MinIO, rollback |
| [AI-Integration-Readiness.md](AI-Integration-Readiness.md) | Mức độ sẵn sàng tích hợp `AI-002`, `AI-003` và liên kết nguồn cá nhân theo `RAG-AccOffice.md` |

## 3. Chỉ mục 14 sơ đồ Mermaid bắt buộc

| STT | Sơ đồ | Vị trí tài liệu | Ghi chú / Liên kết SRS |
|---:|---|---|---|
| 1 | System Context Diagram | [System-Architecture.md](System-Architecture.md#1-system-context-diagram) | Mở rộng từ [SRS-Overview.md](../srs/SRS-Overview.md) |
| 2 | Component Diagram | [System-Architecture.md](System-Architecture.md#2-component-diagram) | Kiến trúc Modular Monolith mục tiêu |
| 3 | Module Dependency Diagram | [Module-Dependencies.md](Module-Dependencies.md#2-module-dependency-diagram) | Quy tắc phụ thuộc 1 chiều |
| 4 | ERD hiện tại (As-Is) | [Database-Design.md](Database-Design.md#2-erd-hiện-tại-as-is) | Bao gồm `V1–V4` (`main`) và `V5–V6` (local) |
| 5 | ERD đề xuất (To-Be) | [Database-Design.md](Database-Design.md#3-erd-đề-xuất-to-be) | Kế thừa & mở rộng [SRS-LIB-Personal.md](../srs/SRS-LIB-Personal.md) |
| 6 | Use Case Diagram theo vai trò | [Permission-Matrix.md](Permission-Matrix.md#1-use-case-diagram-theo-vai-trò) | Khách, Kế toán (`USER`), Admin, Chủ kho |
| 7 | Sequence Diagram Upload / Download | [Storage-Architecture.md](Storage-Architecture.md#41-sequence-diagram-upload-và-download) | Bổ sung luồng chung từ [SRS-LIB-Personal.md](../srs/SRS-LIB-Personal.md) |
| 8 | Sequence Diagram Lưu kết quả DOC, SIGN, INV | [Storage-Architecture.md](Storage-Architecture.md#42-sequence-diagram-lưu-kết-quả-từ-doc-sign-inv) | Cơ chế opt-in theo `LIB-011` |
| 9 | Sequence Diagram Quản lý Quota | [Storage-Architecture.md](Storage-Architecture.md#43-sequence-diagram-quản-lý-quota-và-upload-đồng-thời) | Khóa hàng nguyên tử chống race condition |
| 10 | State Diagram Vòng đời tệp | [Storage-Architecture.md](Storage-Architecture.md#44-state-diagram-vòng-đời-tệp) | Đồng bộ `stateDiagram-v2` trong [SRS-LIB-Personal.md](../srs/SRS-LIB-Personal.md) |
| 11 | Activity Diagram Công bố tài liệu | [Storage-Architecture.md](Storage-Architecture.md#45-activity-diagram-công-bố-tài-liệu-lib-012) | Bản sao độc lập `LIB-012` |
| 12 | Activity Diagram Bàn giao tài liệu | [Storage-Architecture.md](Storage-Architecture.md#46-activity-diagram-bàn-giao-tài-liệu-lib-013) | Chuyển quyền `LIB-013` |
| 13 | Sơ đồ tích hợp AI RAG trong tương lai | [AI-Integration-Readiness.md](AI-Integration-Readiness.md#3-sơ-đồ-tích-hợp-ai-rag-trong-tương-lai) | Liên kết chi tiết tới [RAG-AccOffice.md](../research/RAG-AccOffice.md) |
| 14 | Cây thư mục lưu trữ MinIO | [Storage-Architecture.md](Storage-Architecture.md#5-cây-thư-mục-lưu-trữ-minio) | Phân tách `staging/`, `library/`, `templates/`, `users/` |
