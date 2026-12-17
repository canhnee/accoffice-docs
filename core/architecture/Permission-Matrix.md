# Ma trận phân quyền (Permission Matrix)

Tài liệu xác định đầy đủ quyền truy cập cho mọi vai trò và ngữ cảnh sở hữu trên toàn bộ hệ thống AccOffice (MVP + mở rộng `LIB-006..013` + định hướng `AI-002..003`).

## 1. Use Case Diagram theo vai trò

```mermaid
flowchart LR
    GUEST["Khách chưa đăng nhập"] --> UC_LOGIN["Đăng nhập / Làm mới phiên"]
    SIGNER["Người nhận liên kết ký (tương lai)"] --> UC_SIGN_PUB["Mở & ký link TTL công khai"]

    USER["Kế toán (USER)"] --> UC_BASE["Đổi mật khẩu, Đăng xuất, Dashboard, Ctrl+K"]
    USER --> UC_TAX["Tính VAT, Đơn giá, TNDN, Tra MST/BHXH"]
    USER --> UC_LIB_R["Xem & tải Kho chung, Biểu mẫu NH, Hướng dẫn"]
    USER --> UC_DOC_U["Chọn mẫu Word, Điền MST/hợp đồng, Xuất DOCX/In A4"]
    USER --> UC_PDF["5 công cụ PDF tại trình duyệt"]
    USER --> UC_PERS["Quản lý Tệp của tôi, Quota, Thùng rác, Công bố bản sao"]
    USER --> UC_AI["Trợ lý AI riêng (tương lai)"]

    ADMIN["Quản trị viên (ADMIN)"] --> USER
    ADMIN --> UC_ADM["Quản lý User, Nhật ký hệ thống, Cấu hình ADM-005"]
    ADMIN --> UC_BHXH["Import CSV danh mục BHXH"]
    ADMIN --> UC_LIB_W["Upload/Sửa/Xóa Kho chung, Kho nội bộ, Soạn Hướng dẫn"]
    ADMIN --> UC_DOC_A["Import & cấu hình mẫu Word (DOC-002/003)"]
    ADMIN --> UC_STOR_A["Cấp Quota, Duyệt công bố, Bàn giao khi nghỉ việc"]
    ADMIN --> UC_AI_A["Chọn & lập chỉ mục bài Hướng dẫn cho AI"]
```

---

## 2. Ma trận phân quyền chi tiết

**Ký hiệu:** `R` (Đọc/Xem), `W` (Tạo/Sửa/Xóa), `O` (Chỉ chủ sở hữu `owner_id`), `A` (Hành động quản trị không xem nội dung riêng), `-` (Từ chối).

| Nhóm / Tài nguyên | Khách | Kế toán (`USER`) | Quản trị viên (`ADMIN`) | Ghi chú & HTTP Status khi vi phạm |
|---|---|---|---|---|
| **AUTH** (`login`, `refresh`) | `R/W` | `R/W` | `R/W` | Khóa 5→10→15 phút trả `429`. |
| **AUTH** (`me`, `logout`, `change-password`) | - (`401`) | `R/W` (của mình) | `R/W` (của mình) | Đổi mật khẩu thu hồi mọi phiên. |
| **ADM** (`/api/admin/users`, `activity`, `settings`) | - (`401`) | - (`403`) | `R/W` | ADMIN không được tự khóa hoặc tự hạ quyền mình (`400`/`409`). |
| **ADM** (`/api/settings/vat`, `/api/tax/packages`, `/api/templates/entities`) | - (`401`) | `R` | `R` | Endpoint đọc tham số dùng chung cho mọi user đã đăng nhập. |
| **TAX** (`MST`, `BHXH tra cứu`) | - (`401`) | `R` | `R` | Cá nhân MST chỉ xử lý tại trình duyệt. |
| **TAX** (`POST /api/admin/bhxh/import`) | - (`401`) | - (`403`) | `W` | Kiểm tra `revision` chống ghi đè (`409`). |
| **LIB-001/003** (`Kho chung`, `Biểu mẫu NH`) | - (`401`) | `R` | `R/W` | Mọi thao tác ghi/sửa/xóa chặn bằng `@PreAuthorize("hasRole('ADMIN')")`. |
| **LIB-004** (`Kho nội bộ is_internal = true`) | - (`401`) | - (`403`/`404`) | `R/W` | Ẩn khỏi danh sách tìm kiếm/gợi ý thư mục với `USER`; gọi thẳng `/content` trả `403`. |
| **LIB-005** (`Hướng dẫn Markdown`) | - (`401`) | `R` | `R/W` | `USER` chỉ đọc; chặn raw HTML ở UI. |
| **DOC-001/004/005/006** (Dùng mẫu, điền, xuất) | - (`401`) | `R` | `R` | Mọi user dùng mẫu đã công bố. |
| **DOC-002/003** (`POST/PUT/DELETE /api/templates`) | - (`401`) | - (`403`) | `W` | Kiểm tra tệp `.docx` an toàn trước khi lưu. |
| **SIGN-003..007** (Công cụ PDF trình duyệt) | - (`401`) | `R/W` (cục bộ) | `R/W` (cục bộ) | Không tự upload tệp lên server. |
| **SIGN-001/002** (Ký số & link ký) | Link public có token | `R/W` (của mình) | `R/W` (của mình) | Người nhận chỉ mở qua `/api/signing/public/**` với token hợp lệ còn hạn. |
| **INV-001..004** (Hóa đơn MS-Invoice — tương lai) | - (`401`) | `R/W` (theo phạm vi) | `R/W` | Cần chốt phân quyền riêng khi có API MS-Invoice. |

### Ma trận riêng cho Kho cá nhân (`LIB-006..013`) và Trợ lý AI (`AI-002..003`)

| Tài nguyên / Thao tác | Chủ kho (`owner_id`) | Người dùng khác | `ADMIN` (mặc định) | `ADMIN` (Phiên hỗ trợ hợp lệ) |
|---|---|---|---|---|
| **Tệp cá nhân (`PERSONAL`)** — xem, tải, sửa, xóa | `O` (Toàn quyền) | - (**`404`**) | - (**`404`**) | Chỉ đọc tệp/thư mục được cấp phép (`R`) |
| **Thống kê dung lượng & cấp hạn mức (`LIB-008`)** | `O` (Xem của mình) | - (`404`) | `A` (Xem tổng byte, đặt hạn mức) | `A` |
| **Duyệt công bố (`LIB-012`)** | `O` (Gửi/Rút yêu cầu) | - (`404`) | `A` (Xem đúng bản gửi duyệt & quyết định) | `A` |
| **Bàn giao (`LIB-013`)** | - (Không tự bàn giao) | - (`403`/`404`) | `A` (Xem trước tên tệp/dung lượng trong phạm vi chọn & thực thi) | `A` |
| **Hội thoại AI (`AI-002`)** | `O` (Toàn quyền hội thoại của mình) | - (`404`) | - (`404`) | - (Không đọc hội thoại của người khác) |
| **Nguồn RAG: Hướng dẫn `LIB-005`** | `R` (nếu Admin đã chọn cho AI) | `R` | `R/W` (Chọn bài & re-index) | `R/W` |
| **Nguồn RAG: Kho nội bộ `LIB-004`** | - | - | - (Loại bỏ hoàn toàn trong giai đoạn thử) | - |
| **Nguồn RAG: Tệp của tôi (`LIB-006+`)** | `O` (Chỉ sau khi opt-in từng tệp+version) | - (`404`) | - (`404`) | - (Không dùng nguồn từ quyền hỗ trợ) |

## 3. Quy tắc mã lỗi HTTP chống rò rỉ thông tin (Anti-Enumeration)

1. **`401 Unauthorized`:** Chưa đăng nhập, token sai chữ ký, phiên đã bị thu hồi hoặc hết hạn.
2. **`403 Forbidden`:** Đã đăng nhập nhưng thiếu vai trò `ADMIN` trên các đường dẫn `/api/admin/**` hoặc thao tác quản trị kho chung/mẫu Word.
3. **`404 Not Found`:** Áp dụng thống nhất cho **tài nguyên cá nhân của người khác** (`files` có `scope = 'PERSONAL'`, `folders` cá nhân, `ai_conversation`, `signing_history`) và tệp không tồn tại / đang `PURGING` — nhằm không để lộ sự tồn tại của ID tài nguyên thuộc tài khoản khác.
4. **`409 Conflict`:** Xung đột đồng thời hoặc nghiệp vụ: vượt hạn mức dung lượng, trùng tên tệp/thư mục đích, `revision` preview dọn tệp tạm hoặc nguồn công bố đã thay đổi.
