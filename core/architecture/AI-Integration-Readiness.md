# Mức độ sẵn sàng tích hợp AI RAG (`AI-002`, `AI-003`)

Tài liệu đánh giá khả năng sẵn sàng của kiến trúc & nền tảng lưu trữ hiện tại để tích hợp **Trợ lý AI & RAG** theo [SRS-AI.md](../srs/SRS-AI.md) và [RAG-AccOffice.md](../research/RAG-AccOffice.md). **Không triển khai AI, embedding hay vector DB trong đợt này.**

## 1. Đánh giá mức độ sẵn sàng theo 11 tiêu chí

| STT | Tiêu chí bắt buộc | Hiện trạng hiện tại | Đánh giá & Khoảng trống cần bù đắp |
|---:|---|---|---|
| 1 | **Ownership (`owner_id`)** | `files` mới có `created_by`; chưa có `owner_id` và `scope`. | **Chưa đạt:** Phải bổ sung `owner_id` và `scope` ở Giai đoạn 2 (`V7`) để phân biệt nguồn dùng chung vs cá nhân. |
| 2 | **Access Control (Pre-filter & Re-check)** | `files` có `is_internal`; `articles` không có cờ phân quyền, mọi user đều đọc được. | **Đạt một phần:** Đợt thử nghiệm AI chỉ dùng `LIB-005` + `TAX-005` (loại `LIB-004`). Với `Tệp của tôi`, bắt buộc pre-filter theo `(owner_id, file_id, version_no)` trước khi xếp hạng. |
| 3 | **Document Version** | `articles` chỉ có `updated_at` (không có bảng version hoặc hash); `files` chưa có `file_versions`. | **Chưa đạt:** Phải lưu `version_no` + `content_hash` khi chọn nguồn và tạo `file_versions` (`V8`) để biết bản nào đang được index. |
| 4 | **Metadata** | `articles` có `id, title, updated_at`; `files` có `name, mime, size, prefix_path`. | **Đạt một phần:** Cần thêm metadata phân mảnh (`heading_path`, `page_no`/`offset`, `source_type`) trong bảng `ai_chunk` tương lai. |
| 5 | **Trạng thái tài liệu** | `files` mới có `ready` (`boolean`); `articles` không có trạng thái duyệt đưa vào AI. | **Chưa đạt:** Cần trạng thái `READY` (loại `TEMPORARY`, `TRASH`, `PURGING`, `UPLOADING`) trên `files` và bảng `ai_source` riêng để tách *quyền đọc* khỏi *quyền tham gia AI*. |
| 6 | **Chọn nguồn cho AI (Opt-in)** | Chưa có bảng chọn nguồn (`ai_source` / `ai_conversation_sources`). | **Chưa đạt:** Thiết kế `V10` phải có `ai_source` (Admin chọn từng bài `LIB-005`) và bảng **`ai_conversation_sources(conversation_id, file_id, version_id, enabled_at, revoked_at)`** gắn chặt hội thoại ↔ cặp `(file_id, version_id)` được user chọn. |
| 7 | **Thu hồi quyền tức thì** | Chưa có cơ chế event/hook vô hiệu hóa chỉ mục khi đổi quyền. | **Chưa đạt:** Thu hồi phải có hiệu lực ngay ở 4 tình huống: (1) Admin rút/sửa bài `LIB-005`; (2) chủ kho sửa tạo version mới / đưa vào `TRASH` / xóa; (3) bàn giao `LIB-013` đổi `owner_id` hoặc khóa tài khoản; (4) **khi mở lại lịch sử hội thoại cũ** (`GET /api/ai/messages/{id}/sources/{ref}` kiểm tra lại quyền + `revoked_at` tại thời điểm mở, ẩn trích đoạn nếu nguồn đã thu hồi). |
| 8 | **Xóa dữ liệu & dọn tóm tắt** | Chưa có bảng hội thoại `ai_conversation` / `ai_summary_source`. | **Chưa đạt:** Phải lưu vết nguồn tham gia tạo tóm tắt hội thoại để khi xóa/thu hồi nguồn thì hủy tóm tắt liên quan và dọn đoạn sau 180 ngày. |
| 9 | **Re-index khi tài liệu thay đổi** | Chưa có `ai_index_job` và khóa idempotency. | **Chưa đạt:** Cần tác vụ nền tách đoạn (250–400 token, lặp 30–50 token), khóa idempotency `(source, version, chunk_config, embed_model)` và không fallback về bản cũ nếu re-index bản mới lỗi. |
| 10 | **Truy vết nguồn trích dẫn (Citation)** | Chưa có `ai_citation`. | **Chưa đạt:** LLM chỉ được trả ID đoạn do backend cấp; backend đối chiếu đoạn gốc, dựng link `[1]` và kiểm tra quyền lại lúc mở citation (`GET /api/ai/messages/{id}/sources/{ref}`). |
| 11 | **Không dùng tài liệu cá nhân khi chưa chọn** | Chưa có kho cá nhân và chưa có AI. | **Thiết kế sẵn trong kiến trúc:** Mặc định tắt hoàn toàn; `ai_chunk` của tệp cá nhân chỉ lập chỉ mục và truy xuất khi user bật opt-in rõ ràng cho từng hội thoại. |

---

## 2. Đánh giá hạ tầng hiện tại cho RAG (Phân tách Pilot vs Mở rộng)

1. **Bước 1 — Đợt thử nghiệm (Pilot `LIB-005` + `TAX-005`) trên PostgreSQL 16 hiện có:**
   - Compose hiện tại dùng `postgres:16-alpine` (đã có sẵn `pg_trgm` và tìm kiếm toàn văn/từ khóa). Theo [RAG-AccOffice.md](../research/RAG-AccOffice.md), cần **đo trước** chất lượng tìm kiếm từ khóa chính xác (`bhxh.ma_cq`, `ma_tinh`, mã lỗi) + `pg_trgm` trên cột không dấu trước khi thêm hạ tầng vector.
2. **Bước 2 — Quyết định công nghệ Vector & Mở rộng nguồn cá nhân (`Tệp của tôi`):**
   - **Chưa chốt mặc định đổi sang `pgvector/pgvector:pg16`** nếu chưa có số liệu benchmark thực tế. Việc bổ sung `pgvector` (hoặc công nghệ tương đương) chỉ được quyết định sau khi: (a) đo đối chiếu độ chính xác so với tìm kiếm từ khóa/trigram, (b) kiểm thử đầy đủ `pg_dump`/`pg_restore` trên dữ liệu thật, và (c) có phương án rollback image DB về `postgres:16-alpine` nếu phát sinh sự cố.
   - Khi mở rộng sang `Tệp của tôi`, luôn tách riêng khỏi phạm vi Pilot và bắt buộc opt-in theo từng `(file_id, version_id)` trong `ai_conversation_sources`.
3. **Frontend Streaming:**
   - `httpClient.ts` hiện tại chỉ parse `res.json()`. Khi làm `AI-002`, cần bổ sung một SSE stream reader riêng dùng `fetch` + `authFetch` (hỗ trợ auto-refresh token và `AbortController` cho nút **Dừng**).

---

## 3. Sơ đồ tích hợp AI RAG trong tương lai

*(Chi tiết luồng lập chỉ mục và luồng trả lời theo bước được đặc tả tại [RAG-AccOffice.md](../research/RAG-AccOffice.md).)*

```mermaid
flowchart LR
    subgraph ADMIN_SRC["Quản trị nguồn tri thức"]
        L5["LIB-005 (Hướng dẫn Markdown)"] -->|"Admin chọn bài & phiên bản"| AIS["ai_source (ACTIVE/REVOKED)"]
        T5["TAX-005 (Bảng BHXH)"] -->|"Truy vấn cấu trúc cố định"| ORCH
    end

    subgraph PERS_SRC["Tệp của tôi (Giai đoạn sau thử nghiệm)"]
        PF["files (scope=PERSONAL, status=READY)"] -->|"User opt-in theo hội thoại"| AIS
        PF -.->|"Sửa / Xóa / Thùng rác / Bàn giao"| REVOKE["Vô hiệu hóa ngay trong Transaction"]
        REVOKE --> AIS
    end

    AIS -->|"Idempotent Chunking & Indexing"| IDX["PostgreSQL: ai_chunk (pg_trgm + vector sau benchmark)"]

    USER["Kế toán"] -->|"POST /api/ai/conversations/{id}/messages"| ORCH["AI RAG Orchestrator"]
    ORCH -->|"1. Kiểm tra phiên, quota ngày, quyền nguồn"| AIS
    ORCH -->|"2. Pre-filter quyền + Hybrid Search (RRF)"| IDX
    ORCH -->|"3. Gửi câu hỏi & top đoạn tối thiểu"| LLM["Mô hình Embedding / LLM"]
    LLM -->|"4. Ý trả lời + ID nguồn"| ORCH
    ORCH -->|"5. Re-check quyền & Citation, stream SSE"| USER
```

## 4. Các quyết định Product Owner cần chốt trước Giai đoạn 5
1. Cho phép hay cấm gửi trích đoạn tài liệu ra API mô hình bên ngoài hạ tầng công ty (on-premise vs external API).
2. Hạn mức lượt hỏi/ngày (reset 00:00 UTC+7), thời gian giữ lịch sử (đề xuất 180 ngày), và trần chi phí tháng.
3. Quy trình duyệt lại bài `LIB-005` sau khi sửa (đề xuất bắt buộc Admin bấm chọn lại để tránh đưa nhầm nội dung đang soạn dở vào chatbot).
