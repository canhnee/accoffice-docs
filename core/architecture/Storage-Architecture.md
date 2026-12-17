# Kiến trúc lưu trữ dùng chung (Storage Architecture)

Tài liệu rà soát kiến trúc lưu trữ hiện tại trên MinIO và PostgreSQL, đánh giá các thay đổi local của `SigningHistory`, và thiết kế **nền tảng lưu trữ dùng chung** cho `LIB`, `DOC`, `SIGN`, `INV` và `AI`.

## 1. Đánh giá hiện trạng `MinioStorageService` và `FileService`

### 1.1. Những điểm tốt cần giữ lại và tái sử dụng
- **Mô hình 2 pha (Presigned Upload + Verify):** `FileService.createPresignedUpload` → client `PUT` trực tiếp lên MinIO → `FileService.complete` gọi `MinioStorageService.verifyAndCopy` kiểm tra `statObject.size() == expected` và `copyObject` có điều kiện `matchETag(stat.etag())` trước khi mở `ready = true`. Đây là nền tảng rất tốt cho tệp lớn (lên tới 5 GiB) mà không qua RAM backend.
- **Outbox Cleanup (`library_cleanup`):** Khi `deleteFile` xóa tệp `ready`, `FileService` đẩy `minio_key` vào bảng `library_cleanup` trong cùng `@Transactional` và dọn vật lý qua `@Scheduled(fixedDelay = 300000)` với `FOR UPDATE SKIP LOCKED`. Nhờ vậy quyền đọc bị thu hồi ngay lập tức còn MinIO được dọn an toàn bất đồng bộ.

### 1.2. Các lỗ hổng và giới hạn cần khắc phục
1. **`created_by` chưa tách khỏi `owner_id`:** Bảng `files` chỉ có `created_by` (ai upload), chưa có `owner_id` và `scope`. Khi mở rộng `LIB-006..013` (bàn giao `LIB-013`, công bố `LIB-012`), người tạo ban đầu (`created_by`) khác với người sở hữu hiện tại (`owner_id`).
2. **Thiếu `scope` và kho cá nhân:** Mới phân biệt `section` (`phanmem`, `bieumau`) và `is_internal` (`ADMIN` vs mọi user), chưa có phạm vi `PERSONAL` cô lập theo `owner_id`.
3. **Thư mục rỗng & đa cấp:** Hiện tại thư mục chỉ là chuỗi `prefix_path` suy ra từ các tệp đang có, nên không thể tạo và giữ thư mục rỗng theo `LIB-007`.
4. **Chưa có hạn mức (Quota) & khóa đồng thời:** Chưa có bảng `storage_quotas`; 2 lượt upload song song không có cơ chế giữ chỗ nguyên tử (`reserved_bytes`).
5. **Lỗi trong `FileService.cleanup()` và `FileService.complete()`:**
   - Trong `cleanup()`, vòng lặp gọi `storage.deleteObject(key)` nằm bên trong một `@Transactional` cho batch 100 dòng: nếu object thứ 50 lỗi, cả batch 100 dòng DB rollback trong khi 49 object đầu đã bị xóa trên MinIO. Cần xử lý độc lập từng item (hoặc ghi lỗi + đẩy lùi `remove_after`).
   - Trong `complete()`, nếu `verifyAndCopy` copy sang `library/<uuid>` thành công nhưng DB commit thất bại sau đó, object đích sẽ bị mồ côi vì `library_cleanup` mới giữ key `staging/...`. Cần ghi trước key đích hoặc đưa vào cơ chế dọn đối chiếu.
6. **`ensureBucketExists()` gọi dư thừa:** `MinioStorageService.putBytes` gọi `ensureBucketExists()` (1 network call `bucketExists` tới MinIO) trên mỗi lần upload. Chỉ nên kiểm tra một lần lúc khởi động hoặc cache cờ đã tồn tại.
7. **`TemplateController` bỏ qua nền tảng chung:** Tự gọi `storage.putDocument` trực tiếp, không qua `files` và không có `DELETE`/`PUT` hay outbox cleanup.

---

## 2. Rà soát đặc biệt nhóm thay đổi local về `SigningHistory`

Các file local chưa commit gồm: `SigningHistoryController.java`, `SigningHistory.java`, `SigningHistoryRepository.java`, `V5__signing_history.sql`, `MinioStorageService.java` (`putBytes`), `signingHistoryApi.ts`, và `PdfWorkspace.tsx`.

### 2.1. Phân biệt 5 khái niệm cốt lõi
1. **Lịch sử thao tác nghiệp vụ (`signing_history`):** Ghi nhận người dùng đã thực hiện thao tác gì (`Ghép PDF`, `Nén PDF`...), lúc nào, thông số kết quả (`detail`). Có thể tồn tại kể cả khi người dùng **không** lưu tệp lên hệ thống (`Word → PDF` in trực tiếp).
2. **Metadata của tệp (`files`):** Tên, MIME, kích thước, thư mục, `status`, `owner_id`, `scope`, `current_version`.
3. **Nội dung tệp vật lý (MinIO Object):** Blob lưu dưới `users/{userId}/objects/{uuid}`.
4. **Quyền sở hữu (`owner_id`):** Xác định ai được đọc, tải, đổi tên, xóa, bàn giao, tính vào quota.
5. **Chính sách lưu trữ:** Thời hạn tạm (7 ngày), thùng rác (30 ngày), hạn mức dung lượng (10 GiB), cho phép dùng cho AI hay không.

### 2.2. Đánh giá chi tiết các vấn đề ở bản local hiện tại
1. **Mâu thuẫn nghiệp vụ với `LIB-011` và `SRS-SIGN`:**
   - `SRS-SIGN` quy định 5 công cụ PDF (`SIGN-003..007`) xử lý tại trình duyệt và **không gửi nội dung tệp lên backend**.
   - `SRS-LIB-Personal` (`LIB-011`) quy định **chủ động chọn lưu** (*opt-in*): người dùng chỉ tải về máy thì **không** tạo bản cá nhân.
   - Code local ở `PdfWorkspace.tsx` đang **tự động `await saveSigningHistory(..., blob)`** ngay sau khi ghép/tách/nén xong mà không hỏi người dùng, làm chậm UX (nút bấm treo trong lúc upload) và đưa toàn bộ tài liệu kế toán lên MinIO ngoài ý muốn.
2. **Trùng lặp cơ chế quản lý vật lý & lỗi transaction:**
   - `SigningHistoryController` tự tạo cột `minio_key` riêng, tự gọi `putBytes` đọc toàn bộ tới 50 MB vào RAM (`file.getBytes()`), và trong `clearAll()` gọi `storage.deleteObject(key)` **trước** `deleteAllInBatch(items)` — nếu DB lỗi rollback thì tệp trên MinIO đã mất vĩnh viễn.
   - `GET /api/signing/history` chỉ trả `Top 50`, nhưng `POST` không xóa tệp cũ ngoài top 50 và không tính vào quota → gây rò rỉ dung lượng vô hạn trên MinIO.
3. **Kết luận kiến trúc:**
   - Lịch sử thao tác `SIGN` **nên tách khỏi lưu trữ vật lý**: bảng `signing_history` chỉ lưu nhật ký thao tác và tham chiếu `file_id` (nullable `BIGINT FK -> files(id) ON DELETE SET NULL`) tới nền tảng lưu trữ chung khi người dùng chủ động chọn **"Lưu vào Tệp của tôi"** (`LIB-011`).
   - Không giữ cơ chế `SigningHistoryController` tự gọi `MinioStorageService.putBytes` hay tự giữ `minio_key` độc lập.

---

## 3. Rà soát 17 yêu cầu kiến trúc lưu trữ

| Vấn đề | Giải pháp thiết kế trên nền tảng lưu trữ chung |
|---|---|
| 1. Tái sử dụng `MinioStorageService` | Mở rộng làm adapter thuần hạ tầng (`presignPut`, `verifyAndCopy`, `open`, `deleteObject`, `putBytes` nội bộ server). Kiểm tra `bucketExists` một lần lúc startup. |
| 2. `created_by` vs `owner_id` | Tách 2 cột trên `files`: `created_by` bất biến (audit người tạo), `owner_id` thay đổi khi bàn giao (`LIB-013`). Với kho chung/nội bộ công ty, `owner_id` có thể `NULL`. |
| 3. Phân quyền scope & vai trò | `scope IN ('SHARED', 'INTERNAL', 'PERSONAL')`. `SHARED`: mọi user đọc, ADMIN ghi; `INTERNAL`: chỉ ADMIN đọc/ghi; `PERSONAL`: chỉ `owner_id` (kể cả ADMIN khác bị chặn, trả `404`). |
| 4. Thư mục nhiều cấp | Bảng `folders` lưu `(id, scope, owner_id, parent_id, name, path, status)` để giữ thư mục rỗng; cấm di chuyển thư mục vào chính nó/thư mục con (`path` check). |
| 5. Hạn mức dung lượng (Quota) | Bảng `storage_quotas(user_id PK, quota_bytes, used_bytes, reserved_bytes)`. `remaining = max(0, quota_bytes - used_bytes - reserved_bytes)`. |
| 6. Upload trực tiếp MinIO | Mọi upload của người dùng (`LIB-002`, `LIB-007`, `LIB-011` tệp lớn) đều dùng presigned PUT (30 phút) để không nghẽn RAM backend. |
| 7. Upload session & upload dở | Bảng `upload_sessions(id UUID, user_id, active_file_id, completed_file_id, staging_key, expected_size, status, expires_at, idempotency_key)`. Khi `RESERVED`, `active_file_id` khóa theo `(active_file_id, user_id)`; khi `COMPLETED` đặt `active_file_id = NULL` và giữ `completed_file_id` bất biến để không chặn bàn giao `owner_id`. Quá 24h job tự hủy trả `reserved_bytes` và đẩy `staging_key` vào outbox xóa. Worker 2 giờ kho công ty lọc cứng `scope IN ('SHARED', 'INTERNAL')`. |
| 8. Upload đồng thời vượt quota | Trong transaction `POST /uploads`, dùng `SELECT ... FROM storage_quotas WHERE user_id = ? FOR UPDATE` để kiểm tra và cộng `reserved_bytes` nguyên tử. |
| 9. Thùng rác & khôi phục | `status = 'TRASH'`, `deleted_at`, `purge_after = deleted_at + 30 days`. Vẫn tính `used_bytes`. Khôi phục nếu thư mục cha đã mất cho chọn đích mới hoặc về gốc. |
| 10. Tự động dọn tệp tạm | `status = 'TEMPORARY'`, `expires_at = created_at + 7 days`. Hết hạn chuyển `PURGING` (bỏ qua thùng rác). Chủ động dọn dùng luồng `preview` → `confirm` kèm `token`/`revision`. |
| 11. Lịch sử & nhật ký | Ghi `storage_events` (sự kiện lưu trữ/bàn giao/công bố/hỗ trợ) và phát `ActivityEvent` cho hành động quản trị. |
| 12. Phiên bản tệp | Bảng `file_versions(id, file_id, version_no, minio_key, size, sha256, created_by, created_at)` với `UNIQUE(file_id, version_no)` và `UNIQUE(id, file_id)`, được tạo ngay từ `V8` để mọi lượt `complete` đều ghi nhận `version_no = 1`. |
| 13. Công bố ra kho chung | `publication_requests` dùng duy nhất composite FK `(source_version_id, source_file_id) REFERENCES file_versions(id, file_id) MATCH FULL ON DELETE SET NULL` (bỏ FK đơn `source_file_id`). Khi duyệt, tìm phiên bản hiện hành theo `file_versions.file_id = files.id` và `file_versions.version_no = files.current_version`, rồi đối chiếu `file_versions.id = publication_requests.source_version_id` trước khi `copyObject` sang `files` mới (`scope = 'SHARED'`/`'INTERNAL'`). Hai bản độc lập sau duyệt. |
| 14. Bàn giao khi nghỉ việc | `transfer_requests` + `transfer_items`: chọn tệp `READY`, khóa `storage_quotas ORDER BY user_id ASC FOR UPDATE`, đổi `owner_id` sang người nhận trong thư mục `"Được bàn giao"` mà không bị `upload_sessions` (`COMPLETED`) chặn. |
| 15. Dữ liệu & object mồ côi | Trước khi đặt `PURGING` và đẩy vào outbox `library_cleanup`, phải kiểm tra không còn `publication_requests` (`PENDING`) hoặc `transfer_items` (`PENDING`/`IN_PROGRESS`) trỏ tới tệp. `@Scheduled` xóa từng item độc lập; chỉ `DELETE FROM files` (giữ snapshot audit `ON DELETE SET NULL`) sau khi xóa MinIO xong. |
| 16. Nhất quán PostgreSQL ↔ MinIO | DB là nguồn chân lý duy nhất về trạng thái (`READY`/`TRASH`/`PURGING`). Không bao giờ xóa MinIO trước khi DB đánh dấu `PURGING`; không mở `READY` khi `verifyAndCopy` chưa khớp ETag & size. |
| 17. Chống ghi đè & trùng tên | Ở kho cá nhân, không ghi đè ngầm khi trùng `(owner_id, folder_id, name)` ở trạng thái hoạt động: bắt buộc chọn tên khác hoặc tự thêm hậu tố `(1)`, `(2)`. |

---

## 4. Các sơ đồ luồng & vòng đời lưu trữ

### 4.1. Sequence Diagram Upload và Download

*(Tham khảo thêm luồng upload nguyên tử chi tiết trong [SRS-LIB-Personal.md](../srs/SRS-LIB-Personal.md#6-cách-lưu-trên-minio-và-postgresql).)*

```mermaid
sequenceDiagram
    actor User as Chủ kho / Admin
    participant FE as React SPA
    participant BE as Storage Service
    participant DB as PostgreSQL
    participant M as MinIO

    User->>FE: Chọn tệp và thư mục đích
    FE->>BE: POST /api/me/uploads (hoặc /api/files/presign)
    BE->>DB: Lock quota (FOR UPDATE), tạo upload_session + giữ chỗ, thêm cleanup +24h
    BE-->>FE: uploadId, presignedUrl (hạn 30 phút)
    FE->>M: PUT binary trực tiếp (có progress + AbortController)
    alt Hủy hoặc lỗi mạng
        FE->>BE: DELETE /api/me/uploads/{uploadId}
        BE->>DB: Đánh dấu CANCELLED, trả reserved_bytes
    else Upload MinIO thành công
        FE->>BE: POST /api/me/uploads/{uploadId}/complete
        BE->>M: statObject + copyObject (matchETag) sang objects/{uuid}
        BE->>DB: Tạo/cập nhật files (READY) + file_versions, chuyển reserved -> used_bytes
        BE-->>FE: Trả metadata tệp (200)
    end

    Note over User,M: Luồng tải xuống / xem trước
    User->>FE: Bấm Xem hoặc Tải về
    FE->>BE: GET /api/me/files/{id}/content (hoặc /api/files/{id}/content)
    BE->>DB: Kiểm tra phiên, scope, owner_id và status != TRASH/PURGING
    BE->>M: Mở stream từ objectKey
    BE-->>FE: Stream binary (Cache-Control: private, no-store)
```

### 4.2. Sequence Diagram Lưu kết quả từ DOC, SIGN, INV

```mermaid
sequenceDiagram
    actor U as Kế toán
    participant UI as Công cụ DOC / SIGN / INV
    participant BE as Module Nghiệp vụ + Storage
    participant DB as PostgreSQL
    participant M as MinIO

    U->>UI: Xử lý xong chứng từ (DOCX / PDF / Hóa đơn)
    alt Chỉ tải về máy
        UI-->>U: Tải xuống trình duyệt (không gọi lưu kho cá nhân)
    else Chủ động bấm "Lưu vào Tệp của tôi" (LIB-011)
        U->>UI: Chọn chế độ (Tài liệu hoặc Tạm 7 ngày) + thư mục đích
        UI->>BE: Yêu cầu cấp upload session (kèm Idempotency-Key + sourceModule)
        BE->>DB: Kiểm tra quota (FOR UPDATE), giữ chỗ
        BE-->>UI: uploadId + presignedUrl
        UI->>M: PUT tệp kết quả lên MinIO staging
        UI->>BE: Hoàn tất lưu (kèm metadata nghiệp vụ nếu có)
        BE->>M: verifyAndCopy sang users/{userId}/objects/{uuid}
        BE->>DB: Tạo files (READY/TEMPORARY) + gắn file_id vào bản ghi nghiệp vụ nếu cần
        BE-->>UI: Xác nhận đã lưu (fileId)
    end
```

### 4.3. Sequence Diagram Quản lý Quota và Upload đồng thời

```mermaid
sequenceDiagram
    actor U as Người dùng (2 tab đồng thời)
    participant T1 as Request Upload A (4 GiB)
    participant T2 as Request Upload B (4 GiB)
    participant DB as PostgreSQL (storage_quotas 10 GiB, đã dùng 3 GiB)

    par Gửi đồng thời
        T1->>DB: BEGIN
        T1->>DB: SELECT ... FROM storage_quotas WHERE user_id=? FOR UPDATE
        T2->>DB: BEGIN
        T2->>DB: SELECT ... FROM storage_quotas WHERE user_id=? FOR UPDATE (chờ lock)
    end
    Note over T1,DB: T1 giữ lock: used(3) + reserved(0) + 4 GiB = 7 GiB <= 10 GiB
    T1->>DB: UPDATE reserved_bytes = 4 GiB
    T1->>DB: INSERT upload_session A
    T1->>DB: COMMIT
    T1-->>U: 200 OK (cấp presigned URL cho A)

    Note over T2,DB: T2 nhận lock: used(3) + reserved(4) + 4 GiB = 11 GiB > 10 GiB
    T2->>DB: ROLLBACK
    T2-->>U: 409 Conflict (Vượt hạn mức, cần giải phóng ít nhất 1 GiB)
```

### 4.4. State Diagram Vòng đời tệp

```mermaid
stateDiagram-v2
    [*] --> UPLOADING : Tạo upload_session & giữ reserved_bytes
    UPLOADING --> CANCELLED : Hủy tải / hết hạn 24h (trả reserved_bytes)
    UPLOADING --> READY : Hoàn tất lưu lâu dài (chuyển sang used_bytes)
    UPLOADING --> TEMPORARY : Hoàn tất lưu tạm 7 ngày (chuyển sang used_bytes)

    TEMPORARY --> READY : Chủ kho giữ lại (xóa expires_at)
    TEMPORARY --> PURGING : Hết hạn 7 ngày hoặc dọn chủ động (bỏ qua thùng rác)

    READY --> TRASH : Xóa mềm (đặt purge_after = +30 ngày, giữ used_bytes)
    TRASH --> READY : Khôi phục (kiểm tra cây thư mục & trùng tên)
    TRASH --> PURGING : Xóa vĩnh viễn hoặc quá 30 ngày

    PURGING --> PURGING : Thử lại khi MinIO lỗi
    PURGING --> [*] : Đã xóa MinIO, trả used_bytes, ghi event PURGED
    CANCELLED --> [*]
```

### 4.5. Activity Diagram Công bố tài liệu (`LIB-012`)

```mermaid
flowchart TD
    S(["Bắt đầu: Chủ kho chọn 1 tệp READY"]) --> A["Chọn kho đích (SHARED/INTERNAL), thư mục và nhập lý do"]
    A --> B{"Tệp hợp lệ (READY, không phải tạm/thùng rác)?"}
    B -- Không --> E1["Từ chối (400/409)"]
    B -- Có --> C["Tạo publication_request (PENDING, gắn source_file_id + source_version_id)"]
    C --> D["Admin xem danh sách chờ duyệt (chỉ thấy bản gửi duyệt)"]
    D --> F{"Admin quyết định?"}
    F -- Từ chối --> G["Cập nhật REJECTED + lý do + ghi audit"]
    F -- Chấp nhận --> H{"Kiểm tra bản nguồn còn tồn tại, đúng version, tài khoản còn active?"}
    H -- Không --> I["Chặn duyệt (409 Conflict)"]
    H -- Có --> J["Copy MinIO object sang kho đích (library/uuid) & tạo files mới độc lập"]
    J --> K["Cập nhật APPROVED + target_file_id + ghi ActivityLog"]
```

### 4.6. Activity Diagram Bàn giao tài liệu (`LIB-013`)

```mermaid
flowchart TD
    S(["Admin chọn nhân viên giao, người nhận active, phạm vi tệp và lý do"]) --> A["Backend tạo bản xem trước: số tệp, tổng byte, trùng tên, hạn mức người nhận"]
    A --> B{"Admin xác nhận bàn giao?"}
    B -- Hủy --> Z(["Kết thúc"])
    B -- Xác nhận --> C["Chốt transfer_request & thu hồi liên kết AI / yêu cầu công bố chờ của phạm vi"]
    C --> D["Lặp từng tệp trong transfer_items"]
    D --> E{"Kiểm tra quota & copy/chuyển vào thư mục Được bàn giao của người nhận"}
    E -- Lỗi --> F["Đánh dấu item FAILED + giữ quyền cũ để thử lại"]
    E -- Thành công --> G["Đổi owner_id sang người nhận, cập nhật quota 2 bên, đánh dấu TRANSFERRED"]
    F --> H{"Còn tệp chưa xử lý?"}
    G --> H
    H -- Có --> D
    H -- Không --> I["Tổng hợp kết quả từng tệp & ghi nhật ký bàn giao"]
```

---

## 5. Cây thư mục lưu trữ MinIO

Tất cả đối tượng vật lý dùng chung **1 bucket** cấu hình qua `app.minio.bucket` (mặc định `accoffice-files`, chế độ private tuyệt đối):

```text
accoffice-files/
├── staging/
│   ├── shared/{uuid}                  # Staging upload kho công ty (hết hạn dọn sau 2h)
│   └── personal/{userId}/{uploadId}   # Staging upload kho cá nhân (hết hạn dọn sau 24h)
├── library/
│   └── {uuid}                         # Tệp đã công bố ở Kho chung / Kho nội bộ (ẩn tên gốc)
├── templates/
│   └── {uuid}.docx                    # Mẫu Word DOC-001..006 (kèm bản gốc hoặc file_id)
├── users/
│   └── {ownerUserId}/
│       └── objects/
│           └── {uuid}                 # Tệp cá nhân & nháp (đổi tên/di chuyển không đổi object key)
└── signing/                           # Dự kiến Đợt 5 (SIGN-001/002)
    └── links/{linkId}/{uuid}.pdf      # Tài liệu chờ ký & bản PDF đã ký số
```

```mermaid
flowchart TB
    B["Bucket: accoffice-files (Private)"] --> ST["staging/ (Tạm trước complete)"]
    B --> LIB["library/{uuid} (Kho chung & Nội bộ)"]
    B --> TPL["templates/{uuid}.docx (Mẫu Word DOC)"]
    B --> USR["users/{userId}/objects/{uuid} (Tệp của tôi)"]
    B --> SIG["signing/links/{linkId}/ (Tài liệu ký số tương lai)"]

    ST --> ST1["shared/{uuid} (hết hạn 2h)"]
    ST --> ST2["personal/{userId}/{uploadId} (hết hạn 24h)"]
```

**Lưu ý vận hành:** Tên tệp, đường dẫn thư mục hiển thị và cờ phân quyền đều lưu tại PostgreSQL. Khi người dùng đổi tên tệp, di chuyển thư mục, đưa vào thùng rác hoặc khôi phục, **không cần copy hay đổi key trên MinIO**.
