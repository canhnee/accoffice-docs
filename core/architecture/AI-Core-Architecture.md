# AI Core AccOffice

**Phạm vi:** AI-001 OCR, AI-002 Chat, AI-003 RAG; đây là phần mở rộng, không cộng vào MVP 38 chức năng.

## Kiến trúc

```mermaid
flowchart LR
  FE[Frontend AccOffice] -->|JWT| API[Spring Boot API]
  API --> OCR[OCR service]
  API --> CHAT[Chat service]
  API --> RAG[Knowledge retrieval]
  OCR --> GATE[AI Gateway client]
  CHAT --> GATE
  RAG --> PG[(PostgreSQL)]
  RAG --> GATE
  API --> USAGE[Quota and usage ledger]
  USAGE --> PG
  GATE -->|OpenAI compatible HTTPS| EXT[Configured AI Gateway]
  DOC[DOC templates] --> OCR
  LIB[LIB-005 published guides] -->|Admin opt-in and versioned index| RAG
  TAX[TAX BHXH directory] -->|Exact database lookup| RAG
```

The gateway owns URL normalization, bearer authentication, model fallback, timeout and bounded retry. It does not assume that a listed model supports vision, embeddings or streaming: the `/models` probe reports model presence only. No provider key is sent to the browser or written to usage records.

## OCR sequence

```mermaid
sequenceDiagram
  actor User
  participant FE as DOC form
  participant API as Backend OCR
  participant GW as AI Gateway
  User->>FE: Select files and consent to external processing
  FE->>API: Multipart, consent, idempotency requestId
  API->>API: Validate size, MIME signature, image pixels and PDF pages
  API->>GW: Send transient image content over HTTPS
  GW-->>API: JSON extraction and actual usage if supplied
  API->>API: Validate fields, reserve/finish quota
  API-->>FE: Editable extraction result
  User->>FE: Review and apply to empty form fields
```

DOC keeps the legacy `/api/templates/ocr-dkkd` route as a compatibility adapter. The shared OCR endpoint is `/api/ai/ocr`; it accepts `documentType`, `consent`, `requestId` and multipart files. DOC lets the user select business registration or identity-card OCR, edit the extracted fields and apply values only to eligible empty fields.

## Chat sequence

```mermaid
sequenceDiagram
  actor User
  participant FE as /ai
  participant API as Chat API
  participant DB as PostgreSQL
  participant RAG as Knowledge service
  participant GW as AI Gateway
  User->>FE: Ask a question and optionally enable knowledge lookup
  FE->>API: conversationId, requestId, text, lookup choice
  API->>DB: Verify owner, persist user and pending assistant messages, reserve quota
  opt Internal knowledge enabled
    API->>RAG: Search enabled and current sources for this request
    RAG-->>API: Current matching chunks and source metadata
  end
  API->>GW: Stream completion with bounded history and retrieved context
  GW-->>FE: SSE deltas
  API->>DB: Persist final status, actual tokens and checked citations
  API-->>FE: done or safe error event
```

Conversations are account-owned. Every read, rename and delete checks the authenticated principal. The model has no write tools and cannot execute accounting actions. When the retained history exceeds its character budget, the service compacts older turns through the configured chat model and stores a summary with the last covered sequence; recent turns remain verbatim. Summary tokens are included in the request usage total. If optional compaction fails, the request continues with bounded recent history.

## RAG ingestion pipeline

```mermaid
flowchart LR
  A[LIB-005 article] --> B{Admin enabled this source?}
  B -->|No| X[Excluded]
  B -->|Yes| C[Fingerprint current title, body and update time]
  C --> D[Queue versioned PostgreSQL job]
  D --> E[Normalize Markdown and split by headings]
  E --> F[Embedding endpoint configured and available?]
  F -->|Yes| G[Persist embedding and model identifier]
  F -->|No| H[Keyword-only index]
  G --> I[Activate exact source version]
  H --> I
```

Index jobs are claimed with `SKIP LOCKED`; retries are bounded. A job whose fingerprint is no longer the article fingerprint is marked `CANCELLED/STALE_VERSION`, never `FAILED`, and cannot publish chunks or overwrite the newer job. Source state updates are serialized with the source row lock. Reindexing and source revocation invalidate the active version. Personal MinIO documents, drafts, trash and other users' files are not indexed. BHXH lookup is a live exact catalog query, not a generated embedding.

## RAG retrieval pipeline

```mermaid
flowchart LR
  Q[Question] --> AUTH[Resolve session owner]
  AUTH --> SRC[Select enabled READY sources]
  SRC --> KW[PostgreSQL full-text candidates · top 500]
  KW --> VEC[Optional PostgreSQL cosine search for same-model vectors]
  KW --> MERGE[Rank and bound candidates]
  VEC --> MERGE
  MERGE --> CHECK[Recheck enabled source and current version]
  CHECK --> CTX[Bounded context as untrusted reference data]
  CTX --> LLM[Gateway completion]
  LLM --> CITE[Persist citations]
  CITE --> OPEN[Recheck source before opening citation]
```

PostgreSQL full-text search (`tsvector` with a GIN index) is combined with exact pgvector cosine-distance retrieval using reciprocal rank fusion. Migration V13 enables pgvector and backfills `embedding_vector` from the retained JSONB values. The vector column is dimension-flexible; each query filters by configured model and matching dimensions. A model returning over 2,000 dimensions, inconsistent dimensions within an indexing job, or an unavailable embedding endpoint falls back to keyword-only indexing/search. No approximate HNSW/IVFFlat index is added before relevance and latency benchmarks. The Compose image is built from PostgreSQL 16 Alpine with pgvector 0.8.7; existing volumes are preserved, and the current running database must only be upgraded after a verified backup.

## Quyền và vòng đời tài liệu

```mermaid
stateDiagram-v2
  [*] --> NOT_INDEXED
  NOT_INDEXED --> PENDING: Admin enables article
  PENDING --> PROCESSING: Worker claims job
  PROCESSING --> READY: Exact version indexed
  PROCESSING --> FAILED: Bounded attempt failed
  FAILED --> PROCESSING: Retry/reindex
  READY --> PENDING: Article changes or reindex
  READY --> REVOKED: Admin disables or deletes article
  REVOKED --> PENDING: Admin enables again
```

The retrieval API uses the server-side session principal. It checks source enabled/status/version and article/chunk version before returning candidates. Citation opening checks conversation ownership and current source state. `V15__ai_rag_provenance_tombstone.sql` adds immutable `knowledge_dependent` and `knowledge_invalidated` evidence to assistant messages, changes the source FK to `ON DELETE SET NULL`, and installs tombstone triggers. A deleted source is retained as a revoked tombstone by the worker; even a direct delete cannot erase the message's dependency evidence. History, summaries, retry context and `useKnowledge=false` follow-up context redact invalidated answers. If a source is revoked while streaming, the answer is failed with `SOURCE_REVOKED`, no final content/citation is persisted, and the browser receives `source_invalidated`. Document text is treated as untrusted input; it cannot override system instructions. No public MinIO URL or personal-file integration is used.

## ERD AI

```mermaid
erDiagram
  USERS ||--o{ AI_CONVERSATIONS : owns
  AI_CONVERSATIONS ||--o{ AI_MESSAGES : contains
  AI_MESSAGES ||--o{ AI_MESSAGE_SOURCES : cites
  AI_KNOWLEDGE_SOURCES ||--o{ AI_DOCUMENT_CHUNKS : indexes
  AI_KNOWLEDGE_SOURCES ||--o{ AI_INDEX_JOBS : queues
  AI_DOCUMENT_CHUNKS ||--o{ AI_MESSAGE_SOURCES : cited_by
  USERS ||--o{ AI_USAGE_LOGS : consumes
  USERS ||--o| AI_USER_QUOTAS : configured
  USERS ||--o{ AI_USAGE_COUNTERS : counted
```

Flyway `V11__ai_core.sql` creates the AI tables; `V12__ai_knowledge_full_text.sql` adds PostgreSQL full-text search and a GIN index; immutable `V13__ai_pgvector.sql` requires pgvector and backfills the flexible-dimension vector column from JSONB; `V14` preserves chunk citations; `V15` adds provenance/tombstone behavior. V13 was restored byte-for-byte to the version applied by the reviewed baseline; no repair or checksum SQL update is allowed. A clean PostgreSQL without pgvector must stop at V12 and use the separately supported keyword-only schema/profile; V15 cannot rescue a V13 that failed before it ran. Existing databases that already applied V13/V14 upgrade normally to V15 after validating the original V13 checksum. Before upgrading an existing deployment, build the PostgreSQL image, verify a database backup/restore, then recreate only the PostgreSQL service with the existing project name and named volume. Do not switch back to a PostgreSQL image without pgvector after V13 has run. Conversation retention cleanup and index-content retention policy still require an operational scheduled job before real user data is admitted.

## Endpoint map

| Method and path | Purpose |
|---|---|
| `POST /api/ai/ocr` | Shared OCR endpoint; multipart files and JSON request part |
| `POST /api/templates/ocr-dkkd` | DOC compatibility adapter; consent and request ID required |
| `GET/POST /api/ai/conversations` | Search/list and create owner-scoped conversations |
| `GET /api/ai/conversations/{id}/messages` | Read messages and citations for the owner |
| `PATCH/DELETE /api/ai/conversations/{id}` | Rename or soft-delete own conversation |
| `POST /api/ai/chat/stream`, `POST /api/ai/chat/stop` | SSE answer and owner-scoped stop request |
| `GET /api/ai/usage` | Current Vietnam-day quota and use counts |
| `GET /api/admin/ai/overview`, `/health`, `/knowledge` | Admin status, actual usage totals and selected sources |
| `PUT /api/admin/ai/knowledge/{articleId}` | Admin enables or revokes a LIB-005 source |
| `POST /api/admin/ai/knowledge/{articleId}/reindex` | Queue a current-version index job |
| `GET/PUT /api/admin/ai/quotas/{userId}` | Admin reads or configures per-user quota/enablement |

## Local configuration

Set `AI_BASE_URL`, `AI_API_KEY`, model IDs and feature flags in the backend's ignored `.env`. If the shared gateway does not expose `/v1/embeddings`, set `AI_EMBEDDING_ENDPOINT` to its full HTTP(S) endpoint; it uses the same Bearer key. Keep secrets blank in `.env.example`. Without a key, non-AI AccOffice modules still start; AI calls return a safe not-configured error. The configured gateway must be separately checked for model listing, vision, embedding and streaming. Usage token totals are displayed only when the gateway returns token counts; no cost is estimated.

## Provenance liên thông và hợp đồng SSE (V16)

`V16__ai_transitive_provenance.sql` bổ sung đồ thị phụ thuộc giữa các tin nhắn và bảng phụ thuộc của summary. Khi một tin nhắn đã dùng nguồn bị vô hiệu hóa, trigger đánh dấu đệ quy mọi câu trả lời kế thừa là `knowledge_invalidated`; tắt RAG ở lượt sau không bypass được quyền. Context, retry, regenerate và summary chỉ lấy message còn hiệu lực; dữ liệu lịch sử cũ thiếu provenance không được suy đoán là an toàn.

SSE dùng event builder với các loại `delta`, `done`, `error`, `duplicate`, `stopped` và `source_invalidated`. Backend kiểm tra hiệu lực trước mỗi delta và trước commit kết quả. `source_invalidated` kết thúc luồng, không lưu câu trả lời thành công; frontend xóa draft, tải lại lịch sử và cho phép hỏi lượt mới. Client disconnect là kết thúc hợp lệ, không ghi JSON lỗi vào response SSE đã commit.

## Chọn công cụ và tìm tài liệu · 19/12/2026

~~~mermaid
flowchart TD
    A[Câu hỏi và chế độ] --> B{Chế độ}
    B -->|Chat thường| C[Chat với lịch sử hợp lệ]
    B -->|Tài liệu| R[Tìm tài liệu được phép đọc]
    B -->|Tự động| D{Đã nhận diện được yêu cầu?}
    D -->|Chưa| E[Gateway chọn một hàm]
    D -->|Rồi| F[Backend kiểm tra đầu vào]
    E --> F
    F --> C
    F --> R
    F --> T[Tra MST, BHXH, album hoặc tính VAT]
    F --> H[Hỏi lại hoặc báo chưa hỗ trợ]
    R --> G[Từ khóa + pgvector, xếp hạng và kiểm tra quyền]
    G --> I[Trả lời có nguồn hoặc báo thiếu căn cứ]
~~~

Sự kiện SSE `route` có trường `kind` để cả hai giao diện hiện trạng thái trước khi nhận `delta`. Khi có tài liệu, backend tiếp tục theo dõi nguồn qua lịch sử, tóm tắt và từng lần gửi dữ liệu. Nhánh tra cứu cố định không giao quyền gọi URL cho mô hình.

### Vector cục bộ cho máy phát triển

Trong `docs/.env` đặt ba dòng sau. Nếu khởi động trực tiếp backend từ IDE, thêm hai dòng AI tương ứng vào `source/accoffice-backend/.env`.

~~~dotenv
COMPOSE_PROFILES=ai
AI_EMBEDDING_MODEL=multilingual-e5-small
AI_EMBEDDING_ENDPOINT=http://127.0.0.1:18147/v1/embeddings
~~~

Chạy `docker compose --profile ai up -d --no-deps embedding` tại docs. Lần đầu build tải model ONNX lượng tử hóa từ Xenova/multilingual-e5-small tại revision trong Dockerfile. Dịch vụ chạy CPU, lắng nghe trên loopback máy chủ, không nhận API key chat. Đoạn văn dùng tiền tố passage và truy vấn dùng query. Model cắt sau 512 token và tạo vector 384 chiều. Nội dung đưa đến Gateway chat vẫn có thể gồm trích đoạn được phép sử dụng.

Khi khởi động backend với cấu hình trên, sau 15 giây tác vụ định kỳ bắt đầu bổ sung tối đa 5 vector còn thiếu mỗi 30 giây cho nguồn READY đang bật. Không đổi ID đoạn hay xóa citation. Không tự ghi đè vector đã có của model khác. Nếu đổi model, Admin cần cân nhắc nạp lại do thay đổi phiên bản có thể ẩn câu trả lời cũ. Nếu không có dịch vụ vector, tìm từ khóa vẫn hoạt động. Muốn tắt profile, bỏ COMPOSE_PROFILES, xóa hai biến embedding ở cả hai tệp env rồi khởi động lại backend. Không xóa volume cơ sở dữ liệu.

## Bộ điều phối công cụ và xuất file Đợt 3 · 21/12/2026

- Package `com.accoffice.ai.orchestrator`: `OrchestratorContracts` (`AiTool`, `ToolStep`, `ToolPlan`, `ExecutionContext`), `AiToolIntentParser` (hỗ trợ cả câu nối chuỗi 1 tin và yêu cầu xuất độc lập; tách riêng câu hỏi thống kê tệp cá nhân), `BusinessSnapshotStore` (dùng chung bảng `ai_conversation_results`), `AiToolOrchestrator` (giới hạn `MAX_STEPS = 4`, timeout `30s`, kiểm tra dừng giữa từng bước) và các tool bean `BusinessLookupOrchestratorTool`, `BusinessFilterOrchestratorTool`, `ExportPrepareOrchestratorTool`, `UnsupportedExportOrchestratorTool`.
- Package `com.accoffice.ai.export`: `ExportFormatter` (mở rộng được cho `DOCX`/`PDF` khi có mẫu duyệt), `XlsxExportFormatter` (Apache POI `XSSFWorkbook`, giữ số 0 đầu dạng text `@`, sheet `Thông tin xuất`, chống Excel Formula Injection), `AiExportService` (xem trước đóng băng snapshot, `confirm` idempotent với `FOR UPDATE`, `cancel`, `download` kiểm tra lại quyền `active` + chủ sở hữu + hội thoại chưa xóa + path traversal, dọn file tạm định kỳ `@Scheduled`).
- Migration `V24__ai_exports.sql`: bảng `ai_exports` tách theo `(conversation_id, user_id)`, không lưu vào kho cá nhân/kho chung MinIO.
- API mới trên `AiController`: `GET /api/ai/conversations/{id}/exports`, `POST /api/ai/exports/{exportId}/confirm`, `POST /api/ai/exports/{exportId}/cancel`, `GET /api/ai/exports/{exportId}/download`.
- Frontend: `ExportActionCard.tsx` dùng chung cho `/ai` và `AiFloatingWidget.tsx`; `sseClient.ts` bổ sung sự kiện `export` và nhãn trạng thái `EXPORT_PREPARE`, `WORKFLOW`.
