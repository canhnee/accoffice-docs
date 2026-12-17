# Kiến trúc hệ thống (System Architecture)

Tài liệu này định nghĩa kiến trúc mục tiêu **Modular Monolith** cho AccOffice dựa trên hạ tầng hiện có (`React 19 + TypeScript + Vite`, `Java 17 + Spring Boot 3.4.2`, `PostgreSQL 16 + Flyway`, `MinIO`).

## 1. System Context Diagram

```mermaid
flowchart LR
    U["Kế toán (USER)"] --> APP["AccOffice Web SPA + Backend"]
    A["Quản trị viên (ADMIN)"] --> APP
    S["Người nhận liên kết ký (tương lai)"] -.->|"Mở link ký TTL"| APP

    APP --> DB[("PostgreSQL 16")]
    APP --> OBJ[("MinIO Object Storage")]
    APP -->|"GET /v2/business/{mst}"| VQR["VietQR API (TAX-004 DN)"]
    U -.->|"Mở tab ngoài nhập CAPTCHA"| TCT["Cổng Cục Thuế (TAX-004 CN)"]
    APP -.->|"Kỳ vọng Đợt 5"| CA["Nhà cung cấp Chữ ký số / USB Token"]
    APP -.->|"Kỳ vọng Đợt 6"| MS["MS-Invoice API (INV-001..003)"]
    APP -.->|"Kỳ vọng sau MVP"| LLM["Embedding & LLM Service (AI-002..003)"]
```

## 2. Component Diagram

Kiến trúc mục tiêu chuẩn hóa mô hình **Modular Monolith** có ranh giới module rõ ràng, trong đó **Core Storage Platform (`storage`)** là lớp nền dùng chung cho `library`, `document`, `signing`, `einvoice` và `ai`.

```mermaid
flowchart TB
    subgraph FE["Frontend — React 19 SPA (Vite)"]
        FE_SHELL["AppShell, Auth & CommandPalette"]
        FE_TAX["TAX & Engines (VAT, UnitPrice, Difference, MST, BHXH)"]
        FE_LIB["LIB (Kho chung, Kho cá nhân tương lai, Hướng dẫn)"]
        FE_DOC["DOC & docxEngine (Word Template, Hợp đồng, Preview A4)"]
        FE_SIGN["SIGN & pdfTools (5 công cụ PDF client-side, Ký số)"]
        FE_INV["INV (Hóa đơn điện tử — Đợt 6)"]
        FE_AI["AI Chat Panel (Tương lai)"]
    end

    subgraph BE["Backend — Spring Boot 3.4.2 Modular Monolith"]
        SEC["Security Filter & JWT / Auth Session"]
        MOD_AUTH["auth"]
        MOD_ADM["admin (Users, ActivityLog, Settings)"]
        MOD_TAX["tax (MST, BHXH, Packages)"]
        MOD_STORE["storage (Nền tảng lưu trữ lõi, Quota, Outbox Cleanup)"]
        MOD_LIB["library (Kho tệp & Hướng dẫn)"]
        MOD_DOC["document (Templates)"]
        MOD_SIGN["signing (Signing Links, Lịch sử thao tác)"]
        MOD_INV["einvoice (MS-Invoice Adapter)"]
        MOD_AI["ai (RAG Orchestrator — Tương lai)"]
    end

    subgraph INFRA["Hạ tầng hiện có (Docker Compose)"]
        PG[("PostgreSQL 16 + Flyway")]
        MINIO[("MinIO (Bucket: accoffice-files)")]
    end

    FE -->|"REST JSON / Stream qua /api"| SEC
    FE_LIB -->|"Presigned PUT trực tiếp"| MINIO
    SEC --> MOD_AUTH
    SEC --> MOD_ADM
    SEC --> MOD_TAX
    SEC --> MOD_LIB
    SEC --> MOD_DOC
    SEC --> MOD_SIGN
    SEC --> MOD_INV
    SEC --> MOD_AI

    MOD_LIB --> MOD_STORE
    MOD_DOC --> MOD_STORE
    MOD_SIGN --> MOD_STORE
    MOD_INV --> MOD_STORE
    MOD_AI --> MOD_STORE

    MOD_AUTH --> PG
    MOD_ADM --> PG
    MOD_TAX --> PG
    MOD_STORE --> PG
    MOD_STORE --> MINIO
```

## 3. Lý do chọn Modular Monolith & Đánh giá hạ tầng hiện có

### 3.1. Vì sao giữ Modular Monolith (không thêm Microservices, Kafka, Redis, Vector DB riêng)
- **Quy mô dự án:** Hệ thống công cụ kế toán nội bộ cho đội ngũ quy mô vừa và nhỏ; độ phức tạp nằm ở nghiệp vụ kế toán, phân quyền tài liệu và nhất quán dữ liệu giữa PostgreSQL và MinIO chứ không phải lưu lượng hàng chục nghìn request/giây.
- **Chi phí vận hành:** Microservices, Kafka hay Redis sẽ làm tăng gấp nhiều lần độ phức tạp triển khai (`docker-compose.yaml` và k8s gitops), giám sát giao dịch phân tán và debug mà chưa mang lại lợi ích tương xứng.
- **Tính nguyên tử giao dịch:** Đặt toàn bộ module nghiệp vụ trong cùng Spring Boot process và cùng PostgreSQL instance cho phép dùng `@Transactional` nội bộ (kết hợp hàng chờ outbox `library_cleanup` và `SELECT ... FOR UPDATE` cho quota) để đảm bảo nhất quán dữ liệu đơn giản và tin cậy.

### 3.2. Đánh giá PostgreSQL 16 và MinIO hiện tại
- **PostgreSQL 16 (`postgres:16-alpine`):** Đáp ứng tốt toàn bộ dữ liệu quan hệ, JSONB (`fields_json`, `system_settings`), phân trang `LIMIT/OFFSET`, khóa hàng `FOR UPDATE SKIP LOCKED` cho background cleanup, và mở rộng `pg_trgm` cho tìm kiếm văn bản.
  - *Lưu ý chuẩn bị AI RAG:* Image `postgres:16-alpine` mặc định **chưa cài sẵn extension `pgvector`**. Khi bước vào giai đoạn triển khai `AI-002`/`AI-003`, chỉ cần chuyển sang image PostgreSQL có `pgvector` (ví dụ `pgvector/pgvector:pg16`) trên cùng PostgreSQL server mà không cần dựng một Vector Database độc lập.
- **MinIO (`minio/minio:latest`):** Đáp ứng hoàn chỉnh bài toán lưu trữ tệp lớn (lên tới 5 GiB qua presigned PUT trực tiếp từ trình duyệt), hỗ trợ `copyObject` có điều kiện `matchETag` (`MinioStorageService.verifyAndCopy`) và bucket private qua backend proxy.
- **Điểm nghẽn cần lưu ý ở hạ tầng triển khai:**
  - `application.yml` hiện cấu hình `spring.servlet.multipart.max-file-size: 50MB`. Mọi luồng upload tệp người dùng/tệp lớn cần ưu tiên đi qua **presigned PUT trực tiếp lên MinIO** thay vì đẩy qua RAM của Spring Boot (`byte[]`).
  - Lập lịch dọn dẹp `@Scheduled` hiện chạy trong process backend; nếu sau này chạy nhiều replica backend trên Kubernetes, bảng outbox cần giữ nguyên cơ chế `FOR UPDATE SKIP LOCKED` như `FileService.cleanup()` đang làm.
