# PHẠM VI CORE KẾ TOÁN THUẦN & ĐỀ XUẤT KIẾN TRÚC CÔNG NGHỆ — ACCOFFICE

## 1. XÁC NHẬN PHẠM VI TINH GỌN (CORE KẾ TOÁN THUẦN)

Sau khi rà soát nhu cầu thực tế cho bộ phận Kế toán nội bộ, phạm vi hệ thống **AccOffice MVP** được tinh gọn từ **64 chức năng (12 module)** xuống còn **38 chức năng (8 module)** — loại bỏ toàn bộ phần CRM, Dịch vụ/Gia hạn, Công nợ/MISA và các lớp bảo mật phức tạp chưa cần thiết ở giai đoạn đầu.

### 1.1. Các nhóm chức năng GIỮ LẠI cho MVP (38 chức năng)

| Module | Số CN | Phạm vi giữ lại & Điều chỉnh |
|---|---|---|
| **AUTH** | 4 | Chỉ giữ **đăng nhập Username/Email + Password bình thường** (`AUTH-001`), khóa tạm khi sai quá ngưỡng (`AUTH-003`), đăng xuất (`AUTH-004`), đổi mật khẩu (`AUTH-005`). |
| **DASH** | 3 | Trang chủ tổng quan (`DASH-001`), giao diện SPA có URL thật + tìm kiếm nhanh `Ctrl+K` (`DASH-002`), ghim công cụ hay dùng (`DASH-003`). |
| **DOC** | 6 | Thư viện mẫu phân loại (`DOC-001`), **DOCX Engine** tự nhận diện slot & dry-run (`DOC-002`, `DOC-003`), điền mẫu từ Tra MST/nhập tay (`DOC-004`), Hợp đồng bảng giá động đọc tiền bằng chữ (`DOC-005`), Xuất DOCX & In PDF A4 (`DOC-006`). |
| **INV** | 4 | **Tiện ích HĐĐT MS-Invoice:** Tra cứu TK01-MS (`INV-001`), Khởi tạo mẫu HĐĐT (`INV-002`), Tải HĐĐT hàng loạt PDF/XML (`INV-003`), Thư viện album mẫu & báo giá 5 NCC (`INV-004`). |
| **TAX** | 6 | Tính VAT xuôi/ngược lệch 1đ (`TAX-001`), Tính đơn giá 4 số lẻ (`TAX-002`), Tính VAT chênh & TNDN (`TAX-003`), Tra cứu MST DN & TNCN (`TAX-004`), Tra cứu BHXH 2 cấp (`TAX-005`), Import CSV BHXH (`TAX-006`). |
| **SIGN** | 7 | Link ký số PDF từ xa (`SIGN-001`), Nút ký số trên phiếu/hợp đồng (`SIGN-002`), Bộ 5 công cụ PDF xử lý tại trình duyệt (`SIGN-003`..`007`). |
| **LIB** | 5 | Kho phần mềm & tài liệu trên **MinIO** hỗ trợ cây thư mục, ZIP/RAR, ảnh, PDF, DOCX, bộ cài >100MB (`LIB-001`, `LIB-002`), 40 Biểu mẫu NH (`LIB-003`), Phân vùng tài liệu nội bộ theo quyền Admin/User (`LIB-004`), Bài viết Markdown (`LIB-005`). |
| **ADM** | 3 | Quản lý tài khoản User/Admin cơ bản (`ADM-001` — bỏ QR 2FA), Nhật ký hoạt động (`ADM-003`), Cấu hình tham số động: thuế suất VAT, bảng giá gói, pháp nhân (`ADM-005`). |

### 1.2. Các nhóm chức năng ĐÃ BỎ / TẠM HOÃN (26 chức năng)

| Nhóm / Mã CN | Số CN | Trạng thái & Lý do |
|---|---|---|
| **CRM (`CRM-001..006`)** | 6 | **Bỏ:** Không quản lý danh bạ 360°, xóa mềm, import/export danh sách khách hàng. |
| **SVC (`SVC-001..004`)** | 4 | **Bỏ:** Không theo dõi vòng đời dịch vụ, gia hạn CKS/HĐĐT, nhắc việc CSKH. |
| **AR (`AR-001..007`)** | 7 | **Bỏ:** Không quản lý sổ công nợ phải thu, FIFO aging, xuất 3 tệp MISA (MISA đảm nhiệm). |
| **AUTH (`AUTH-002, 006, 007`)** | 3 | **Bỏ:** Không dùng 2FA TOTP, không chia RBAC 4 vai trò phức tạp (chỉ Admin / Kế toán), bỏ cấu hình CSRF/CSP cứng (dùng bảo mật mặc định của framework). |
| **AI (`AI-001..003`)** | 3 | **Hoãn sang giai đoạn sau:** OCR ĐKKD/CCCD (`AI-001`) và Trợ lý AI Chat/RAG sẽ triển khai sau khi lõi kế toán ổn định. |
| **Khác (`DOC-007, ADM-002, ADM-004`)** | 3 | **Bỏ:** Không lưu lịch sử phiếu gắn CRM, không cần luồng phê duyệt công nợ đa cấp và báo cáo doanh thu/tuổi nợ. |

---

## 2. ĐỀ XUẤT KIẾN TRÚC, NGÔN NGỮ & FRAMEWORK

### 2.1. Kiến trúc Tổng thể: Modular Monolith + MinIO
Với quy mô **38 chức năng, ~9 bảng dữ liệu**, kiến trúc tối ưu nhất là **Modular Monolith** (1 Frontend SPA + 1 Backend API chia module gọn gàng + PostgreSQL + MinIO), đóng gói bằng **Docker Compose**:
- **Không chia Microservices:** Tránh phức tạp hóa vận hành, giao tiếp mạng và đồng bộ transaction không cần thiết.
- **Tách riêng MinIO Object Storage:** Mọi file nặng (bộ cài Token >100MB, file nén ZIP/RAR, thư mục tài liệu, mẫu DOCX, PDF ký số) upload/download **trực tiếp qua Presigned URL** giữa Trình duyệt ↔ MinIO, không đi qua RAM của Backend.
- **Xử lý nặng tại Trình duyệt (Client-side):** DOCX Slot Engine, 5 công cụ PDF và tính toán VAT chạy trực tiếp trên trình duyệt giúp server cực nhẹ và bảo mật chứng từ.

### 2.2. Bảng đề xuất Ngôn ngữ & Framework

| Thành phần | Đề xuất chính (Khuyên dùng) | Lý do lựa chọn | Phương án thay thế (nếu team quen hơn) |
|---|---|---|---|
| **Frontend** | **React 19 + TypeScript + Vite** | Hệ sinh thái mạnh, SPA định tuyến URL thật (loại bỏ `iframe`), build nhanh. | Vue 3 + TypeScript + Vite |
| **UI & Styling** | **Tailwind CSS + shadcn/ui** | Giao diện tối giản, bảng số liệu mật độ cao, component sạch sẽ, không tốn thời gian CSS thủ công. | Ant Design (nếu ưu tiên bảng/form có sẵn) |
| **Client Engines** | `pizzip`, `docxtemplater`, `docx-preview`, `pdf-lib`, `pdfjs-dist`, `jszip`, `cmdk` | Kế thừa trực tiếp bộ thư viện đã chứng minh chạy ổn từ source tham khảo cho DOCX Engine, 5 công cụ PDF và `Ctrl+K`. | — |
| **Backend API** | **TypeScript + NestJS** *(hoặc **Fastify**)* | **Đồng nhất 100% TypeScript** với FE và source tham khảo; tái sử dụng được ngay logic `docx-engine`, `vat`, `sheet`; cấu trúc module rõ ràng. | **Python 3.12 + FastAPI** (nếu team muốn viết BE bằng Python để tiện mở rộng OCR/AI sau này) |
| **ORM & CSDL** | **PostgreSQL 16 + Prisma** *(hoặc **Drizzle ORM**)* | PostgreSQL ổn định, hỗ trợ full-text search tiếng Việt không dấu; Prisma/Drizzle sinh type an toàn tuyệt đối. | SQLAlchemy + Alembic (nếu dùng FastAPI) |
| **Lưu trữ tệp** | **MinIO (S3-compatible)** via `@aws-sdk/client-s3` | Hỗ trợ cây thư mục (`prefix`), đa định dạng (ZIP/RAR/Ảnh/PDF/DOCX/EXE), Multipart/Presigned URL >100MB, tự chủ hạ tầng. | — |
| **Xác thực** | **JWT (HttpOnly Cookie) hoặc Session + bcrypt/Argon2** | Login Username/Password đơn giản, dễ bảo trì, phân 2 quyền cơ bản (`admin`, `user`). | — |
| **Triển khai** | **Docker + Docker Compose + Nginx** | Đóng gói 4 container (`web`, `api`, `postgres`, `minio`) chạy ổn định trên VPS/Server nội bộ bằng 1 lệnh. | Cloudflare Workers / VPS Linux trực tiếp |

### 2.3. Cấu trúc CSDL tinh gọn (9 Bảng PostgreSQL)
1. `users` *(id, username, password_hash, full_name, role [`admin`|`user`], active, created_at)*
2. `templates` *(id, name, category, provider, description, minio_key, orig_minio_key, fields_json, uses, created_at)*
3. `files` *(id, section, prefix_path, name, mime, size, minio_key, is_internal, created_by, created_at)*
4. `articles` *(id, title, body_markdown, created_by, updated_at)*
5. `bhxh` *(id, ma_tinh, ten_tinh, ma_xa, ten_xa, ma_cq, ten_cq)*
6. `mst_history` *(id, mst, name, data_json, user_id, ts)*
7. `signing_links` *(id, token_hash, file_name, minio_key, signed_minio_key, status, expires_at, created_by)*
8. `system_settings` *(key, value_json, updated_by, updated_at)*
9. `activity_log` *(id, user_id, action, detail, ip, ts)*

---

## 3. LỘ TRÌNH TRIỂN KHAI ĐỀ XUẤT (4–5 TUẦN)

- **Sprint 1 (2 tuần) — Nền tảng, Thuế & Kho MinIO:**
  - Khởi tạo khung `Docker Compose` (`React + NestJS/Fastify + PostgreSQL + MinIO`).
  - Đăng nhập User/Pass, Quản lý tài khoản Admin/User, Giao diện SPA + `Ctrl+K`.
  - Các công cụ tính VAT (lệch 1đ, đơn giá, VAT chênh), Tra cứu MST (DN & TNCN), Tra cứu BHXH 2 cấp + Import CSV.
  - Kho lưu trữ MinIO đa định dạng (cây thư mục, ZIP/RAR, ảnh, PDF, bộ cài >100MB), 40 Biểu mẫu NH, Bài viết Markdown.
- **Sprint 2 (2–3 tuần) — Phiếu DOCX, PDF & Tự động hóa HĐĐT:**
  - DOCX Engine tự nhận diện slot, điền mẫu nhanh từ Tra MST, Hợp đồng bảng giá động đọc tiền bằng chữ, Xuất DOCX & In A4.
  - Bộ 5 Công cụ PDF client-side & Luồng Ký số PDF (USB Token / Link ký từ xa).
  - Tiện ích MS-Invoice (Tra cứu TK01-MS, Khởi tạo mẫu HĐĐT, Tải hàng loạt PDF/XML) & Cấu hình tham số động.
- **Giai đoạn mở rộng (Khi có nhu cầu):** Bổ sung `AI-001` (OCR ĐKKD/CCCD), `AI-002/003` (Trợ lý AI).
