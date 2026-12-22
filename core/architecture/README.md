# Kiến trúc hệ thống AccOffice

[Phạm vi nghiệp vụ](../requirements/MVP-Scope.md) · [Đặc tả](../srs/SRS-Overview.md)

Các sơ đồ As-Is và To-Be ghi lại đợt thiết kế kho tệp ngày 17/12/2026. Đối chiếu cấu trúc đang dùng với migration trong `source/accoffice-backend/src/main/resources/db/migration`.

## Tài liệu kiến trúc

| Tài liệu | Nội dung chính |
|---|---|
| [Hệ thống](System-Architecture.md) | Thành phần và ranh giới hệ thống |
| [Module](Module-Dependencies.md) | Quan hệ phụ thuộc |
| [Kho tệp](Storage-Architecture.md) | MinIO, hạn mức và vòng đời tệp |
| [Cơ sở dữ liệu](Database-Design.md) | Flyway V1–V26, sơ đồ và ràng buộc |
| [Phân quyền](Permission-Matrix.md) | Vai trò, chủ sở hữu và phiên hỗ trợ |
| [API](API-Specification.md) | Endpoint hiện có và dự kiến |
| [Migration](Migration-Strategy.md) | Nâng cấp, chuyển dữ liệu và rollback |
| [Trợ lý AI](AI-Core-Architecture.md) | OCR, chat và tra cứu tài liệu theo quyền |
| [Thiết kế tích hợp AI](AI-Integration-Readiness.md) | Phương án liên kết nguồn tài liệu |

<a id="3-chỉ-mục-14-sơ-đồ-mermaid-bắt-buộc"></a>

## Sơ đồ kiến trúc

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
