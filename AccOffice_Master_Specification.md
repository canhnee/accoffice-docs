﻿﻿# ĐẶC TẢ HỆ THỐNG TỔNG THỂ — ACCOFFICE (INTERNAL ACCOUNTING & AGENCY OPERATIONS SYSTEM)

**Phiên bản:** 1.0  
**Ngày lập:** 15/12/2026  
**Trạng thái:** Sẵn sàng thẩm định & triển khai  

---

## PHẦN 1 – TỔNG QUAN DỰ ÁN (PROJECT OVERVIEW)

### 1.1. Bối cảnh & Mục tiêu sản phẩm
**AccOffice** là hệ thống quản trị nghiệp vụ kế toán nội bộ, chăm sóc khách hàng doanh nghiệp/hộ kinh doanh (CRM), quản lý dịch vụ số (Chữ ký số - CKS, Hóa đơn điện tử - HĐĐT, Bảo hiểm xã hội - BHXH), theo dõi công nợ phải thu và bộ công cụ tác nghiệp kế toán chuyên biệt.

Dự án **không** sao chép nguyên trạng một website hay mã nguồn sẵn có nào, mà hướng tới:
- **Kế thừa trọn vẹn giá trị nghiệp vụ:** Tổng hợp đầy đủ các công cụ thực chiến từ hai nguồn khảo sát độc lập (tính thuế/VAT chuẩn làm tròn hóa đơn, tra cứu MST/BHXH 2 cấp, engine tự động gắn thẻ DOCX, công cụ PDF client-side, tự động hóa HĐĐT, quản lý khách hàng – dịch vụ – gia hạn – công nợ FIFO aging).
- **Khắc phục triệt để điểm yếu:** Giải quyết các lỗ hổng về thiếu hụt CRM/công nợ trên hệ thống tham khảo thực tế, khắc phục hạn chế kiến trúc (TOTP-only scan, thiếu phân quyền chi tiết, chưa có quy trình phê duyệt, chưa lưu lịch sử gia hạn, chưa có hạn thanh toán và xuất MISA) trong mã nguồn tham khảo.
- **Tái thiết kế trải nghiệm doanh nghiệp:** Xây dựng giao diện tối giản, chuyên nghiệp, ưu tiên mật độ thông tin hợp lý, tốc độ nhập liệu và tính toàn vẹn dữ liệu kế toán.

### 1.2. Phạm vi hệ thống (Scope)
- **Trong phạm vi (In-scope):**
  - Xác thực đa lớp (Tài khoản/Mật khẩu + TOTP 2FA), phân quyền RBAC 4 vai trò, bảo mật phiên & CSRF/CSP.
  - Bảng điều khiển điều hành (Dashboard) & điều hướng SPA không dùng iframe.
  - CRM Khách hàng 360°, quản lý dịch vụ (CKS/HĐĐT/BHXH/Khác), theo dõi & nhắc việc gia hạn có lưu lịch sử.
  - Sổ công nợ phải thu (AR), hạn thanh toán, phân tích tuổi nợ FIFO, xuất báo cáo Excel 2 sheet & xuất 3 tệp Import MISA.
  - Hệ thống tạo phiếu yêu cầu & hợp đồng động trên nền DOCX Engine, tích hợp bảng giá hợp đồng và lưu lịch sử phiếu.
  - Tiện ích & tự động hóa HĐĐT (tra cứu TK01, khởi tạo mẫu, tải hóa đơn hàng loạt, album mẫu & báo giá).
  - Công cụ tính VAT xuôi/ngược, tính đơn giá, tính VAT chênh lệch, tra cứu MST & mã cơ quan BHXH 2 cấp.
  - Ký số PDF từ xa & bộ 5 công cụ PDF xử lý tại trình duyệt.
  - Thư viện phần mềm, biểu mẫu ngân hàng, tài liệu mật phân quyền & cơ sở tri thức Markdown.
  - Trích xuất OCR giấy tờ bằng AI & Trợ lý AI có streaming và RAG phân quyền.
  - Quản trị người dùng, hàng đợi phê duyệt, Audit Log lưu vết trước/sau, báo cáo quản trị & cấu hình động.
- **Ngoài phạm vi (Out-of-scope giai đoạn đầu):**
  - Không thay thế phần mềm kế toán hạch toán tổng hợp chính thức (MISA SME.NET / AMIS); AccOffice đóng vai trò hệ thống tác nghiệp đầu vào và xuất dữ liệu chuẩn sang MISA.
  - Không tích hợp cổng thanh toán thương mại bán lẻ (SePay thu phí người dùng cuối) vì AccOffice là phần mềm nội bộ doanh nghiệp.

### 1.3. Đối tượng sử dụng
1. **System Admin (Quản trị hệ thống):** Quản lý tài khoản, 2FA, phân quyền, kho phần mềm/tài liệu, cấu hình hệ thống, xem Audit Log.
2. **Kế toán trưởng / Quản lý (Chief Accountant / Manager):** Giám sát công nợ, tuổi nợ, duyệt bút toán điều chỉnh/xóa dữ liệu, duyệt xuất MISA, xem báo cáo quản trị, quản lý cấu hình nghiệp vụ.
3. **Nhân viên Kế toán (Accounting Staff):** Tạo phiếu/hợp đồng, ghi nhận công nợ/thu tiền, xuất báo cáo đối chiếu, tra cứu MST/BHXH, thao tác HĐĐT, tính VAT.
4. **Nhân viên Kinh doanh / CSKH (Sales / Support):** Quản lý danh bạ khách hàng, đăng ký/gia hạn dịch vụ, theo dõi dịch vụ sắp hết hạn, tạo phiếu yêu cầu cho khách, sử dụng công cụ PDF/OCR.

### 1.4. Nguyên tắc thiết kế cốt lõi
- **Toàn vẹn dữ liệu kế toán:** Số tiền lưu nguyên VND; không xóa cứng chứng từ đã khóa sổ/đã xuất MISA; mọi điều chỉnh đều qua phê duyệt và lưu vết trước/sau.
- **Giảm thao tác lặp lại:** Liên thông dữ liệu 1 chạm giữa Tra cứu MST / AI OCR ↔ CRM ↔ Tạo Phiếu/Hợp đồng ↔ Dịch vụ ↔ Công nợ.
- **Tách bạch nguồn tin & mức xác minh:** Mọi kết luận trong đặc tả đều gắn thẻ nguồn và trạng thái xác minh minh bạch.

---

## PHẦN 2 – PHƯƠNG PHÁP NGHIÊN CỨU & TRUY VẾT NGUỒN (RESEARCH METHODOLOGY & SOURCE TRACEABILITY)

### 2.1. Quy trình khảo sát độc lập
Quá trình nghiên cứu được thực hiện độc lập trên hai nguồn trước khi đối chiếu và hợp nhất:
1. **Khảo sát Nguồn A (Website thực tế `htechvn.net`):** Thực hiện hoàn toàn ở chế độ **chỉ đọc (Read-Only)** bằng trình duyệt Chrome và Chrome DevTools. Tuyệt đối không tạo, sửa, xóa, phát hành chứng từ hay thực hiện giao dịch thật.
2. **Khảo sát Nguồn B (Mã nguồn tham khảo `ast-tech-portal`):** Phân tích toàn bộ mã nguồn tĩnh (`migrations/*.sql`, `src/worker/*.ts`, `src/client/*.ts`, `scripts/*.mjs`, `docs/de-xuat-tich-hop-misa.md`, `README.md`) mà không chỉnh sửa bất kỳ tệp nào.

### 2.2. Quy ước gắn thẻ nguồn & Trạng thái xác minh
- **`[SRC-A]`**: Phát hiện trực tiếp từ giao diện/DOM/luồng thao tác trên `htechvn.net`.
- **`[SRC-A-DEVTOOLS]`**: Phát hiện từ Chrome DevTools (Network, Console, cấu trúc request/response, thư viện client). Không lưu cookie, token, mật khẩu.
- **`[SRC-B]`**: Phát hiện trực tiếp từ mã nguồn `C:\projects\acc-office\thamkhao`.
- **`[BA-DERIVED]`**: Kết luận tổng hợp/đối chiếu từ nhiều bằng chứng của Nguồn A và Nguồn B.
- **`[BA-PROPOSED]`**: Tính năng, quy tắc nghiệp vụ hoặc thiết kế kiến trúc mới được BA đề xuất.

Trạng thái xác minh: `Verified` (đã xác minh trực tiếp), `Partially Verified` (xác minh một phần), `Inferred` (suy luận từ bằng chứng), `Proposed` (đề xuất mới), `Pending` (chưa đủ dữ liệu do giới hạn chỉ đọc/chưa có mẫu thực tế).

### 2.3. Bảng tổng hợp các nguồn khảo sát chính

| Mã nguồn | Đối tượng khảo sát | Phạm vi đã kiểm tra | Hạn chế / Lưu ý (Read-Only) | Trạng thái |
|---|---|---|---|---|
| `[SRC-A]` | Cổng `htechvn.net` + 3 subdomain (`invoice-builder`, `invoice-downloader`, `tracuumst`) | 18 phân hệ/màn hình, 23 mẫu phiếu/hợp đồng, bảng báo giá 5 NCC, 7 album mẫu HĐ, 40 biểu mẫu NH, 6 thư mục phần mềm | Không submit tạo phiếu, không chạy OCR/ký số thật, không vào `/modules/noibo/` (khóa PIN) | Verified |
| `[SRC-A-DEVTOOLS]` | Network & DOM trên `htechvn.net` | Stack PHP/Nginx/Bootstrap 5.3.3, iframe shell `#main-frame`, endpoint `/sync.php`, cấu trúc SePay/visits/login | Các endpoint POST nhạy cảm chỉ ghi nhận cấu trúc form/JS, không gửi request ghi dữ liệu | Verified / Inferred |
| `[SRC-B]` | Mã nguồn `C:\projects\acc-office\thamkhao` | Toàn bộ 3 file SQL migration (13 bảng), 8 file Worker API, 20 file Client TS, 3 script và 2 file tài liệu | Không thay đổi mã nguồn tham khảo | Verified |

---

## PHẦN 3 – TỔNG QUAN CHỨC NĂNG HỆ THỐNG (SYSTEM FUNCTIONAL OVERVIEW)

### 3.1. Danh mục 12 Module của AccOffice
1. **`AUTH` – Xác thực, Phân quyền & Bảo mật:** Đăng nhập tài khoản/mật khẩu + 2FA TOTP, chống brute-force theo IP/tài khoản, quản lý phiên, RBAC 4 vai trò, CSRF/CSP.
2. **`DASH` – Bảng điều khiển & Không gian làm việc:** Dashboard theo vai trò, điều hướng SPA có URL rõ ràng, Command Palette (`Ctrl+K`), ghim công cụ cá nhân.
3. **`CRM` – Quản lý Khách hàng:** Danh bạ tìm kiếm không dấu, tạo/sửa kèm tra cứu MST, Hồ sơ khách hàng 360°, xóa mềm, Import/Export CSV & XLSX.
4. **`SVC` – Quản lý Dịch vụ & Gia hạn:** Quản lý vòng đời CKS/HĐĐT/BHXH/Khác, gia hạn nhanh 1-click có lưu lịch sử gia hạn, màn hình cảnh báo sắp hết hạn, nhắc việc tự động.
5. **`AR` – Công nợ Phải thu, Sổ chi tiết & Tích hợp MISA:** Bút toán Nợ/Có, hạn thanh toán & đối trừ hóa đơn, phân tích tuổi nợ FIFO 4 nhóm, xuất Excel 2 sheet, điều chỉnh có phê duyệt, xuất 3 file Import MISA, biên bản đối chiếu.
6. **`DOC` – Tạo Phiếu Yêu cầu, Hợp đồng & Quản trị Mẫu DOCX:** Kho mẫu phân loại theo NCC, DOCX Engine tự nhận diện 4 loại slot & gắn thẻ `{key}`, điền thông minh từ CRM/MST/OCR, hợp đồng có bảng giá động & đọc số thành chữ, xuất DOCX/A4 PDF, lưu lịch sử phiếu.
7. **`INV` – Tiện ích & Tự động hóa Hóa đơn điện tử:** Tra cứu trạng thái TK01-MS, khởi tạo mẫu HĐĐT tự động, lọc & tải HĐ hàng loạt PDF/XML, thư viện album mẫu & báo giá NCC.
8. **`TAX` – Tính toán Thuế, Tra cứu MST & Cơ quan BHXH:** Tính VAT xuôi/ngược chuẩn làm tròn 1đ, tính đơn giá chi tiết, tính VAT chênh lệch & TNDN, tra cứu MST DN/TNCN, tra cứu mã CQ BHXH 2 cấp & import danh mục.
9. **`SIGN` – Ký số PDF & Xử lý Tài liệu PDF:** Tạo liên kết ký số từ xa, ký số trực tiếp từ phiếu/hợp đồng, bộ 5 công cụ PDF client-side (Merge, PDF→PNG, Img→PDF, Nén PDF, Word→PDF).
10. **`LIB` – Thư viện Tài liệu, Biểu mẫu, Phần mềm & Tri thức:** Kho phần mềm hỗ trợ file >100MB, biểu mẫu 40 ngân hàng đã chuẩn hóa, phân vùng tài liệu mật theo RBAC, kho bài viết hướng dẫn Markdown.
11. **`AI` – Trợ lý AI & Trích xuất Tài liệu OCR:** Trích xuất 13 trường từ ĐKKD/CCCD có kiểm soát hạn mức, Trợ lý AI chat streaming có tóm tắt ngữ cảnh & RAG phân quyền.
12. **`ADM` – Quản trị Hệ thống, Phê duyệt, Nhật ký & Báo cáo:** Quản lý người dùng & 2FA, hàng đợi phê duyệt nghiệp vụ nhạy cảm, Audit Log lưu vết trước/sau, báo cáo quản trị, cấu hình tham số động.

### 3.2. Sơ đồ phân cấp chức năng (Functional Hierarchy)

```mermaid
flowchart TD
    SYS["AccOffice - Hệ thống Kế toán & Vận hành Nội bộ"]
    SYS --> G1["Nền tảng & Điều hành"]
    SYS --> G2["Khách hàng, Dịch vụ & Công nợ"]
    SYS --> G3["Tác nghiệp Chứng từ & Hóa đơn"]
    SYS --> G4["Công cụ Hỗ trợ, Tri thức & AI"]

    G1 --> AUTH["AUTH: Xác thực, 2FA & RBAC"]
    G1 --> DASH["DASH: Dashboard & Command Palette"]
    G1 --> ADM["ADM: Phê duyệt, Audit Log & Cấu hình"]

    G2 --> CRM["CRM: Danh bạ & Hồ sơ 360°"]
    G2 --> SVC["SVC: Dịch vụ & Lịch sử Gia hạn"]
    G2 --> AR["AR: Sổ công nợ, FIFO Aging & Xuất MISA"]

    G3 --> DOC["DOC: Mẫu DOCX động, Phiếu YC & Hợp đồng"]
    G3 --> INV["INV: TK01, Tạo mẫu & Tải HĐĐT hàng loạt"]
    G3 --> SIGN["SIGN: Ký số từ xa & 5 Công cụ PDF"]

    G4 --> TAX["TAX: Tính VAT, Chênh lệch, MST & BHXH"]
    G4 --> LIB["LIB: Phần mềm, Biểu mẫu NH & Tri thức"]
    G4 --> AI["AI: OCR Giấy tờ & Trợ lý AI RAG"]
```

### 3.3. Ma trận phân quyền theo vai trò (RBAC Matrix) `[BA-PROPOSED]`

| Nhóm chức năng / Hành động | System Admin | Kế toán trưởng | Nhân viên Kế toán | Kinh doanh / CSKH |
|---|---|---|---|---|
| Quản trị User, 2FA, Cấu hình hệ thống | Toàn quyền | Xem cấu hình / Sửa tham số nghiệp vụ | Không | Không |
| Xem Audit Log | Toàn quyền | Xem & Lọc | Không | Không |
| Phê duyệt (Xóa KH, Sửa/Hủy Công nợ, Xuất MISA) | Duyệt | Duyệt chính | Gửi yêu cầu | Gửi yêu cầu (KH) |
| CRM Khách hàng & Dịch vụ | Xem / Sửa / Xóa | Xem / Sửa / Xóa mềm | Xem / Thêm / Sửa | Xem / Thêm / Sửa |
| Công nợ Phải thu & Báo cáo Tuổi nợ | Xem | Toàn quyền + Xuất MISA | Ghi Nợ/Có + Xuất đối chiếu | Chỉ xem tổng dư nợ (tùy cấu hình) |
| Tạo Phiếu YC, Hợp đồng & Ký số | Toàn quyền + Quản lý mẫu | Toàn quyền + Quản lý mẫu | Tạo / Xuất / Ký | Tạo / Xuất / Ký |
| Tiện ích HĐĐT, VAT, MST, BHXH, PDF, AI | Sử dụng | Sử dụng | Sử dụng | Sử dụng |
| Kho phần mềm & Bài viết Markdown | Quản lý (Thêm/Sửa/Xóa) | Đọc / Tải | Đọc / Tải | Đọc / Tải |
| Phân vùng Tài liệu mật nội bộ | Toàn quyền | Xem / Tải | Không | Không |

### 3.4. Mối liên hệ giữa các Module `[BA-DERIVED]`
- **`TAX` (Tra cứu MST) & `AI` (OCR)** cung cấp dữ liệu đầu vào tự động cho **`CRM`** (tạo khách hàng) và **`DOC`** (điền phiếu/hợp đồng).
- **`CRM`** là trung tâm liên kết tới **`SVC`** (dịch vụ đang dùng), **`DOC`** (lịch sử phiếu đã tạo) và **`AR`** (sổ cái công nợ).
- **`SVC`** khi đăng ký mới hoặc gia hạn có thể sinh trực tiếp yêu cầu tạo hợp đồng ở **`DOC`** và bút toán ghi nợ ở **`AR`**.
- **`DOC`** kết xuất PDF có thể chuyển thẳng sang **`SIGN`** để ký số bằng Token hoặc tạo link ký từ xa.
- **`AR`** xuất dữ liệu đã đối soát sang phần mềm kế toán **MISA**, chịu sự kiểm soát phê duyệt và lưu vết của **`ADM`**.

---

## PHẦN 4 – PHÂN TÍCH NGHIỆP VỤ CHI TIẾT (DETAILED BUSINESS ANALYSIS)

### 4.1. Module `AUTH` – Xác thực, Phân quyền & Bảo mật `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Đảm bảo chỉ nhân sự nội bộ hợp lệ mới truy cập được dữ liệu kế toán/khách hàng nhạy cảm; bảo vệ hệ thống trước brute-force, CSRF, XSS và chiếm quyền phiên.
- **Actors:** Tất cả người dùng, System Admin, Hệ thống.
- **Preconditions:** Tài khoản đã được Admin tạo và kích hoạt (`active = 1`), đã thiết lập mật khẩu và mã khóa TOTP 2FA.
- **Main Flow:**
  1. Người dùng nhập Tên đăng nhập/Email và Mật khẩu (`AUTH-001`).
  2. Hệ thống xác minh mật khẩu băm và trạng thái `active`, yêu cầu bước 2 nhập mã TOTP 6 số (`AUTH-002`).
  3. Hệ thống giải mã `totp_secret` của đúng user đó, kiểm tra khớp trong cửa sổ ±1 bước (30s) và cập nhật nguyên tử `last_totp_step` để chống replay.
  4. Hệ thống cấp cookie phiên `HttpOnly; SameSite=Lax; Secure` chứa `session_version` và ghi Audit Log.
- **Alternative Flow:** Người dùng bấm "Đăng xuất mọi thiết bị" (`AUTH-004`) → Hệ thống tăng `session_version`, vô hiệu hóa toàn bộ phiên cũ ngay lập tức.
- **Exception Flow:**
  - Nhập sai mật khẩu hoặc OTP quá ngưỡng (8 lần/IP hoặc 5 lần/tài khoản trong 15 phút) → Khóa tạm thời đúng IP/tài khoản vi phạm (`HTTP 429`), **không** khóa toàn hệ thống (`AUTH-003`).
  - Request thay đổi dữ liệu thiếu hoặc sai `Origin` → Từ chối `HTTP 403` (`AUTH-007`).
- **Business Rules:** Không quét toàn bộ bảng `users` khi kiểm tra OTP; không lưu TOTP secret dạng plain-text; kiểm tra quyền RBAC (`AUTH-006`) ở cả server middleware và UI.

### 4.2. Module `DASH` – Bảng điều khiển & Không gian làm việc `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Cung cấp điểm khởi đầu tập trung, giúp nhân viên nắm bắt ngay việc cần làm (dịch vụ sắp hết hạn, công nợ quá hạn, phiếu chờ duyệt) và nhảy nhanh đến mọi chức năng qua `Ctrl+K`.
- **Actors:** Tất cả người dùng.
- **Main Flow:** Sau khi đăng nhập, hệ thống tải Dashboard theo vai trò (`DASH-001`), hiển thị KPI theo múi giờ Việt Nam (UTC+7), danh sách dịch vụ khẩn cấp kèm nút gọi `tel:` và lối tắt cá nhân (`DASH-003`). Người dùng điều hướng qua Sidebar hoặc Command Palette (`DASH-002`) với URL thay đổi trực tiếp (không dùng iframe).
- **Edge Cases:** Nhân viên Kinh doanh/CSKH bị giới hạn xem tổng hợp tài chính toàn công ty nếu chính sách RBAC không cho phép.

### 4.3. Module `CRM` – Quản lý Khách hàng `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Xây dựng danh bạ khách hàng doanh nghiệp & hộ kinh doanh duy nhất, loại bỏ việc nhập lại thông tin khi tạo phiếu, đăng ký dịch vụ hay ghi công nợ.
- **Actors:** Kế toán, Kinh doanh/CSKH, Kế toán trưởng, System Admin.
- **Main Flow:** Tìm kiếm không dấu đa trường phân trang (`CRM-001`) → Tạo/cập nhật khách hàng bằng nút "Tra MST" tự điền Tên & Địa chỉ (`CRM-002`) → Xem Hồ sơ 360° (`CRM-003`) gồm thông tin liên hệ, dịch vụ, sổ công nợ và lịch sử phiếu.
- **Alternative Flow:** Import hàng loạt từ CSV/Excel (`CRM-005`) hoặc Xuất CSV/XLSX (`CRM-006`).
- **Exception Flow:** Trùng MST khi tạo mới hoặc trong file import → Trả về lỗi `HTTP 409` / danh sách số dòng lỗi cụ thể; chặn xóa cứng khách hàng đã có bút toán khóa sổ (`CRM-004`).
- **Business Rules:** MST 13 số tự chuẩn hóa thành `10-3`; hỗ trợ 10 số, `10-3`, 12 số (HKD) và để trống với khách cá nhân; ô trống trong file import không ghi đè dữ liệu hiện có.

### 4.4. Module `SVC` – Quản lý Dịch vụ & Gia hạn `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Theo dõi vòng đời gói CKS, HĐĐT, BHXH của từng khách hàng, chủ động nhắc gia hạn trước khi hết hạn để không mất doanh thu tái tục.
- **Actors:** Kinh doanh/CSKH, Kế toán, Kế toán trưởng.
- **Main Flow:** Đăng ký dịch vụ gắn khách hàng (`SVC-001`) → Theo dõi danh sách sắp hết hạn 7/30/60/90 ngày (`SVC-003`) hoặc nhận nhắc việc tự động (`SVC-004`) → Thực hiện gia hạn 1-click (`+30 ngày`, `+1/2/3 năm`) (`SVC-002`).
- **Business Rules:** Khi gia hạn `+N năm`, `start_date` mới = `expiry_date` cũ, `expiry_date` mới = `expiry_date` cũ + N năm, đồng thời **bắt buộc ghi 1 bản ghi vào lịch sử gia hạn** (không ghi đè mất dấu vết cũ); tùy chọn sinh thẳng bút toán ghi nợ vào `AR`.

```mermaid
flowchart TD
    S1["Cron / Bộ lọc quét dịch vụ Active (UTC+7)"] --> S2{"Còn <= 60 ngày hoặc quá hạn?"}
    S2 -- Không --> S1
    S2 -- Có --> S3["Phân loại mức độ: Đỏ (<=7d / Quá hạn), Vàng (<=30d), Xanh (<=60d)"]
    S3 --> S4["Tạo nhắc việc CSKH theo mốc 30/15/7 ngày (tránh trùng lặp)"]
    S4 --> S5["CSKH liên hệ khách & cập nhật trạng thái (Đã liên hệ / Chốt gia hạn)"]
    S5 --> S6{"Khách đồng ý gia hạn?"}
    S6 -- Không / Ngừng --> S7["Chuyển trạng thái dịch vụ: Stopped + Ghi chú"]
    S6 -- Có --> S8["Bấm Gia hạn nhanh (+30d / +1y / +2y / +3y)"]
    S8 --> S9["Lưu bản ghi vào Service_Renewal_History + Cập nhật hạn mới"]
    S9 --> S10["Tùy chọn: Sinh bút toán Nợ (AR) & Tạo Phiếu/HĐ gia hạn (DOC)"]
```

### 4.5. Module `AR` – Công nợ Phải thu, Sổ chi tiết & Tích hợp MISA `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Kiểm soát chính xác số dư phải thu từng khách hàng, phân tích tuổi nợ FIFO/theo hóa đơn và xuất dữ liệu sạch sang phần mềm kế toán MISA mà không phải nhập liệu 2 lần.
- **Actors:** Kế toán, Kế toán trưởng, System Admin.
- **Main Flow:** Ghi nhận bút toán Nợ (gắn dịch vụ, hạn thanh toán) hoặc Thu tiền (tiền mặt/chuyển khoản, nút Thu hết/Thu 50%) (`AR-001`) → Đối trừ thanh toán (`AR-002`) → Xem báo cáo tổng hợp & tuổi nợ FIFO 4 nhóm (`AR-003`) → Xuất Excel 2 sheet (`AR-004`) hoặc Xuất 3 file Import MISA (`AR-006`).
- **Exception Flow:** Phát hiện sai sót → Nhân viên gửi yêu cầu điều chỉnh/xóa lên Kế toán trưởng (`AR-005`, `ADM-002`); nếu đã khóa sổ hoặc đã xuất MISA thì bắt buộc lập bút toán đảo/điều chỉnh.

```mermaid
flowchart TD
    A1["Kế toán chọn kỳ xuất dữ liệu MISA & Cấu hình TK mặc định"] --> A2["Lọc KH & Bút toán Nợ/Có có exported_at IS NULL"]
    A2 --> A3{"Có dữ liệu chưa xuất?"}
    A3 -- Không --> A4["Thông báo: Không có chứng từ mới cần xuất"]
    A3 -- Có --> A5["Kiểm tra Mã MISA (mặc định = MST) & Phương thức TT (111/112)"]
    A5 --> A6{"Hợp lệ toàn bộ?"}
    A6 -- Lỗi thiếu mã --> A7["Hiển thị danh sách chứng từ thiếu thông tin để bổ sung"]
    A6 -- Hợp lệ --> A8["Sinh 3 file Excel riêng: 1. Danh mục KH, 2. Bán hàng, 3. Thu tiền"]
    A8 --> A9["Cập nhật exported_at = NOW() cho các bản ghi đã xuất"]
    A9 --> A10["Ghi Audit Log: Xuất MISA thành công"]
```

### 4.6. Module `DOC` – Tạo Phiếu Yêu cầu, Hợp đồng & Quản trị Mẫu DOCX `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Hợp nhất sức mạnh của 23 mẫu phiếu/hợp đồng thực tế (`[SRC-A]`) với DOCX Engine tự động gắn thẻ (`[SRC-B]`), giúp Admin tự thêm/sửa mẫu không cần lập trình viên và nhân viên tạo phiếu/hợp đồng trong vài giây từ CRM/MST/OCR.
- **Actors:** System Admin, Kế toán trưởng, Kế toán, Kinh doanh/CSKH.
- **Main Flow:**
  1. Admin tải lên `.docx` gốc → `detectSlots` nhận diện 4 loại vị trí (`colon`, `dots`, `checkbox`, `cell`) (`DOC-002`) → Admin rà soát nhãn/kiểu (radio hay multi-select) → `applyTags` + dry-run test → Lưu kho mẫu (`DOC-003`).
  2. Nhân viên chọn mẫu từ thư viện có tìm kiếm & lọc NCC (`DOC-001`) → Chọn khách hàng CRM / Tra MST / Quét OCR để tự điền (`DOC-004`). Nếu là Hợp đồng, nhập bảng dòng gói cước để tự tính thành tiền & đọc số thành chữ (`DOC-005`).
  3. Xem trước, tải `.docx` hoặc in/lưu PDF chuẩn A4 (`DOC-006`), đồng thời lưu lịch sử phiếu vào hồ sơ khách hàng (`DOC-007`).

```mermaid
flowchart TD
    D1["Nhân viên chọn Mẫu Phiếu / Hợp đồng (DOC-001)"] --> D2{"Chọn nguồn điền nhanh"}
    D2 -- Từ CRM --> D3["Nạp thông tin KH + Dịch vụ (MST, Địa chỉ, Serial, Gói)"]
    D2 -- Từ Tra cứu MST --> D4["Gọi API MST điền Tên đơn vị, Địa chỉ"]
    D2 -- Từ AI OCR --> D5["Upload ảnh ĐKKD/CCCD trích xuất 13 trường"]
    D3 --> D6["Tự điền ngày ký & địa điểm ký gần nhất"]
    D4 --> D6
    D5 --> D6
    D6 --> D7{"Mẫu là Hợp đồng có bảng giá?"}
    D7 -- Có --> D8["Nhập dòng gói cước -> Tự tính tổng tiền & chữ tiếng Việt"]
    D7 -- Không --> D9["Kiểm tra & chỉnh sửa các trường / checkbox"]
    D8 --> D9
    D9 --> D10["Chạy DOCX Engine: matchFonts, dotLeaders/wordLeaders, setCheckboxes"]
    D10 --> D11["Xuất DOCX / In PDF chuẩn A4 / Chuyển thẳng sang Ký số (SIGN-002)"]
    D11 --> D12["Lưu snapshot vào Lịch sử phiếu khách hàng & tăng bộ đếm"]
```

### 4.7. Module `INV` – Tiện ích & Tự động hóa Hóa đơn điện tử `[SRC-A]` `[BA-PROPOSED]`
- **Business Objective:** Tiết kiệm thời gian thao tác lặp lại trên cổng Hóa đơn điện tử (đặc biệt MS-Invoice) khi kiểm tra TK01, khởi tạo mẫu lần đầu và tải hàng loạt hóa đơn PDF/XML.
- **Actors:** Kế toán, Kinh doanh/CSKH, Kế toán trưởng.
- **Main Flow:** Tra cứu mã thông điệp TK01 (`INV-001`), Khởi tạo mẫu HĐĐT tự động (`INV-002`), Lọc & tải hàng loạt PDF/XML hoặc gộp 1 PDF (`INV-003`), Tra cứu album mẫu & báo giá 5 NCC (`INV-004`).
- **Business Rules:** Bảo mật thông tin đăng nhập cổng HĐĐT (mã hóa/token phiên, không lưu plain-text); chỉ tải hóa đơn có mã CQT.

```mermaid
flowchart LR
    I1["Chọn nghiệp vụ HĐĐT"] --> I2["Tra cứu TK01-MS (INV-001)"]
    I1 --> I3["Khởi tạo mẫu HĐĐT (INV-002)"]
    I1 --> I4["Tải HĐĐT hàng loạt (INV-003)"]
    I2 --> I2a["Nhập mã bắt đầu bằng V -> Trả về trạng thái"]
    I3 --> I3a["Chọn loại HĐ, ký hiệu 2 ký tự cuối, màu, QR, trường tùy chọn -> Khởi tạo"]
    I4 --> I4a["Chọn khoảng ngày, MST/KH, PDF/XML/Gộp PDF -> Xuất ZIP hoặc PDF"]
```

### 4.8. Module `TAX` – Tính toán Thuế, Tra cứu MST & Cơ quan BHXH `[SRC-A]` `[SRC-B]`
- **Business Objective:** Cung cấp các công cụ tính toán thuế chính xác tuyệt đối theo quy chuẩn hóa đơn Việt Nam và tra cứu nhanh MST, mã cơ quan BHXH theo địa giới hành chính 2 cấp mới.
- **Main Flow:** Tính VAT xuôi/ngược giải bài toán lệch 1 đồng (`TAX-001`), Tính đơn giá 4 chữ số thập phân (`TAX-002`), Tính VAT chênh lệch & thuế TNDN theo bảng giá động (`TAX-003`), Tra cứu MST DN/TNCN kèm cache 1h & đối chiếu CRM (`TAX-004`), Tra cứu mã CQ BHXH 2 cấp (`TAX-005`) và Import danh mục BHXH an toàn (`TAX-006`).

### 4.9. Module `SIGN` – Ký số PDF & Xử lý Tài liệu PDF `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Cho phép khách hàng ký số PDF từ xa qua liên kết bảo mật và xử lý các tác vụ PDF hàng ngày ngay trên trình duyệt để bảo vệ dữ liệu nhạy cảm.
- **Main Flow:** Tạo liên kết ký số PDF từ xa có TTL (`SIGN-001`), Ký số trực tiếp từ phiếu/hợp đồng vừa tạo (`SIGN-002`), và 5 công cụ PDF 100% client-side: Merge (`SIGN-003`), PDF→PNG (`SIGN-004`), Ảnh→PDF (`SIGN-005`), Nén PDF (`SIGN-006`), Word→PDF (`SIGN-007`).

```mermaid
flowchart TD
    P1["Hoàn thiện Phiếu/Hợp đồng (DOC) hoặc Tải lên PDF <= 25MB"] --> P2{"Chọn hình thức ký"}
    P2 -- Ký trực tiếp --> P3["Gọi ký số qua USB Token nội bộ -> Lưu PDF đã ký"]
    P2 -- Gửi khách ký từ xa --> P4["Sinh Token liên kết duy nhất + Đặt thời hạn TTL"]
    P4 --> P5["Gửi link qua Zalo/Email cho khách hàng"]
    P5 --> P6["Khách mở link -> Ký số trên trình duyệt"]
    P6 --> P7["Cập nhật trạng thái Đã ký + Lưu PDF hoàn chỉnh vào Hồ sơ KH"]
```

### 4.10. Module `LIB` – Thư viện Tài liệu, Biểu mẫu, Phần mềm & Tri thức `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Tập trung hóa kho bộ cài Token/Driver/Java, biểu mẫu 40 ngân hàng đã chuẩn hóa, tài liệu mật phân quyền và kho bài viết hướng dẫn kỹ thuật Markdown.
- **Main Flow:** Nhân viên tìm kiếm, xem trước PDF/ảnh hoặc tải về (`LIB-001`, `LIB-003`, `LIB-005`); Admin tải lên tệp lớn >100MB qua multipart/presigned URL (`LIB-002`), quản lý bài viết Markdown; Kế toán trưởng/Admin truy cập phân vùng tài liệu mật qua RBAC (`LIB-004`).

### 4.11. Module `AI` – Trợ lý AI & Trích xuất Tài liệu OCR `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Tự động hóa khâu nhập liệu từ ảnh/PDF ĐKKD và CCCD, đồng thời hỗ trợ nhân viên tra cứu nghiệp vụ và dữ liệu nội bộ qua trợ lý AI có kiểm soát chi phí.
- **Main Flow:** Tải 1–3 ảnh/PDF lên để AI trích xuất JSON 13 trường có hạn mức lượt/ngày (`AI-001`); Chat với trợ lý AI streaming có tóm tắt hội thoại dài (`AI-002`) và RAG truy xuất bài viết/BHXH/CRM theo đúng quyền RBAC (`AI-003`).

### 4.12. Module `ADM` – Quản trị Hệ thống, Phê duyệt, Nhật ký & Báo cáo `[SRC-B]` `[BA-PROPOSED]`
- **Business Objective:** Đảm bảo tính minh bạch, kiểm soát nội bộ và khả năng vận hành dài hạn không cần sửa code khi thay đổi tham số thuế/giá/tài khoản.
- **Main Flow:** Quản lý user & cấp lại 2FA (`ADM-001`), Duyệt các yêu cầu nhạy cảm (`ADM-002`), Tra cứu Audit Log có diff trước/sau (`ADM-003`), Xem báo cáo quản trị (`ADM-004`) và Cấu hình tham số động (`ADM-005`).

---

### 4.13. Quy trình Vòng đời Đơn hàng Dịch vụ End-to-End (Order-to-Cash) `[BA-PROPOSED]`
- **Business Objective:** Hợp nhất các thao tác rời rạc giữa Kinh doanh/CSKH và Kế toán thành 1 luồng xuyên suốt từ lúc tiếp nhận khách hàng mới đến khi hạch toán và xuất sang MISA.
- **Main Flow:**
  1. **Tiếp nhận & Định danh (`CSKH/Kế toán`):** Tra cứu MST (`TAX-004`) hoặc tải ĐKKD/CCCD quét AI OCR (`AI-001`) để tạo/cập nhật Hồ sơ Khách hàng 360° (`CRM-002`).
  2. **Lập hồ sơ & Hợp đồng (`CSKH/Kế toán`):** Chọn mẫu phiếu yêu cầu / hợp đồng (`DOC-001`), hệ thống tự đổ thông tin từ CRM 360°, tính bảng giá gói cước & đọc tiền bằng chữ (`DOC-004`, `DOC-005`).
  3. **Ký số xác thực (`CSKH/Khách hàng`):** Ký số trực tiếp qua USB Token hoặc sinh liên kết ký từ xa có TTL gửi khách hàng (`SIGN-001`, `SIGN-002`).
  4. **Cấp & Kích hoạt dịch vụ (`Kế toán/CSKH`):** Ghi nhận dịch vụ mới (Serial, gói cước, số lượng HĐĐT, ngày bắt đầu – hết hạn) vào `SVC-001`.
  5. **Ghi nhận công nợ & Xuất MISA (`Kế toán`):** Sinh bút toán Nợ (`AR-001`), thu tiền mặt/chuyển khoản (`AR-002`), đối chiếu tuổi nợ và xuất 3 tệp Import sang MISA (`AR-006`).

```mermaid
flowchart LR
    O1["1. Tiếp nhận KH<br/>Tra MST / AI OCR"] --> O2["2. Tạo Hồ sơ 360°<br/>& Phiếu YC / Hợp đồng"]
    O2 --> O3["3. Ký số PDF<br/>Token / Link TTL"]
    O3 --> O4["4. Cấp dịch vụ CKS/HĐĐT<br/>Lưu Serial & Thời hạn"]
    O4 --> O5["5. Ghi Nợ (AR) & Thu tiền<br/>Xuất 3 file MISA"]
```

### 4.14. Quy trình Cấp mới / Cấp lại / Thay đổi thông tin / Thu hồi Dịch vụ `[BA-PROPOSED]`
- **Phân biệt 4 nghiệp vụ ngoài Gia hạn trên cùng thực thể `customer_services`:**
  1. **Cấp mới:** Tạo mới bản ghi `customer_services` (`status = active`), gắn `generated_doc_id` của phiếu cấp mới và sinh bút toán Nợ tương ứng.
  2. **Cấp lại (Mất/Hỏng USB Token):** Giữ nguyên hạn sử dụng còn lại, **cập nhật `serial` mới** đồng thời lưu `old_serial` vào bảng lịch sử thay đổi dịch vụ (`service_renewals` / Audit Log) để không mất dấu vết thiết bị cũ.
  3. **Thay đổi thông tin (Đổi tên công ty/Địa chỉ):** Cập nhật hồ sơ `customers`, sinh phiếu điều chỉnh thông tin (`DOC-004`) mà không làm thay đổi thời hạn hay công nợ dịch vụ.
  4. **Thu hồi / Tạm dừng:** Chuyển `status = stopped`, ghi nhận lý do và ngày dừng; nếu có hoàn phí phải chuyển sang Quy trình 4.16.

### 4.15. Quy trình Khóa sổ Kỳ kế toán & Xử lý Sai sót sau Khóa sổ / Xuất MISA `[BA-PROPOSED]`
- **Business Objective:** Đảm bảo tính bất biến của số liệu kế toán đã đối soát với MISA và ngăn chặn việc sửa/xóa âm thầm làm lệch sổ cái.
- **Main Flow:**
  1. Cuối tháng/quý, **Kế toán trưởng** thực hiện khóa sổ kỳ kế toán (`is_locked = 1` cho các bút toán `entry_date <= lock_date`).
  2. Nếu phát hiện sai sót **trước** khóa sổ và **chưa** xuất MISA (`exported_at IS NULL`): Nhân viên gửi yêu cầu Sửa/Xóa lên KTT (`ADM-002`).
  3. Nếu đã **khóa sổ** hoặc **đã xuất MISA**: Hệ thống **chặn tuyệt đối thao tác Xóa/Sửa trực tiếp**. Kế toán phải lập **Bút toán Đảo (Reversal)** tham chiếu `parent_entry_id` để triệt tiêu số sai + lập **Bút toán Bổ sung** đúng, trình KTT duyệt (`ADM-002`) và xuất bù sang MISA ở kỳ hiện tại.

```mermaid
flowchart LR
    C1["Chốt kỳ kế toán<br/>(KTT bấm Khóa sổ)"] --> C2{"Phát hiện sai sót<br/>sau khóa sổ / xuất MISA?"}
    C2 -- Chưa khóa & chưa xuất --> C3["Gửi duyệt Sửa/Xóa<br/>(ADM-002)"]
    C2 -- Đã khóa hoặc đã xuất --> C4["Bắt buộc lập Bút toán Đảo<br/>+ Bút toán Bổ sung"]
    C4 --> C5["KTT Phê duyệt<br/>Ghi Audit Log Diff"]
    C5 --> C6["Xuất bù sang MISA<br/>ở kỳ hiện tại"]
```

### 4.16. Quy trình Hoàn tiền, Hủy dịch vụ & Cấn trừ Khách trả trước `[BA-PROPOSED]`
- **Trường hợp 1 – Khách trả trước (Dư nợ âm):** Khoản thu (`credit`) lớn hơn tổng nợ hiện tại được lưu ở trạng thái dư Có (tô màu xanh lá trên báo cáo `AR-003`). Khi phát sinh dịch vụ/hóa đơn mới, kế toán thực hiện **đối trừ từ khoản trả trước** thông qua `ledger_allocations` (`AR-002`).
- **Trường hợp 2 – Hủy dịch vụ & Hoàn tiền (Refund):**
  1. CSKH tạo yêu cầu hủy dịch vụ (`SVC-001`) kèm biên bản/phiếu hủy.
  2. Kế toán trưởng duyệt giá trị hoàn trả (sau khi trừ phí khởi tạo/thời gian đã sử dụng nếu có).
  3. Kế toán lập bút toán giảm trừ công nợ (hoặc chi hoàn tiền cho phần khách đã đóng), cập nhật `status = stopped` và ghi Audit Log.

### 4.17. Quy trình Phê duyệt Đa cấp, Ủy quyền & SLA (`ADM-002`) `[BA-PROPOSED]`
- **Các thao tác bắt buộc qua cổng phê duyệt:** Xóa khách hàng (`CRM-004`), Sửa/Xóa/Đảo bút toán công nợ (`AR-005`), Duyệt xuất dữ liệu MISA hàng loạt (`AR-006`), Duyệt hoàn tiền (`4.16`).
- **Cơ chế SLA & Ủy quyền:**
  - Yêu cầu ở trạng thái `Pending` được gửi thông báo ngay tới **Kế toán trưởng** (hoặc **Người được ủy quyền** khi KTT thiết lập trạng thái vắng mặt / quá thời hạn SLA 24 giờ làm việc).
  - Nếu **Từ chối (`Rejected`):** Bắt buộc nhập lý do; dữ liệu gốc giữ nguyên.
  - Nếu **Chấp thuận (`Approved`):** Hệ thống tự động thực thi thao tác trong 1 transaction và ghi đầy đủ `old_value` / `new_value` vào Audit Log (`ADM-003`).

```mermaid
flowchart LR
    W1["Nhân viên gửi Yêu cầu<br/>(Xóa KH / Sửa AR / Xuất MISA)"] --> W2["Trạng thái: Pending<br/>Thông báo KTT"]
    W2 --> W3{"KTT xử lý trong SLA?<br/>(Hoặc Người ủy quyền)"}
    W3 -- Từ chối --> W4["Rejected + Bắt buộc Lý do<br/>Giữ nguyên dữ liệu gốc"]
    W3 -- Chấp thuận --> W5["Approved -> Tự động thực thi<br/>+ Ghi Audit Log Diff"]
```

### 4.18. Quy trình Chuyển đổi Dữ liệu Đầu kỳ & Ma trận Trách nhiệm (RACI) `[BA-PROPOSED]`
- **Quy trình Chuyển đổi Dữ liệu Đầu kỳ (Data Migration & Go-Live Reconciliation):**
  1. **Chuẩn hóa danh mục:** Làm sạch MST (10 / `10-3` / 12 số) và Mã MISA trên file Excel danh sách khách hàng cũ, nạp qua `CRM-005`.
  2. **Nạp dịch vụ đang hoạt động:** Nhập danh sách CKS/HĐĐT/BHXH còn hạn kèm ngày bắt đầu – hết hạn để kích hoạt bộ đếm nhắc việc (`SVC-003`).
  3. **Nạp số dư công nợ đầu kỳ (Opening Balance):** Tạo 1 bút toán đầu kỳ (`entry_date = ngày chốt số dư`, `doc_no = OPB-...`) cho từng khách hàng còn dư nợ hoặc trả trước tại ngày Go-Live.
  4. **Đối chiếu khớp sổ (100% Reconciliation):** Tổng dư nợ TK 131 trên báo cáo `AR-003` tại ngày Go-Live **bắt buộc khớp tuyệt đối** với sổ chi tiết 131 trên MISA trước khi mở cho nhân viên tác nghiệp chính thức.
- **Ma trận trách nhiệm RACI giữa 4 vai trò:**

| Quy trình / Hoạt động chính | System Admin | Kế toán trưởng | Nhân viên Kế toán | Kinh doanh / CSKH |
|---|---|---|---|---|
| Tiếp nhận KH, Tra MST/OCR & Hồ sơ 360° | I | I | C / R | R |
| Lập Phiếu YC, Hợp đồng & Gửi ký số | I | A | R | R |
| Đăng ký, Cấp lại Serial & Gia hạn Dịch vụ | I | A | C | R |
| Ghi nhận Nợ/Thu tiền & Đối trừ hóa đơn | I | A | R | I |
| Khóa sổ kỳ & Duyệt điều chỉnh/xóa/MISA | C | A / R | I | I |
| Xuất 3 tệp Import MISA | I | A | R | I |
| Quản lý User, 2FA, Kho file & Cấu hình động | R / A | C | I | I |

---

## PHẦN 5 – ĐẶC TẢ CHỨC NĂNG CHI TIẾT (FUNCTIONAL SPECIFICATION)

*Mọi mã chức năng (`Feature ID`) dưới đây đồng bộ 1-1 với tài liệu Google Sheets `Feature Catalog`.*

### 5.1. Module `AUTH` – Xác thực, Phân quyền & Bảo mật

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết (Actor, Trigger, Flow, Input/Output, Rules, Validation, Acceptance Criteria, Liên quan) |
|---|---|---|---|
| **AUTH-001** | Đăng nhập tài khoản & mật khẩu | `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]` · *Proposed* | **Actor:** Tất cả người dùng. **Preconditions:** Tài khoản `active = 1`. **Trigger:** Submit form đăng nhập. **Main Flow:** Nhập username/email + password → Validate không rỗng, password >= 8 ký tự → Kiểm tra mật khẩu băm (Argon2id/bcrypt) → Chuyển bước nhập 2FA. **Exception:** Sai thông tin → HTTP 401; Tài khoản bị khóa → HTTP 403. **AC:** Không lưu password plain-text; trả lỗi chung chung tránh dò username. **Related:** `AUTH-002`, `AUTH-003`. |
| **AUTH-002** | Xác thực TOTP 2FA khi đăng nhập | `[SRC-B]` `[BA-PROPOSED]` · *Verified (TOTP)* / *Proposed (2FA)* | **Actor:** Tất cả người dùng. **Preconditions:** Đã qua bước `AUTH-001`. **Trigger:** Nhập mã 6 số từ app Authenticator. **Main Flow:** Giải mã `totp_secret` của đúng user → Kiểm tra RFC 6238 (±1 bước 30s, `timingSafeEqual`) → Atomic update `last_totp_step` → Cấp cookie `sid` (`HttpOnly`, `SameSite=Lax`, `Secure`). **Exception:** Trùng bước cũ (replay) hoặc sai mã → HTTP 401. **AC:** Không quét toàn bảng `users`; mã OTP chỉ dùng 1 lần. **Related:** `AUTH-001`, `ADM-001`. |
| **AUTH-003** | Khóa tạm thời theo IP và tài khoản | `[SRC-B]` `[BA-PROPOSED]` · *Verified (IP)* / *Proposed (Per-account)* | **Actor:** Hệ thống. **Trigger:** Đăng nhập thất bại. **Main Flow:** Ghi bảng `login_attempts` (IP, username, `ok=0`, `ts`). Nếu IP sai >= 8 lần hoặc tài khoản sai >= 5 lần trong 15 phút → Trả `HTTP 429` kèm thời gian chờ. **Rules:** Dọn log > 24h; **tuyệt đối không** khóa toàn cục mọi user như `MAX_FAIL_GLOBAL` cũ. **AC:** 1 IP tấn công không ảnh hưởng user khác ở IP khác. **Related:** `AUTH-001`, `AUTH-002`. |
| **AUTH-004** | Đăng xuất & Đăng xuất mọi thiết bị | `[SRC-B]` · *Verified* | **Actor:** Tất cả người dùng. **Trigger:** Bấm "Đăng xuất" hoặc "Đăng xuất mọi thiết bị". **Main Flow:** Xóa cookie `sid`; nếu chọn mọi thiết bị thì `session_version = session_version + 1` trong DB và ghi Audit Log. **AC:** Mọi cookie cũ bị từ chối ở API kế tiếp. **Related:** `AUTH-001`, `ADM-003`. |
| **AUTH-005** | Đổi mật khẩu cá nhân | `[SRC-A]` `[BA-PROPOSED]` · *Verified (UI)* / *Proposed* | **Actor:** Tất cả người dùng. **Trigger:** Submit modal Đổi mật khẩu. **Input:** `old_password`, `new_password` (>= 8 ký tự, chữ hoa/thường/số), `confirm_password`. **Main Flow:** Xác thực mật khẩu cũ → Validate mật khẩu mới khác cũ và khớp xác nhận → Cập nhật hash + tăng `session_version`. **Exception:** Sai mật khẩu cũ → 400. **AC:** Có bảo vệ CSRF; các phiên khác bị đăng xuất. **Related:** `AUTH-001`, `AUTH-007`. |
| **AUTH-006** | Phân quyền chi tiết RBAC (4 vai trò) | `[BA-PROPOSED]` · *Proposed* | **Actor:** System Admin, Hệ thống. **Main Flow:** Middleware kiểm tra `user.role` đối chiếu ma trận quyền (`System Admin`, `Kế toán trưởng`, `Nhân viên kế toán`, `Kinh doanh/CSKH`) trước khi thực thi controller. **Exception:** Không đủ quyền → HTTP 403. **AC:** 100% API kiểm tra quyền ở server-side; UI ẩn nút không có quyền. **Related:** `ADM-001`, `ADM-002`. |
| **AUTH-007** | Bảo vệ CSRF, CSP và tải tệp an toàn | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Hệ thống. **Main Flow:** Mọi request khác `GET`/`HEAD` phải có `Origin === url.origin` (sai → 403). HTML gắn CSP nghiêm ngặt, `X-Frame-Options: DENY`. File download chỉ cho `inline` với PDF/ảnh an toàn; file khác ép `attachment` + sandbox CSP; chặn truy cập file ẩn/`*.map`. **AC:** Đạt kiểm tra header bảo mật trên mọi endpoint. **Related:** `LIB-001`, `LIB-004`. |

### 5.2. Module `DASH` – Bảng điều khiển & Không gian làm việc

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **DASH-001** | Bảng điều khiển tổng quan theo vai trò | `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]` · *Verified (Cơ bản)* / *Proposed* | **Actor:** Tất cả người dùng. **Main Flow:** Tải KPI theo UTC+7: Tổng KH, Tổng phải thu (ẩn với vai trò không có quyền), Dịch vụ quá hạn / ≤7d / ≤30d / ≤60d, Yêu cầu chờ duyệt (nếu là Kế toán trưởng/Admin), Top dịch vụ sắp hết hạn kèm nút `tel:`. **AC:** Số liệu khớp trực tiếp với `SVC-003` và `AR-003`. **Related:** `SVC-003`, `AR-003`, `ADM-002`. |
| **DASH-002** | Thanh điều hướng SPA & Command Palette (`Ctrl+K`) | `[BA-PROPOSED]` · *Proposed* | **Actor:** Tất cả người dùng. **Main Flow:** Sidebar trái phân nhóm nghiệp vụ + thanh tìm kiếm toàn cục `Ctrl+K` truy vấn nhanh Chức năng, Khách hàng (MST/Tên), Bài viết. **Rules:** Mỗi màn hình có URL riêng hỗ trợ Back/Forward/Bookmark; loại bỏ hoàn toàn `<iframe>`. **AC:** Nhấn `Ctrl+K` tìm MST nhảy thẳng tới Hồ sơ 360° trong < 300ms. **Related:** `CRM-001`, `LIB-005`. |
| **DASH-003** | Ghim công cụ hay dùng & Lịch sử truy cập | `[SRC-A]` `[BA-PROPOSED]` · *Verified (`/sync.php`)* / *Proposed* | **Actor:** Tất cả người dùng. **Main Flow:** Lưu lịch sử mở module theo user và cho phép ghim/bỏ ghim các công cụ thường dùng lên đầu Dashboard. **AC:** Chỉ hiển thị công cụ thuộc quyền của user. **Related:** `DASH-001`. |

### 5.3. Module `CRM` – Quản lý Khách hàng

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **CRM-001** | Danh sách khách hàng & Tìm kiếm không dấu phân trang | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Search)* / *Proposed (Pagination)* | **Actor:** Kế toán, CSKH, Kế toán trưởng. **Input:** `q`, `page`, `limit`, bộ lọc trạng thái. **Main Flow:** Chuẩn hóa cột `search_text` không dấu ở DB → Truy vấn có phân trang kèm số dịch vụ active, ngày hết hạn gần nhất, dư nợ hiện tại. **AC:** Tìm `"cong ty"` khớp `"Công ty TNHH ABC"`; không tải toàn bộ 5.000 dòng vào RAM server. **Related:** `CRM-003`. |
| **CRM-002** | Tạo/Sửa hồ sơ khách hàng kèm Tra cứu MST | `[SRC-B]` · *Verified* | **Actor:** Kế toán, CSKH. **Input:** `mst`, `name` (bắt buộc), `address`, `contact_name`, `phone`, `email`, `ma_misa`, `note`. **Main Flow:** Bấm "Tra MST" → gọi `TAX-004` điền Tên & Địa chỉ. Khi lưu: chuẩn hóa 13 số → `10-3`, validate 10/`10-3`/12 số và email, kiểm tra unique MST (trùng → HTTP 409). **AC:** Tạo xong chuyển được ngay sang Hồ sơ 360°. **Related:** `TAX-004`, `CRM-003`. |
| **CRM-003** | Hồ sơ chi tiết khách hàng 360° | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Cơ bản)* / *Proposed (Tab Phiếu)* | **Actor:** Kế toán, CSKH, Kế toán trưởng. **Main Flow:** Hiển thị KPI (Dư nợ hiện tại, Số dịch vụ active, Liên hệ) + 3 tab: (1) Dịch vụ & Gia hạn, (2) Sổ chi tiết công nợ lũy kế, (3) Lịch sử Phiếu/Hợp đồng đã tạo. Cho phép bấm tạo nhanh Dịch vụ/Bút toán/Phiếu ngay tại màn hình. **AC:** Dư nợ chỉ tính bút toán `entry_date <= todayVN()`. **Related:** `SVC-001`, `AR-001`, `DOC-007`. |
| **CRM-004** | Xóa mềm / Ngừng theo dõi khách hàng | `[SRC-B]` `[BA-PROPOSED]` · *Proposed* | **Actor:** System Admin, Kế toán trưởng. **Main Flow:** Kiểm tra khách hàng có dư nợ khác 0 hoặc dịch vụ active → Nếu có, chặn xóa cứng và gợi ý ngừng theo dõi (`is_active = 0`). Nếu cần xóa hoàn toàn phải qua phê duyệt (`ADM-002`) và chỉ cho phép khi chưa có bút toán khóa sổ. **AC:** Lưu vết trước/sau vào Audit Log. **Related:** `ADM-002`, `ADM-003`. |
| **CRM-005** | Import khách hàng hàng loạt CSV/Excel | `[SRC-B]` · *Verified* | **Actor:** Kế toán, Admin. **Input:** File CSV/TSV (≤ 5.000 dòng). **Main Flow:** Tự nhận diện delimiter (`,`, `;`, `\t`), ánh xạ cột tiếng Việt & tiếng Anh (`CSV_ALIASES`) → Validate toàn bộ dòng (báo tối đa 10 dòng lỗi kèm số dòng `__line`, chặn trùng MST nội bộ file) → Upsert theo MST (`COALESCE(NULLIF(?, ''), col)`). **AC:** Ô trống trong file không xóa mất dữ liệu cũ trong DB. **Related:** `CRM-006`. |
| **CRM-006** | Xuất danh sách khách hàng CSV / XLSX | `[SRC-B]` · *Verified* | **Actor:** Kế toán, CSKH, Kế toán trưởng. **Main Flow:** Xuất CSV (UTF-8 BOM `\uFEFF` + CRLF) hoặc XLSX có đóng băng tiêu đề, định dạng số `#,##0` cho cột dư nợ. **AC:** File CSV xuất ra có thể import lại bằng `CRM-005` không lỗi cột. **Related:** `CRM-005`. |

### 5.4. Module `SVC` – Quản lý Dịch vụ & Gia hạn

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **SVC-001** | Đăng ký & Cập nhật dịch vụ (`cks`, `hddt`, `bhxh`, `khac`) | `[SRC-B]` · *Verified* | **Actor:** Kế toán, CSKH. **Input:** `customer_id`, `kind`, `provider`, `serial`, `package`, `quantity`, `start_date`, `expiry_date`, `status`. **Validation:** `expiry_date >= start_date`, ngày hợp lệ theo lịch (`dd/mm/yyyy` hoặc `YYYY-MM-DD`), `quantity >= 0`. **AC:** Trường `quantity` (số lượng hóa đơn) chỉ nổi bật/bắt buộc khi `kind = hddt`. **Related:** `CRM-003`, `SVC-002`. |
| **SVC-002** | Gia hạn nhanh (+30d, +1/2/3 năm) kèm Lưu lịch sử | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Nút gia hạn)* / *Proposed (Lịch sử)* | **Actor:** Kế toán, CSKH. **Main Flow:** Chọn gói gia hạn → `start_date` mới = `expiry_date` cũ, `expiry_date` mới = cộng thêm kỳ hạn → Lưu bản ghi vào `service_renewals` (giữ nguyên hạn cũ, hạn mới, người thực hiện, giá trị) → Tùy chọn mở nhanh tạo bút toán Nợ (`AR-001`). **AC:** Xem lại được toàn bộ lịch sử các lần gia hạn trước của dịch vụ. **Related:** `SVC-001`, `AR-001`. |
| **SVC-003** | Màn hình theo dõi dịch vụ sắp hết hạn & quá hạn | `[SRC-B]` · *Verified* | **Actor:** CSKH, Kế toán. **Input:** Số ngày (`7/30/60/90`), loại dịch vụ. **Main Flow:** Lọc dịch vụ `active` có `expiry_date` trong `[today - 365d, today + N]` theo UTC+7 → Hiển thị nhãn Đỏ (quá hạn / ≤7d), Vàng (≤30d), Xanh (>30d) kèm SĐT/Email khách và nút xuất `.xlsx`. **AC:** Sắp xếp theo hạn gần nhất lên đầu. **Related:** `DASH-001`, `SVC-004`. |
| **SVC-004** | Nhắc việc gia hạn tự động & Trạng thái chăm sóc | `[BA-PROPOSED]` · *Proposed* | **Actor:** CSKH, Kế toán trưởng. **Main Flow:** Hệ thống tự quét định kỳ, tạo thông báo khi dịch vụ chạm mốc 30/15/7 ngày (không gửi trùng cùng mốc) → CSKH cập nhật trạng thái (`Chưa liên hệ` / `Đã báo giá` / `Đã chốt` / `Từ chối`) và ghi chú. **AC:** Giảm tỷ lệ quên gia hạn khách hàng. **Related:** `SVC-003`. |

### 5.5. Module `AR` – Công nợ Phải thu, Sổ chi tiết & Tích hợp MISA

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **AR-001** | Ghi nhận bút toán Phát sinh Nợ & Thu tiền | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Cơ bản)* / *Proposed (PT thanh toán, hạn)* | **Actor:** Kế toán, Kế toán trưởng. **Input:** `customer_id`, `kind` (`debit`/`credit`), `entry_date`, `due_date`, `payment_method` (`cash`/`bank`), `amount` (nguyên dương ≤ 10 tỷ VND), `doc_no`, `service_id`, `description`. **Main Flow:** Hỗ trợ nút "Thu hết" / "Thu 50%" theo dư nợ hiện tại; xác thực `service_id` thuộc đúng `customer_id`. **AC:** Cập nhật dư nợ khách hàng tức thời; nhân viên không thể tự sửa/xóa sau khi ghi. **Related:** `AR-002`, `AR-005`. |
| **AR-002** | Quản lý hạn thanh toán & Đối trừ hóa đơn | `[BA-PROPOSED]` · *Proposed* | **Actor:** Kế toán, Kế toán trưởng. **Main Flow:** Cho phép gắn khoản thu (`credit`) trực tiếp vào 1 hoặc nhiều khoản nợ (`debit`) đích qua bảng phân bổ, hoặc tự động phân bổ theo FIFO nếu không chỉ định. **AC:** Hiển thị rõ trạng thái từng khoản nợ (`Chưa thu`, `Thu một phần`, `Đã thu đủ`) và số ngày quá hạn theo `due_date`. **Related:** `AR-001`, `AR-003`. |
| **AR-003** | Tổng hợp công nợ theo kỳ & Phân tích tuổi nợ FIFO | `[SRC-B]` · *Verified* | **Actor:** Kế toán, Kế toán trưởng. **Input:** `from`, `to` (mặc định đầu tháng → hôm nay), `open` (chỉ hiện khách còn nợ). **Main Flow:** Tính Đầu kỳ, Phát sinh Nợ, Phát sinh Có, Cuối kỳ; phân bổ tổng thu vào các khoản Nợ cũ nhất trước (FIFO) để chia 4 nhóm tuổi nợ (`0-30`, `31-60`, `61-90`, `>90` ngày). **AC:** Dư nợ âm (khách trả trước) hiển thị màu xanh lá riêng biệt. **Related:** `AR-004`. |
| **AR-004** | Xuất báo cáo công nợ 2 sheet (.xlsx / .csv) | `[SRC-B]` · *Verified* | **Actor:** Kế toán, Kế toán trưởng. **Main Flow:** Sinh file `.xlsx` gồm Sheet 1 `"Tổng hợp"` và Sheet 2 `"Chi tiết phát sinh"` với định dạng số `#,##0`, đóng băng tiêu đề, độ rộng cột tối ưu. **AC:** Tổng phát sinh Nợ/Có ở 2 sheet khớp nhau 100%. **Related:** `AR-003`. |
| **AR-005** | Xóa / Lập bút toán điều chỉnh công nợ có kiểm toán | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Xóa Admin)* / *Proposed (Điều chỉnh & Duyệt)* | **Actor:** Kế toán trưởng, Admin. **Main Flow:** Nếu bút toán chưa khóa sổ và chưa xuất MISA, Admin/KTT có thể duyệt xóa qua `ADM-002`. Nếu đã khóa sổ hoặc đã xuất MISA, hệ thống **bắt buộc** lập bút toán đảo/điều chỉnh tham chiếu `parent_entry_id` và ghi Audit Log. **AC:** Không làm đứt gãy lịch sử đối chiếu MISA. **Related:** `ADM-002`, `ADM-003`. |
| **AR-006** | Xuất 3 tệp Excel Import MISA (KH, Bán hàng, Thu tiền) | `[SRC-B (Đề xuất)]` `[BA-PROPOSED]` · *Proposed* | **Actor:** Kế toán, Kế toán trưởng. **Main Flow:** Lọc khách hàng và bút toán `exported_at IS NULL` → Ánh xạ `ma_misa` (mặc định MST) và cấu hình tài khoản (`5113`, `131`, VAT, `111`/`112`) → Sinh 3 tệp `.xlsx` riêng biệt theo chuẩn MISA SME.NET/AMIS → Đánh dấu `exported_at`. **Exception:** Thiếu mã MISA hoặc phương thức thanh toán → cảnh báo bổ sung trước khi xuất. **AC:** Không xuất trùng các chứng từ đã đánh dấu `exported_at`. **Related:** `AR-001`, `ADM-005`. |
| **AR-007** | Tạo biên bản đối chiếu & Nhắc nợ khách hàng | `[BA-PROPOSED]` · *Proposed* | **Actor:** Kế toán, CSKH. **Main Flow:** Chọn khách hàng & kỳ đối chiếu → Kết xuất biên bản đối chiếu công nợ PDF/DOCX liệt kê các hóa đơn/dịch vụ còn nợ hoặc nội dung email mẫu. **AC:** Số dư trên biên bản khớp 100% với sổ cái tại ngày xuất. **Related:** `AR-003`, `CRM-003`. |

### 5.6. Module `DOC` – Tạo Phiếu Yêu cầu, Hợp đồng & Quản trị Mẫu DOCX

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **DOC-001** | Thư viện mẫu phiếu & hợp đồng có phân loại & tìm kiếm | `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]` · *Verified (Cơ bản)* / *Proposed (Phân loại)* | **Actor:** Kế toán, CSKH. **Main Flow:** Hiển thị danh sách mẫu phân nhóm theo Loại (`Phiếu yêu cầu CKS`, `Xác nhận thông tin`, `Hợp đồng dịch vụ`) và Nhà cung cấp (`Newtel-CA`, `FastCA`, `I-CA`, `MS-Invoice`...), ô tìm kiếm nhanh và bộ đếm lượt dùng. **AC:** Không trộn lẫn các mẫu cùng tên của các công ty khác nhau. **Related:** `DOC-004`. |
| **DOC-002** | Tải lên `.docx` gốc & Tự động nhận diện 4 loại vị trí điền | `[SRC-B]` · *Verified* | **Actor:** Admin, Kế toán trưởng. **Input:** File `.docx` (≤ 20MB). **Main Flow:** Kiểm tra magic bytes ZIP `PK\x03\x04` → Phân tích `word/document.xml` nhận diện 4 loại slot (`colon`, `dots`, `checkbox`, `cell`), gợi ý tên biến chuẩn hóa theo 18 quy tắc `KEY_RULES` và khử trùng lặp (`_2`, `_3`). **AC:** Giữ nguyên file gốc (`orig_r2_key`) để tái cấu hình khi cần. **Related:** `DOC-003`. |
| **DOC-003** | Gắn thẻ biến động `{key}` & Dry-run kiểm thử mẫu | `[SRC-B]` · *Verified* | **Actor:** Admin, Kế toán trưởng. **Main Flow:** Admin bật/tắt slot, sửa nhãn, chọn kiểu checkbox (radio hay multi-select) → Hệ thống thay dots/ô trống bằng `{key}`, gắn `<w:tag w:val="key"/>` cho checkbox → Chạy dry-run `Docxtemplater.render({})` kiểm tra lỗi trước khi lưu. **AC:** Chặn lưu nếu dry-run báo lỗi XML/tag. **Related:** `DOC-002`, `DOC-004`. |
| **DOC-004** | Điền biểu mẫu động kèm tự điền từ CRM, MST & AI OCR | `[SRC-A]` `[SRC-B]` `[BA-PROPOSED]` · *Verified (MST/OCR)* / *Proposed (CRM link)* | **Actor:** Kế toán, CSKH. **Main Flow:** Tự điền ngày ký hôm nay & nhớ địa điểm ký; cho phép chọn Khách hàng từ CRM (nạp Tên, MST, Địa chỉ, Serial, Gói) hoặc Tra MST hoặc Quét OCR ĐKKD/CCCD (`AI-001`) để điền tự động; hỗ trợ nút "Chép sang mục tương ứng". **AC:** Cảnh báo khi thoát trang nếu form đã sửa chưa xuất/lưu. **Related:** `CRM-003`, `TAX-004`, `AI-001`. |
| **DOC-005** | Tạo hợp đồng dịch vụ có bảng giá & đọc tiền bằng chữ | `[SRC-A]` `[BA-PROPOSED]` · *Verified (`form=14`)* / *Proposed (Động)* | **Actor:** Kế toán, CSKH. **Main Flow:** Với mẫu loại Hợp đồng, hiển thị bảng dòng gói cước động (chọn từ cấu hình `ADM-005`), tự tính `Thành tiền = Đơn giá × Số lượng`, cộng `Phí khởi tạo`, chuyển tổng tiền thành chữ tiếng Việt chuẩn và đổ vào bảng Word. **AC:** Không hardcode pháp nhân Bên A hay bảng giá trong code. **Related:** `DOC-006`, `ADM-005`. |
| **DOC-006** | Xem trước, Xuất DOCX & In/Lưu PDF chuẩn A4 | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Kế toán, CSKH. **Main Flow:** Áp dụng `matchFonts` (đồng bộ EastAsia), `hideImplicitTableBorders`, `setCheckboxes` (`☒`/`☐`), `wordLeaders` (cho tải `.docx`) hoặc `dotLeaders` + `fitPages` (co giãn vừa trang A4 khi in/lưu PDF). **AC:** Bản in A4 không bị nhảy dòng lệch bảng hay lỗi font tiếng Việt. **Related:** `DOC-004`, `SIGN-002`. |
| **DOC-007** | Lưu trữ lịch sử phiếu/hợp đồng đã tạo theo khách hàng | `[BA-PROPOSED]` · *Proposed* | **Actor:** Kế toán, CSKH. **Main Flow:** Mỗi lần xuất phiếu/hợp đồng gắn `customer_id`, lưu snapshot JSON dữ liệu đã điền vào bảng `generated_documents` → Cho phép mở xem lại hoặc bấm "Nhân bản sang mẫu khác". **AC:** Nhân viên tạo 2–3 loại phiếu liên tiếp cho 1 khách không phải nhập lại thông tin. **Related:** `CRM-003`, `DOC-004`. |

### 5.7. Module `INV` – Tiện ích & Tự động hóa Hóa đơn điện tử

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **INV-001** | Tra cứu trạng thái cập nhật TK01-MS | `[SRC-A]` · *Verified (UI/Validation)* | **Actor:** Kế toán, CSKH. **Input:** Mã thông điệp (bắt buộc bắt đầu bằng `V`, vd `V00000123456`). **Main Flow:** Validate tiền tố `V` → Gọi API tra cứu trạng thái tờ khai mẫu 01 trên MS-Invoice → Hiển thị trạng thái xử lý và lưu lịch sử tra cứu cá nhân. **Exception:** Sai định dạng → báo lỗi inline. **Related:** `INV-002`. |
| **INV-002** | Khởi tạo mẫu hóa đơn điện tử MS-Invoice tự động | `[SRC-A]` `[BA-PROPOSED]` · *Verified (UI)* / *Proposed (Token auth)* | **Actor:** Kế toán, CSKH. **Input:** Phiên/ủy quyền tài khoản MS-Invoice, Loại HĐ (GTGT / Bán hàng / MTT), 2 ký tự cuối ký hiệu (`1C26T__`), Màu viền, Cờ QR, Các trường tùy chọn Người mua/Người bán (có nút Tất cả/Bỏ). **Main Flow:** Gửi cấu hình khởi tạo mẫu qua kết nối bảo mật (không lưu password thô). **AC:** Giảm thao tác cấu hình thủ công trên cổng NCC. **Related:** `INV-001`, `INV-003`. |
| **INV-003** | Lọc & Tải hóa đơn điện tử hàng loạt (PDF/XML) | `[SRC-A]` `[BA-PROPOSED]` · *Verified (UI)* / *Proposed (Bảo mật)* | **Actor:** Kế toán, Kế toán trưởng. **Input:** Loại HĐ (Đầu ra / MTT), Từ ngày – Đến ngày (mặc định 30 ngày), Tùy chọn PDF / XML / Gộp 1 PDF, Bộ lọc (MST, Tên ĐV, Người mua, Ghi chú). **Main Flow:** Chỉ lấy hóa đơn đã có mã CQT (gồm cả "Dữ liệu không hợp lệ") → Tải tệp và đóng gói ZIP hoặc gộp 1 file PDF. **AC:** Cảnh báo nếu khoảng ngày quá lớn. **Related:** `SIGN-003`. |
| **INV-004** | Thư viện album mẫu hóa đơn & Báo giá NCC | `[SRC-A]` `[SRC-B]` · *Verified* | **Actor:** Kế toán, CSKH. **Main Flow:** Hiển thị tab Báo giá PDF theo 5 NCC (`MS-Invoice`, `EASY-Invoice`, `VIN-Invoice`, `xCyber Bill`, `GO-Invoice`) và thư viện 7 album ảnh mẫu hóa đơn có tìm kiếm & xem phóng to. **AC:** Admin cập nhật được ảnh/PDF trực tiếp trên hệ thống. **Related:** `LIB-001`. |

### 5.8. Module `TAX` – Tính toán Thuế, Tra cứu MST & Cơ quan BHXH

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **TAX-001** | Tính VAT xuôi/ngược chuẩn làm tròn hóa đơn điện tử | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Kế toán, CSKH. **Input:** Số tiền, Thuế suất (mặc định 8% đến hết 31/12/2026, sau đó 10%). **Main Flow:** Xuôi: `vat = round(truoc * r)`; Ngược: tìm `t` trong `[est-2..est+2]` thỏa `t + round(t*r) === tổng`. **Exception:** Không có nghiệm nguyên → hiển thị cảnh báo lệch 1 đồng rõ ràng. **AC:** Khớp 100% logic làm tròn của cổng HĐĐT. **Related:** `TAX-002`. |
| **TAX-002** | Tính ngược đơn giá trước thuế & sau thuế từ tổng tiền | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Kế toán, CSKH. **Input:** Tổng tiền đã VAT, Số lượng (hỗ trợ thập phân), Thuế suất %. **Output:** Tiền chưa thuế, VAT (`tổng - chưa thuế`), Đơn giá chưa thuế & Đơn giá đã VAT (làm tròn 4 chữ số thập phân) kèm nút copy từng ô. **Related:** `TAX-001`. |
| **TAX-003** | Tính VAT chênh lệch & Thuế TNDN gói dịch vụ | `[SRC-A]` `[BA-PROPOSED]` · *Verified (UI)* / *Proposed (Cấu hình giá)* | **Actor:** Kế toán, CSKH. **Input:** Giá thu khách (đã VAT), Giá niêm yết (chọn từ cấu hình `ADM-005` hoặc nhập tay), Tiền xuất chênh, VAT % (0/5/8/10%), TNDN % (10/13/18/20%). **Output:** Giá thu chưa VAT, Tổng VAT, Thuế chênh lệch, Tổng thuế, Tổng thu theo thời gian thực. **Related:** `ADM-005`. |
| **TAX-004** | Tra cứu thông tin doanh nghiệp & cá nhân (TNCN) theo MST | `[SRC-B]` `[SRC-A]` `[BA-PROPOSED]` · *Verified* | **Actor:** Kế toán, CSKH. **Input:** MST (10, `10-3`, 12 số) + Tab (Doanh nghiệp / Cá nhân TNCN). **Main Flow:** Cache 1 giờ → Gọi API chính (VietQR) + fallback nguồn dự phòng nếu lỗi/trễ → Đối chiếu thêm với CRM nội bộ → Ghi vào 30 lịch sử tra cứu gần nhất. **AC:** Badge xanh nếu đang hoạt động, đỏ nếu ngừng/đóng MST; có nút "Lưu vào CRM". **Related:** `CRM-002`, `DOC-004`. |
| **TAX-005** | Tra cứu mã cơ quan BHXH theo địa bàn 2 cấp | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Kế toán, CSKH. **Main Flow:** Combobox Tỉnh/TP (tìm kiếm không dấu) → Tải danh sách Xã/Phường thuộc tỉnh → Tìm kiếm real-time theo Tên Xã, Mã Xã hoặc Mã CQ BHXH → Hiển thị kết quả kèm nút copy. **AC:** Phản ánh đúng mô hình hành chính 2 cấp (Tỉnh – Xã). **Related:** `TAX-006`. |
| **TAX-006** | Import & Cập nhật danh mục mã cơ quan BHXH từ CSV | `[SRC-B]` · *Verified* | **Actor:** System Admin. **Input:** File CSV/TSV ≤ 20.000 dòng, chế độ Bổ sung khử trùng hoặc Thay thế toàn bộ. **Main Flow:** Insert lô mới trước (`id > maxBefore`) → Thành công mới xóa cũ/khử trùng; lỗi giữa chừng thì rollback sạch. **AC:** Không bao giờ làm mất danh mục đang chạy nếu file import lỗi. **Related:** `TAX-005`. |

### 5.9. Module `SIGN` – Ký số PDF & Xử lý Tài liệu PDF

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **SIGN-001** | Tạo liên kết ký số PDF từ xa cho khách hàng | `[SRC-A]` `[BA-PROPOSED]` · *Verified (UI)* / *Proposed (TTL/CRM)* | **Actor:** Kế toán, CSKH. **Input:** PDF ≤ 25MB, thời hạn hết hiệu lực (TTL), ID khách hàng (tùy chọn). **Main Flow:** Validate PDF → Lưu object storage bảo mật → Sinh URL ký số duy nhất có mã bảo vệ → Theo dõi trạng thái Chờ ký / Đã ký / Hết hạn. **AC:** Khách ký xong tự động lưu bản đã ký vào Hồ sơ KH. **Related:** `SIGN-002`, `CRM-003`. |
| **SIGN-002** | Ký số trực tiếp trên phiếu/hợp đồng vừa tạo | `[SRC-A]` `[BA-PROPOSED]` · *Verified (`form=1`)* / *Proposed (Thống nhất)* | **Actor:** Kế toán, CSKH. **Main Flow:** Từ màn hình xem trước phiếu/hợp đồng (`DOC-006`), bấm "Ký số" để ký trực tiếp qua USB Token hoặc sinh link ký từ xa (`SIGN-001`) mà không cần tải file xuống rồi tải lên lại. **AC:** Nút Ký số hoạt động đồng nhất trên mọi mẫu phiếu & hợp đồng. **Related:** `DOC-006`, `SIGN-001`. |
| **SIGN-003** | Ghép nhiều tệp PDF (Merge PDF) kéo thả sắp xếp | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả người dùng. **Main Flow:** Chọn nhiều PDF → Kéo thả sắp xếp thứ tự → Dùng `pdf-lib` ghép 100% trên trình duyệt (`ignoreEncryption: true`) → Tải file gộp. **AC:** Không gửi dữ liệu PDF lên server. **Related:** `SIGN-004`..`007`. |
| **SIGN-004** | Chuyển đổi PDF sang ảnh PNG (1.5x / 2x / 3x) | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả người dùng. **Main Flow:** Render từng trang bằng `pdfjs-dist` lên canvas trắng ở độ phân giải chọn → 1 trang xuất `.png`, nhiều trang nén `.zip` qua `JSZip` tại client. **Related:** `SIGN-003`. |
| **SIGN-005** | Chuyển đổi nhiều ảnh thành 1 PDF chuẩn A4 | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả người dùng. **Main Flow:** Chuyển ảnh sang JPEG nền trắng, tự động chọn A4 dọc/ngang theo tỷ lệ ảnh, căn giữa lề 24pt trên trình duyệt. **Related:** `SIGN-003`. |
| **SIGN-006** | Nén giảm dung lượng tệp PDF | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả người dùng. **Main Flow:** Chọn DPI (72/110/150) & chất lượng JPEG (50/65/80%) → Rasterize và tạo lại PDF đúng kích thước gốc, báo % giảm. **Exception:** File nén ra lớn hơn file gốc → cảnh báo giữ file gốc. **Related:** `SIGN-003`. |
| **SIGN-007** | Chuyển đổi Word (`.doc`/`.docx`/`.odt`) sang PDF | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả người dùng. **Main Flow:** Tải file ≤ 50MB → Render giữ nguyên font tiếng Việt & bảng biểu chuẩn A4 để xuất/lưu PDF. **Related:** `DOC-006`. |

### 5.10. Module `LIB` – Thư viện Tài liệu, Biểu mẫu, Phần mềm & Tri thức

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **LIB-001** | Quản lý & Tải xuống kho phần mềm, Token, Driver | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả người dùng. **Main Flow:** Lọc theo thư mục (`BỘ CÀI TOKEN`, `DRIVER CANON`, `JAVA`, `.NET`, `TOOL GEN CKS`, `TOOL KÝ HOÁ ĐƠN`...), tìm kiếm tên tệp, xem thống kê số tệp/dung lượng, xem inline PDF/ảnh hoặc tải về (ghi log). **Related:** `LIB-002`. |
| **LIB-002** | Tải lên tệp dung lượng lớn (>100MB) & Quản lý thư mục đa định dạng | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Upload <95MB)* / *Proposed (MinIO >100MB)* | **Actor:** System Admin. **Main Flow:** Lưu trữ trên **MinIO (S3-compatible)** hỗ trợ cây thư mục (`prefix`), tải lên nhiều tệp hoặc cả thư mục với nhiều định dạng (`.zip`, `.rar`, ảnh, `.pdf`, `.docx`, `.xlsx`, bộ cài `.exe`/`.msi` >100MB qua Multipart/Presigned URL), đổi tên, di chuyển thư mục và xóa. **Rules:** Tính cả dung lượng `templates` vào quota; ghi Audit Log cả thao tác đổi tên/di chuyển thư mục. **Related:** `LIB-001`, `ADM-003`. |
| **LIB-003** | Thư viện biểu mẫu đăng ký nộp thuế điện tử theo ngân hàng | `[SRC-A]` `[BA-PROPOSED]` · *Verified (40 NH)* / *Proposed (Chuẩn hóa)* | **Actor:** Tất cả người dùng. **Main Flow:** Tìm kiếm theo tên hoặc mã ngân hàng (40+ ngân hàng), xem ngày cập nhật và tải gói biểu mẫu. **AC:** Khắc phục triệt để các lỗi gán nhầm tên ngân hàng (như SMBC/MB Bank, NAB, BVB trùng lặp). **Related:** `LIB-001`. |
| **LIB-004** | Phân vùng tài liệu mật nội bộ theo RBAC | `[SRC-A]` `[BA-PROPOSED]` · *Restricted (PIN)* / *Proposed (RBAC)* | **Actor:** Kế toán trưởng, System Admin. **Main Flow:** Thay thế cơ chế nhập mã PIN tĩnh (`/modules/noibo/`) bằng phân vùng tài liệu được bảo vệ bởi RBAC + phiên 2FA sẵn có, bắt buộc ghi Audit Log mọi lượt xem/tải. **Related:** `AUTH-006`, `ADM-003`. |
| **LIB-005** | Quản lý & Đọc bài viết hướng dẫn kỹ thuật (Markdown) | `[SRC-B]` `[SRC-A]` · *Verified* | **Actor:** Tất cả (đọc), Admin (soạn). **Main Flow:** Tìm kiếm tiêu đề/nội dung → Đọc bài viết Markdown render an toàn chống XSS, có nút copy nhanh đoạn lệnh CMD/code. Admin tạo/sửa/xóa bài viết qua modal Markdown. **Related:** `AI-003`. |

### 5.11. Module `AI` – Trợ lý AI & Trích xuất Tài liệu OCR

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **AI-001** | Trích xuất thông tin ĐKKD & CCCD bằng AI (13 trường) | `[SRC-B]` `[SRC-A]` `[BA-PROPOSED]` · *Verified (13 trường)* / *Proposed (Quota)* | **Actor:** Kế toán, CSKH. **Input:** 1–3 tệp ảnh/PDF ≤ 8MB/tệp. **Main Flow:** Kiểm tra hạn mức lượt trích xuất/ngày theo user → Gọi AI Vision model trả JSON 13 trường chuẩn (`mst`, `ten_don_vi`, `dia_chi`, `ho_ten`, `chuc_vu`, `so_cccd`, `ngay_sinh`, `gioi_tinh`, `ngay_cap`, `noi_cap`, `dia_chi_thuong_tru`, `dien_thoai`, `email`) → Không lưu file gốc sau khi xử lý. **AC:** Có nút copy từng trường, copy tất cả, hoặc điền thẳng vào Phiếu/CRM. **Related:** `DOC-004`, `CRM-002`. |
| **AI-002** | Trợ lý AI hỏi đáp nghiệp vụ có tóm tắt & streaming | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Chat)* / *Proposed (Streaming)* | **Actor:** Tất cả người dùng. **Input:** Câu hỏi ≤ 4.000 ký tự. **Main Flow:** Kiểm tra quota ngày (mặc định 80 lượt/ngày theo UTC+7) → Tự động tóm tắt hội thoại khi đạt ≥ 16 tin nhắn (giữ 8 tin gần nhất) → Stream phản hồi SSE về giao diện → Tự dọn hội thoại > 180 ngày. **Related:** `AI-003`. |
| **AI-003** | Trợ lý AI tra cứu tri thức nội bộ & CRM phân quyền (RAG) | `[BA-PROPOSED]` · *Proposed* | **Actor:** Tất cả người dùng. **Main Flow:** Khi user hỏi về lỗi kỹ thuật, mã BHXH hoặc thông tin khách hàng, hệ thống truy xuất ngữ cảnh từ `LIB-005`, `TAX-005`, `CRM-001` (lọc nghiêm ngặt theo RBAC của user) và trích dẫn nguồn trong câu trả lời. **AC:** Không rò rỉ dữ liệu công nợ cho vai trò không được phép. **Related:** `AI-002`, `AUTH-006`. |

### 5.12. Module `ADM` – Quản trị Hệ thống, Phê duyệt, Nhật ký & Báo cáo

| ID | Tên chức năng | Nguồn & Trạng thái | Đặc tả chi tiết |
|---|---|---|---|
| **ADM-001** | Quản lý tài khoản, cấp QR 2FA & Thu hồi phiên | `[SRC-B]` · *Verified* | **Actor:** System Admin. **Main Flow:** Tạo user → sinh QR 2FA hiển thị 1 lần + tải PNG; đổi vai trò, khóa/mở khóa user, reset OTP (tự động tăng `session_version` đá văng mọi phiên cũ). **Validation:** Chặn Admin tự khóa hoặc tự hạ quyền chính mình. **Related:** `AUTH-002`, `AUTH-006`. |
| **ADM-002** | Quy trình phê duyệt thao tác nhạy cảm | `[BA-PROPOSED]` · *Proposed* | **Actor:** Kế toán (gửi), Kế toán trưởng / Admin (duyệt). **Main Flow:** Các thao tác xóa khách hàng (`CRM-004`), sửa/xóa bút toán công nợ (`AR-005`), duyệt xuất MISA hàng loạt (`AR-006`) tạo bản ghi `approval_requests` (`pending`) → KTT xem đối chiếu trước/sau → Chấp thuận (hệ thống tự thực thi) hoặc Từ chối (ghi lý do). **AC:** Mọi quyết định duyệt ghi Audit Log. **Related:** `AR-005`, `CRM-004`, `ADM-003`. |
| **ADM-003** | Nhật ký kiểm toán (Audit Log) phân trang & Diff trước/sau | `[SRC-B]` `[BA-PROPOSED]` · *Verified (Log 300 dòng)* / *Proposed (Phân trang + Diff)* | **Actor:** System Admin, Kế toán trưởng. **Main Flow:** Lưu vết bất biến mọi hành động quan trọng kèm `old_value`/`new_value` JSON, IP, `user_id`, `ts` → Giao diện hỗ trợ lọc theo user, hành động, khoảng ngày và phân trang. **AC:** Không ai có thể sửa/xóa Audit Log từ UI. **Related:** `ADM-002`. |
| **ADM-004** | Báo cáo quản trị hiệu suất, doanh thu & tuổi nợ | `[BA-PROPOSED]` · *Proposed* | **Actor:** Kế toán trưởng, System Admin. **Main Flow:** Tổng hợp theo tháng/quý: KH mới, tỷ lệ gia hạn thành công/bỏ, cơ cấu tuổi nợ, tần suất tạo phiếu & sử dụng AI → Xuất Excel/PDF. **AC:** Số liệu tài chính khớp 100% với báo cáo `AR-003`. **Related:** `AR-003`, `SVC-003`. |
| **ADM-005** | Cấu hình tham số nghiệp vụ động | `[BA-PROPOSED]` · *Proposed* | **Actor:** System Admin, Kế toán trưởng. **Main Flow:** Quản lý thuế suất VAT mặc định, bảng giá gói dịch vụ tính chênh (`TAX-003`), bảng giá hợp đồng & danh sách pháp nhân Bên A (`DOC-005`), tài khoản định khoản MISA mặc định (`AR-006`), hạn mức AI ngày. **AC:** Thay đổi áp dụng cho chứng từ mới, không làm sai lệch chứng từ lịch sử. **Related:** `TAX-003`, `DOC-005`, `AR-006`. |

---

## PHẦN 6 – PHÂN TÍCH KHOẢNG TRỐNG & CẢI TIẾN SẢN PHẨM (PRODUCT ENHANCEMENT & GAP ANALYSIS)

### 6.0. Bảng đối chiếu nguồn gốc 64 chức năng (Website vs Source Code vs Đề xuất mới)

Tổng cộng 64 chức năng: Cả 2 bên đều có: 21 | Chỉ có ở Source code [SRC-B]: 23 | Chỉ có ở Website [SRC-A]: 11 | Đề xuất mới [BA-PROPOSED]: 9.

Bảng dưới đây phân tách minh bạch nguồn gốc của từng chức năng để dễ dàng đối chiếu giữa hệ thống thực tế (`[SRC-A]`), mã nguồn tham khảo (`[SRC-B]`) và các đề xuất mới (`[BA-PROPOSED]`):

| Mã CN | Tên chức năng | Website `[SRC-A]` | Source Code `[SRC-B]` | Phân loại nguồn | Hướng xử lý trên AccOffice |
|---|---|---|---|---|---|
| **AUTH-001** | Đăng nhập tài khoản & mật khẩu | Có (User + Pass) | Không (chỉ TOTP) | Chỉ có ở Website [SRC-A] | Kế thừa đăng nhập User/Pass của SRC-A kết hợp 2FA của SRC-B |
| **AUTH-002** | Xác thực TOTP 2FA khi đăng nhập | Không | Có (TOTP-only scan) | Chỉ có ở Source code [SRC-B] | Cải tiến: dùng làm lớp 2FA theo đúng user, mã hóa secret |
| **AUTH-003** | Khóa tạm thời theo IP và tài khoản khi đăng nhập sai | Không (trừ /noibo/) | Có (IP + Global lock) | Chỉ có ở Source code [SRC-B] | Cải tiến: khóa theo IP & từng tài khoản, bỏ khóa toàn công ty |
| **AUTH-004** | Đăng xuất thiết bị hiện tại và đăng xuất mọi thiết bị | Có (Đăng xuất) | Có (+Đăng xuất mọi thiết bị) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa cơ chế tăng session_version từ SRC-B |
| **AUTH-005** | Đổi mật khẩu cá nhân | Có (Modal đổi MK) | Không | Chỉ có ở Website [SRC-A] | Kế thừa từ SRC-A, bổ sung tăng session_version |
| **AUTH-006** | Phân quyền chi tiết theo vai trò và chức năng | Không rõ (1 role chuẩn) | Có (2 role: admin/user) | Cả 2 bên đều có [SRC-A + SRC-B] | Cải tiến lên RBAC 4 vai trò kiểm tra ở server-side |
| **AUTH-007** | Bảo vệ CSRF, CSP và tải tệp tin an toàn | Có (CSRF token) | Có (Origin + CSP + Sandbox) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa chuẩn bảo mật Origin/CSP/Sandbox từ SRC-B |
| **DASH-001** | Bảng điều khiển tổng quan theo vai trò | Có (Spotlight + 6 card) | Có (13 tile + CRM widget) | Cả 2 bên đều có [SRC-A + SRC-B] | Hợp nhất & hiển thị KPI/cảnh báo theo vai trò |
| **DASH-002** | Thanh điều hướng SPA và tìm kiếm toàn cục (Command Palette) | Không (dùng iframe) | Không (MPA reload) | Đề xuất mới [BA-PROPOSED] | Mới: SPA định tuyến URL thực + Command Palette Ctrl+K |
| **DASH-003** | Ghim công cụ hay dùng và lịch sử truy cập gần đây | Có (/sync.php thống kê) | Không | Chỉ có ở Website [SRC-A] | Kế thừa thống kê hay dùng, thêm ghim lối tắt cá nhân |
| **CRM-001** | Danh sách khách hàng và tìm kiếm không dấu đa trường | Không | Có (không phân trang) | Chỉ có ở Source code [SRC-B] | Cải tiến: thêm phân trang server-side & cột search_text |
| **CRM-002** | Tạo mới và cập nhật hồ sơ khách hàng kèm tra cứu MST tự động | Không | Có (kèm nút Tra MST) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B, bổ sung trường ma_misa |
| **CRM-003** | Xem hồ sơ chi tiết khách hàng 360 độ | Không | Có (KH + DV + Công nợ) | Chỉ có ở Source code [SRC-B] | Cải tiến thành Hồ sơ 360° (+Lịch sử phiếu/hợp đồng) |
| **CRM-004** | Xóa mềm / Ngừng theo dõi khách hàng | Không | Có (Xóa cứng Admin) | Chỉ có ở Source code [SRC-B] | Cải tiến: ưu tiên xóa mềm & qua phê duyệt KTT |
| **CRM-005** | Import khách hàng hàng loạt từ CSV/Excel có đối chiếu theo dòng | Không | Có (CSV 5.000 dòng) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B |
| **CRM-006** | Xuất danh sách khách hàng ra CSV và Excel (.xlsx) | Không | Có (CSV + XLSX) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B |
| **SVC-001** | Đăng ký và cập nhật dịch vụ (CKS, HĐĐT, BHXH, Khác) | Không | Có (cks/hddt/bhxh/khac) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B |
| **SVC-002** | Gia hạn nhanh dịch vụ (+30 ngày, +1/2/3 năm) kèm lưu lịch sử | Không | Có (ghi đè ngày hạn) | Chỉ có ở Source code [SRC-B] | Cải tiến: bổ sung bảng service_renewals lưu lịch sử gia hạn |
| **SVC-003** | Màn hình theo dõi dịch vụ sắp hết hạn và quá hạn | Không | Có (lọc 7/30/60/90d) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B |
| **SVC-004** | Nhắc việc gia hạn tự động và ghi nhận trạng thái chăm sóc | Không | Không | Đề xuất mới [BA-PROPOSED] | Mới: nhắc việc tự động mốc 30/15/7d & trạng thái CSKH |
| **AR-001** | Ghi nhận bút toán Phát sinh Nợ (Debit) và Thu tiền (Credit) | Không | Có (Nợ/Có cơ bản) | Chỉ có ở Source code [SRC-B] | Cải tiến: thêm hạn thanh toán due_date & PT thanh toán |
| **AR-002** | Quản lý hạn thanh toán và đối trừ công nợ theo hóa đơn | Không | Không (chỉ FIFO ngầm) | Đề xuất mới [BA-PROPOSED] | Mới: bảng đối trừ hóa đơn ledger_allocations |
| **AR-003** | Tổng hợp công nợ theo kỳ và phân tích tuổi nợ FIFO | Không | Có (4 nhóm tuổi nợ) | Chỉ có ở Source code [SRC-B] | Kế thừa thuật toán FIFO Aging từ SRC-B |
| **AR-004** | Xuất báo cáo công nợ tổng hợp và sổ chi tiết phát sinh (.xlsx / .csv) | Không | Có (XLSX 2 sheet + CSV) | Chỉ có ở Source code [SRC-B] | Kế thừa OOXML XLSX builder từ SRC-B |
| **AR-005** | Xóa hoặc lập bút toán điều chỉnh/hủy bút toán sai | Không | Có (chỉ Admin xóa) | Chỉ có ở Source code [SRC-B] | Cải tiến: phân luồng phê duyệt & lập bút toán đảo khi khóa sổ |
| **AR-006** | Xuất dữ liệu chuẩn định dạng Import MISA (Khách hàng, Bán hàng, Thu tiền) | Không | Chỉ có trong đề xuất (.md) | Chỉ có ở Source code [SRC-B] | Hiện thực hóa: xuất 3 file Excel Import MISA + exported_at |
| **AR-007** | Tạo thư đối chiếu công nợ và nhắc nợ định kỳ cho khách hàng | Không | Không | Đề xuất mới [BA-PROPOSED] | Mới: xuất biên bản đối chiếu & nhắc nợ khách hàng |
| **DOC-001** | Danh sách mẫu phiếu yêu cầu và hợp đồng có phân loại & tìm kiếm | Có (23 card chưa phân loại) | Có (danh sách mẫu) | Cả 2 bên đều có [SRC-A + SRC-B] | Hợp nhất, phân loại theo Loại phiếu & Nhà cung cấp |
| **DOC-002** | Tải lên file Word gốc và tự động nhận diện vị trí điền dữ liệu | Không (code cứng PHP) | Có (DOCX Slot Engine) | Chỉ có ở Source code [SRC-B] | Kế thừa DOCX Engine tự nhận diện 4 loại slot từ SRC-B |
| **DOC-003** | Gắn thẻ biến động vào file Word và kiểm thử kết xuất mẫu | Không | Có (Apply tags + dry-run) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B, sửa hỗ trợ checkbox chọn nhiều |
| **DOC-004** | Điền biểu mẫu động kèm tự động lấy thông tin từ CRM, Tra cứu MST và OCR | Có (MST + OCR) | Có (MST + OCR) | Cả 2 bên đều có [SRC-A + SRC-B] | Cải tiến: kết nối trực tiếp dữ liệu từ CRM 360° |
| **DOC-005** | Tạo hợp đồng dịch vụ với bảng tính gói cước, phí khởi tạo và đọc số tiền bằng chữ | Có (7 mẫu HĐ cứng) | Không | Chỉ có ở Website [SRC-A] | Cải tiến: động hóa bảng giá gói cước & đọc tiền bằng chữ |
| **DOC-006** | Xem trước, xuất file DOCX và In/Lưu PDF chuẩn A4 | Có (DOCX/PDF/In) | Có (DOCX/In PDF A4) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa engine căn chỉnh font & A4 từ SRC-B |
| **DOC-007** | Lưu trữ lịch sử phiếu yêu cầu và hợp đồng đã tạo theo khách hàng | Không (chỉ đếm tổng) | Không (chỉ đếm uses) | Đề xuất mới [BA-PROPOSED] | Mới: lưu snapshot phiếu đã tạo & nút Nhân bản |
| **INV-001** | Tra cứu trạng thái cập nhật TK01-MS theo mã thông điệp | Có (check-ms) | Không (ghi nhận chưa làm) | Chỉ có ở Website [SRC-A] | Kế thừa nghiệp vụ tra cứu mã thông điệp V... từ SRC-A |
| **INV-002** | Khởi tạo mẫu hóa đơn điện tử MS-Invoice tự động | Có (invoice-builder) | Không (ghi nhận chưa làm) | Chỉ có ở Website [SRC-A] | Kế thừa & cải tiến bảo mật token thay cho nhập pass thô |
| **INV-003** | Lọc và tải hóa đơn điện tử MS-Invoice hàng loạt (PDF/XML) | Có (invoice-downloader) | Không (ghi nhận chưa làm) | Chỉ có ở Website [SRC-A] | Kế thừa & cải tiến bảo mật kết nối cổng MS-Invoice |
| **INV-004** | Thư viện album mẫu hóa đơn và bảng báo giá theo nhà cung cấp | Có (5 NCC + 7 album) | Có (mục Library) | Cả 2 bên đều có [SRC-A + SRC-B] | Hợp nhất báo giá NCC và album mẫu hóa đơn |
| **TAX-001** | Tính VAT xuôi/ngược chuẩn làm tròn hóa đơn điện tử | Có (Cộng/Tách VAT) | Có (+Xử lý lệch 1đ) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa thuật toán giải lệch 1 đồng & 8% đến 31/12/2026 từ SRC-B |
| **TAX-002** | Tính ngược đơn giá trước thuế và sau thuế từ tổng tiền | Có (Tính đơn giá) | Có (4 số lẻ + copy) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa từ SRC-B |
| **TAX-003** | Tính VAT chênh lệch và thuế TNDN gói dịch vụ | Có (vat_chenh) | Không | Chỉ có ở Website [SRC-A] | Kế thừa từ SRC-A, cải tiến cấu hình bảng giá gói động |
| **TAX-004** | Tra cứu thông tin doanh nghiệp và cá nhân (TNCN) theo MST | Có (DN + TNCN) | Có (DN VietQR + lịch sử) | Cả 2 bên đều có [SRC-A + SRC-B] | Hợp nhất tab DN + TNCN (SRC-A) và lịch sử + đối chiếu CRM (SRC-B) |
| **TAX-005** | Tra cứu mã cơ quan BHXH theo địa bàn hành chính 2 cấp | Có (BHXH 2 cấp) | Có (BHXH 2 cấp) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa tìm kiếm không dấu từ SRC-B |
| **TAX-006** | Import và cập nhật danh mục mã cơ quan BHXH từ CSV | Không | Có (Import CSV an toàn) | Chỉ có ở Source code [SRC-B] | Kế thừa cơ chế atomic swap từ SRC-B |
| **SIGN-001** | Tạo liên kết ký số PDF từ xa cho khách hàng | Có (sign-pdf <=25MB) | Không | Chỉ có ở Website [SRC-A] | Kế thừa từ SRC-A, bổ sung TTL & gắn Hồ sơ KH |
| **SIGN-002** | Ký số trực tiếp trên phiếu/hợp đồng vừa tạo | Có (chỉ trên form=1) | Không (chưa làm) | Chỉ có ở Website [SRC-A] | Cải tiến: đồng bộ nút Ký số cho mọi mẫu phiếu & hợp đồng |
| **SIGN-003** | Ghép nhiều tệp PDF (Merge PDF) kéo thả sắp xếp thứ tự | Có (Merge PDF) | Có (Merge PDF) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa xử lý 100% client-side từ SRC-B |
| **SIGN-004** | Chuyển đổi PDF sang ảnh PNG theo độ phân giải | Có (PDF -> PNG) | Có (PDF -> PNG/ZIP) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa từ SRC-B |
| **SIGN-005** | Chuyển đổi nhiều ảnh thành 1 tệp PDF chuẩn A4 | Có (Ảnh -> PDF) | Có (Ảnh -> PDF A4) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa từ SRC-B |
| **SIGN-006** | Nén giảm dung lượng tệp PDF | Có (Nén PDF) | Có (Nén PDF DPI) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa từ SRC-B |
| **SIGN-007** | Chuyển đổi Word (.doc/.docx/.odt) sang PDF | Có (Word -> PDF server) | Có (Word -> PDF print) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa giữ đúng font tiếng Việt |
| **LIB-001** | Quản lý và tải xuống kho phần mềm, bộ cài Token & Driver | Có (64 file/6 folder) | Có (4 phân mục R2) | Cả 2 bên đều có [SRC-A + SRC-B] | Hợp nhất kho phần mềm & tài liệu có log tải |
| **LIB-002** | Tải lên tệp dung lượng lớn (>100MB) và quản lý thư mục | Không rõ giao diện | Có (Upload <=95MB) | Chỉ có ở Source code [SRC-B] | Cải tiến: upload >100MB qua presigned URL & log đổi tên |
| **LIB-003** | Thư viện biểu mẫu đăng ký nộp thuế điện tử theo ngân hàng | Có (40 biểu mẫu NH) | Có (mục bieumau) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa 40 NH từ SRC-A, sửa lỗi gán nhầm tên SMBC/MB/NAB |
| **LIB-004** | Phân vùng tài liệu mật nội bộ theo phân quyền vai trò (thay mã pin tĩnh) | Có (/noibo/ khóa PIN) | Không | Chỉ có ở Website [SRC-A] | Thay thế PIN tĩnh bằng phân vùng RBAC + Audit Log |
| **LIB-005** | Quản lý và đọc bài viết hướng dẫn kỹ thuật (Markdown) | Có (6 file .txt) | Có (Markdown + Editor) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa trình soạn & render Markdown chống XSS từ SRC-B |
| **AI-001** | Trích xuất thông tin tự động từ ảnh/PDF ĐKKD và CCCD bằng AI | Có (OCR 7 trường) | Có (OCR 13 trường) | Cả 2 bên đều có [SRC-A + SRC-B] | Kế thừa 13 trường từ SRC-B, bổ sung hạn mức lượt/ngày |
| **AI-002** | Trợ lý AI hỏi đáp nghiệp vụ kế toán có tóm tắt ngữ cảnh & streaming | Không | Có (Chat + tóm tắt) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B, bổ sung phản hồi streaming SSE |
| **AI-003** | Trợ lý AI tra cứu tri thức nội bộ và dữ liệu CRM được phân quyền (RAG) | Không | Không | Đề xuất mới [BA-PROPOSED] | Mới: Trợ lý AI tra cứu tri thức & CRM theo đúng RBAC |
| **ADM-001** | Quản lý tài khoản người dùng, cấp QR 2FA và thu hồi quyền truy cập | Không thấy trên UI | Có (User + QR + Kick) | Chỉ có ở Source code [SRC-B] | Kế thừa từ SRC-B, nâng cấp luồng Password + 2FA |
| **ADM-002** | Quy trình phê duyệt bút toán điều chỉnh, xóa dữ liệu và xuất báo cáo quan trọng | Không | Không | Đề xuất mới [BA-PROPOSED] | Mới: hàng đợi phê duyệt xóa KH, sửa công nợ, xuất MISA |
| **ADM-003** | Nhật ký hoạt động hệ thống phân trang và lưu vết giá trị trước/sau | Không thấy trên UI | Có (300 dòng gần nhất) | Chỉ có ở Source code [SRC-B] | Cải tiến: phân trang, lọc & lưu vết JSON diff trước/sau |
| **ADM-004** | Báo cáo thống kê hiệu suất vận hành, doanh thu dịch vụ và công nợ tổng hợp | Không | Không | Đề xuất mới [BA-PROPOSED] | Mới: báo cáo quản trị doanh thu, gia hạn & tuổi nợ |
| **ADM-005** | Quản lý cấu hình tham số nghiệp vụ (Thuế suất, Giá gói, Tài khoản MISA, Pháp nhân Bên A) | Không (hardcode) | Không (hardcode) | Đề xuất mới [BA-PROPOSED] | Mới: cấu hình động VAT, giá gói, pháp nhân, TK MISA |

### 6.1. Đối chiếu toàn diện 7 chiều giữa Hai Nguồn
1. **Có trên Website (`[SRC-A]`), chưa có trong Source Code (`[SRC-B]`):**
   - Tiện ích tự động hóa HĐĐT: Tra cứu TK01-MS (`INV-001`), Khởi tạo mẫu HĐĐT (`INV-002`), Tải HĐĐT hàng loạt (`INV-003`).
   - Máy tính VAT chênh lệch & thuế TNDN (`TAX-003`).
   - Thư viện 40 biểu mẫu đăng ký nộp thuế ngân hàng (`LIB-003`).
   - Tạo liên kết ký số PDF từ xa (`SIGN-001`) & Nút Ký số trên phiếu (`SIGN-002`).
   - 7 mẫu hợp đồng dịch vụ có bảng tính gói cước & đọc tiền bằng chữ (`DOC-005`).
   - Tra cứu MST TNCN (tab cá nhân) (`TAX-004`).
   - Phân vùng tài liệu mật nội bộ (`/modules/noibo/`).
   - Cơ chế Đổi mật khẩu, Gói cước thương mại & SePay (không áp dụng cho sản phẩm nội bộ).
2. **Có trong Source Code (`[SRC-B]`), chưa thấy trên Website (`[SRC-A]`):**
   - Toàn bộ phân hệ CRM Khách hàng (`CRM-001`..`006`), Dịch vụ & Gia hạn (`SVC-001`..`003`), Công nợ & FIFO Aging (`AR-001`, `AR-003`, `AR-004`).
   - DOCX Engine tự động nhận diện slot & gắn thẻ `{key}` (`DOC-002`, `DOC-003`).
   - Trợ lý AI Chat có tóm tắt hội thoại (`AI-002`).
   - Quản trị User, TOTP QR, Audit Log (`ADM-001`, `ADM-003`) & Import danh mục BHXH (`TAX-006`).
   - Đề xuất tích hợp MISA (`docs/de-xuat-tich-hop-misa.md`).
3. **Tồn tại ở cả hai nguồn:** Tạo phiếu yêu cầu CKS (DOCX/PDF), Tính VAT xuôi/ngược & đơn giá, Tra cứu MST, Tra cứu mã CQ BHXH 2 cấp, Bộ 5 công cụ PDF client-side, Trích xuất AI OCR ĐKKD/CCCD, Kho phần mềm/Báo giá/Album mẫu HĐ, Kho bài viết hướng dẫn kỹ thuật.
4. **Chức năng trùng lặp hoặc có thể hợp nhất:**
   - 23 card phiếu/hợp đồng rời rạc (`[SRC-A]`) hợp nhất vào Kho mẫu động phân nhóm (`DOC-001`..`005`).
   - `Tải về phần mềm` + `Báo giá` + `Mẫu HĐ` + `Biểu mẫu NH` + `Nội bộ` tổ chức lại gọn vào `LIB` và `INV`.
5. **Đang triển khai chưa tốt:**
   - Auth chỉ dùng 6-digit OTP quét toàn bộ user + khóa toàn công ty (`MAX_FAIL_GLOBAL`) (`[SRC-B]`).
   - Iframe shell làm mất URL, không Back/Forward/Bookmark được (`[SRC-A]`).
   - Subdomain HĐĐT bắt nhập mật khẩu thô lặp lại (`[SRC-A]`).
   - CRM không phân trang, tải 5.000 dòng vào RAM Worker; gia hạn ghi đè mất lịch sử; công nợ thiếu `due_date`, `payment_method`, `exported_at` (`[SRC-B]`).
   - `phieu.ts` ép mọi nhóm checkbox thành radio; `LIB` giới hạn upload 95MB (`[SRC-B]`).
   - Sai sót dữ liệu tên ngân hàng (`SMBC`/`MB Bank`, `NAB`, `BVB` trùng), typo URL `/dowload/` (`[SRC-A]`).
6. **Cần bổ sung mới cho AccOffice:** RBAC 4 vai trò (`AUTH-006`), Command Palette (`DASH-002`), Hồ sơ KH 360° & Lịch sử phiếu (`CRM-003`, `DOC-007`), Lịch sử gia hạn & Nhắc việc tự động (`SVC-002`, `SVC-004`), Đối trừ hóa đơn & Xuất 3 file MISA (`AR-002`, `AR-006`), Quy trình phê duyệt (`ADM-002`), Audit Log diff (`ADM-003`), Cấu hình tham số động (`ADM-005`), AI RAG phân quyền (`AI-003`).
7. **Thay thế có bảo toàn nghiệp vụ:** Thay login OTP-only bằng Username/Password + TOTP 2FA; thay mã PIN tĩnh `/noibo/` bằng phân vùng RBAC; thay 23 form PHP cứng bằng DOCX Engine + Bảng giá hợp đồng động; thay iframe shell bằng SPA URL routing.

### 6.2. Bảng phân tích Cải tiến Trọng tâm

| Hành vi hiện tại (Existing Behavior) | Vấn đề (Problem) | Cải tiến đề xuất (Proposed Improvement) | Tác động nghiệp vụ (Business Impact) |
|---|---|---|---|
| Đăng nhập chỉ nhập 6 số TOTP, quét toàn bộ `users` & khóa toàn cục sau 60 lần sai (`[SRC-B]`) | Nguy cơ xung đột OTP khi đông nhân sự; 1 IP lạ có thể DoS khóa cả công ty | Đăng nhập `Username/Password` + `TOTP 2FA` theo đúng user; khóa theo IP & từng tài khoản (`AUTH-001`..`003`) | Bảo mật chuẩn doanh nghiệp, loại bỏ rủi ro DoS toàn hệ thống |
| Giao diện bọc trong `<iframe id="main-frame">` (`[SRC-A]`) | F5 tải lại về Trang chủ, không chia sẻ link trực tiếp, nút Back/Forward vô dụng | Kiến trúc SPA định tuyến URL thực + `Ctrl+K` Command Palette (`DASH-002`) | Tăng tốc độ chuyển màn hình và khả năng làm việc đa tab |
| 23 mẫu phiếu/hợp đồng code cứng bằng PHP, thiếu liên kết CRM (`[SRC-A]`) | Mỗi lần thêm mẫu phải sửa code; tạo 2 phiếu cho 1 khách phải nhập lại từ đầu | Hợp nhất vào DOCX Engine động + Bảng giá hợp đồng + Nạp dữ liệu từ CRM 360° & Lưu lịch sử (`DOC-001`..`007`) | Giảm 70% thời gian lập hồ sơ, không phụ thuộc lập trình viên khi đổi mẫu |
| Gia hạn dịch vụ ghi đè trực tiếp `start_date`/`expiry_date` (`[SRC-B]`) | Mất toàn bộ lịch sử gia hạn các năm trước, không đối chiếu được doanh thu tái tục | Bổ sung bảng `service_renewals` lưu vết từng lần gia hạn + nhắc việc mốc 30/15/7 ngày (`SVC-002`, `SVC-004`) | Bảo toàn lịch sử hợp đồng dịch vụ và chống sót gia hạn |
| Sổ công nợ thiếu `due_date`, `payment_method`, chưa xuất MISA (`[SRC-B]`) | Kế toán vẫn phải nhập tay lại chứng từ bán hàng/thu tiền sang MISA | Bổ sung `due_date`, `payment_method`, `ma_misa`, `exported_at` + Xuất 3 tệp Import MISA (`AR-001`, `AR-006`) | Loại bỏ nhập liệu trùng lặp giữa vận hành và kế toán thuế |
| Nhập mã PIN tĩnh vào mục `/modules/noibo/` (`[SRC-A]`) | Dễ lộ mã PIN dùng chung, không biết ai đã tải tài liệu mật | Thay bằng phân vùng RBAC (`LIB-004`) kèm Audit Log bắt buộc | Kiểm soát chặt chẽ tài liệu mật theo từng cá nhân |
| Nhập mật khẩu thô MS-Invoice trên subdomain ngoài (`[SRC-A]`) | Rủi ro lộ thông tin đăng nhập cổng hóa đơn của khách hàng/đại lý | Tích hợp vào phân hệ `INV` dùng phiên/token mã hóa, không lưu password thô (`INV-002`, `INV-003`) | Nâng cao an toàn thông tin tài khoản thuế/hóa đơn |

---

## PHẦN 7 – ĐẶC TẢ DỮ LIỆU (DATA SPECIFICATION)

### 7.1. Phân tách dữ liệu quan sát được vs Mô hình đề xuất
- **Dữ liệu quan sát được (`[SRC-B]` - *Verified*):** 13 bảng D1 SQLite trong `migrations/0001_init.sql`, `0002_crm.sql`, `0003_chat.sql` (`users`, `login_attempts`, `activity_log`, `files`, `articles`, `mst_history`, `bhxh`, `templates`, `customers`, `customer_services`, `ledger_entries`, `chat_conversations`, `chat_messages`).
- **Dữ liệu quan sát được (`[SRC-A]` - *Inferred từ UI*):** Chưa có quyền truy cập DB của `htechvn.net`; chỉ quan sát được thực thể qua giao diện (tài khoản, gói lượt phiếu, lịch sử truy cập, 23 form mẫu, hồ sơ ký PDF, bảng giá niêm yết).
- **Mô hình dữ liệu đề xuất cho AccOffice (`[BA-PROPOSED]`):** Kế thừa 13 bảng cốt lõi từ `[SRC-B]`, nâng cấp bảo mật và bổ sung 6 thực thể nghiệp vụ mới (`service_renewals`, `ledger_allocations`, `generated_documents`, `signing_links`, `approval_requests`, `system_settings`).

### 7.2. Các thực thể cốt lõi & Thuộc tính bổ sung `[BA-PROPOSED]`
- **`users`**: Bổ sung `username` (UNIQUE), `email` (UNIQUE), `password_hash`, `role` (`admin | chief_accountant | accountant | sales`), `totp_secret_enc` (mã hóa AES-GCM), `pinned_tools` (JSON).
- **`customers`**: Bổ sung `ma_misa` (mặc định = `mst`), `search_text` (chuỗi không dấu phục vụ tìm kiếm DB), `is_active` (soft delete), `deleted_at`.
- **`customer_services`** & **`service_renewals`** (Mới): `service_renewals` lưu `(id, service_id, old_expiry_date, new_expiry_date, renewal_term, amount, note, renewed_by, created_at)` và trường `care_status` (`pending | contacted | renewed | cancelled`).
- **`ledger_entries`** & **`ledger_allocations`** (Mới): `ledger_entries` bổ sung `due_date`, `payment_method` (`cash | bank`), `exported_at`, `parent_entry_id` (cho bút toán điều chỉnh), `is_locked`. `ledger_allocations` ánh xạ `(credit_entry_id, debit_entry_id, allocated_amount)` để đối trừ hóa đơn chính xác.
- **`templates`** & **`generated_documents`** (Mới): `templates` bổ sung `category` (`cks_request | confirm | contract`), `provider`, `is_contract`. `generated_documents` lưu `(id, template_id, customer_id, form_data_json, total_amount, created_by, created_at)`.
- **`signing_links`** (Mới): `(id, token_hash, customer_id, generated_doc_id, r2_key, signed_r2_key, status, expires_at, signed_at, created_by)`.
- **`approval_requests`** (Mới): `(id, request_type, target_table, target_id, payload_json, old_snapshot_json, reason, status, requested_by, reviewed_by, review_note, created_at, reviewed_at)`.
- **`activity_log` (Audit Log)**: Bổ sung `entity_type`, `entity_id`, `old_value_json`, `new_value_json` (bất biến).
- **`system_settings`** (Mới): `(key, value_json, updated_by, updated_at)` lưu thuế suất VAT, bảng giá tính chênh, bảng giá hợp đồng, pháp nhân Bên A, tài khoản MISA.

### 7.3. Sơ đồ quan hệ thực thể đề xuất (ERD)

```mermaid
erDiagram
    USERS ||--o{ ACTIVITY_LOG : "thuc hien"
    USERS ||--o{ APPROVAL_REQUESTS : "gui / duyet"
    USERS ||--o{ CHAT_CONVERSATIONS : "so huu"
    CHAT_CONVERSATIONS ||--o{ CHAT_MESSAGES : "chua"

    CUSTOMERS ||--o{ CUSTOMER_SERVICES : "dang ky"
    CUSTOMERS ||--o{ LEDGER_ENTRIES : "phat sinh"
    CUSTOMERS ||--o{ GENERATED_DOCUMENTS : "lap phieu"
    CUSTOMERS ||--o{ SIGNING_LINKS : "ky so"

    CUSTOMER_SERVICES ||--o{ SERVICE_RENEWALS : "gia han"
    CUSTOMER_SERVICES ||--o{ LEDGER_ENTRIES : "gan cong no"

    LEDGER_ENTRIES ||--o{ LEDGER_ALLOCATIONS : "doi tru"
    TEMPLATES ||--o{ GENERATED_DOCUMENTS : "ket xuat"
    GENERATED_DOCUMENTS ||--o{ SIGNING_LINKS : "chuyen ky"
```

### 7.4. Vòng đời trạng thái & Toàn vẹn dữ liệu
- **Dịch vụ (`SVC`):** `active` → (đến hạn) `expiring_soon` → (gia hạn) `active` + ghi `service_renewals` | hoặc `stopped`.
- **Phê duyệt (`ADM-002`):** `pending` → `approved` (thực thi tự động + Audit Log) | `rejected` (bắt buộc lý do).
- **Ký số từ xa (`SIGN-001`):** `pending` → `signed` (lưu file đã ký) | `expired` (hết TTL).
- **Toàn vẹn kế toán:** Tiền tệ lưu `INTEGER` VND (không dùng float). Múi giờ nghiệp vụ chuẩn hóa `UTC+7` ở cả server và client (khắc phục lỗi lệch ±1 ngày khi dùng `Date.parse` ở client).

---

## PHẦN 8 – ĐỊNH HƯỚNG THIẾT KẾ GIAO DIỆN & TRẢI NGHIỆM (UI/UX REDESIGN SPECIFICATION)

### 8.1. Định hướng & Hệ thống thiết kế (Design System)
- **Triết lý:** Clean Enterprise, Minimalist, Information-oriented. Loại bỏ hoàn toàn cảm giác "UI tạo tự động", không lạm dụng gradient, không hiệu ứng phát sáng/animation rườm rà, bo góc tinh tế (`4px–6px` cho input/button, `8px` cho card).
- **Bảng màu tiết chế:** Nền chính trắng/xám nhạt (`#F8FAFC`), bề mặt card trắng (`#FFFFFF`) viền mảnh (`1px solid #E2E8F0`), chữ chính slate đậm (`#0F172A`), màu nhấn chính xanh cobalt doanh nghiệp (`#1D4ED8`), màu trạng thái ngữ nghĩa chuẩn kế toán (Đỏ quá hạn `#DC2626`, Vàng cảnh báo `#D97706`, Xanh hoàn tất/trả trước `#059669`).
- **Typography:** Font chữ rõ nét (`Inter` cho giao diện/bảng biểu, `JetBrains Mono` cho MST, số tiền, mã chứng từ, bảng số liệu `tabular-nums` căn phải).

### 8.2. Kiến trúc thông tin & Điều hướng (Không dùng Iframe)
- **Bố cục chuẩn:** Sidebar trái thu gọn được (5 nhóm: *Tổng quan*, *Khách hàng & Công nợ*, *Phiếu & Hợp đồng*, *Hóa đơn & Thuế*, *Kho & AI*, *Quản trị*), Header trên cùng chứa Breadcrumb + Nút tìm kiếm toàn cục `Ctrl+K` + Hồ sơ cá nhân.
- **Tối ưu bảng dữ liệu & Biểu mẫu kế toán:**
  - Bảng dữ liệu mật độ cao (compact rows `36px–40px`), tiêu đề dính (`sticky header`), cột số tiền căn phải, hỗ trợ phím tắt `Tab`/`Enter` khi nhập bút toán hoặc điền phiếu.
  - Đầy đủ 4 trạng thái chuẩn trên mọi màn hình: *Loading* (skeleton mảnh), *Empty State* (hướng dẫn hành động tiếp theo), *Error State* (thông báo rõ nguyên nhân + nút thử lại), *Responsive* (ưu tiên Desktop 1280px+, tương thích Tablet/Mobile cho tra cứu nhanh & gọi khách).

### 8.3. Cải tiến các màn hình trọng điểm so với hệ thống tham khảo
- **Hồ sơ Khách hàng 360°:** Gom thông tin KH + Dịch vụ + Sổ công nợ + Lịch sử phiếu về 1 màn hình có tab (thay vì rời rạc giữa các trang như `[SRC-B]` hoặc hoàn toàn không có như `[SRC-A]`).
- **Trình tạo Phiếu & Hợp đồng:** Chia 2 cột song song (Trái: Form nhập liệu có nút nạp từ CRM/MST/OCR; Phải: Xem trước bản A4 theo thời gian thực) thay vì phải bấm mở modal mới thấy bản xem trước.
- **Danh sách mẫu phiếu:** Thêm bộ lọc theo Loại/Nhà cung cấp và thanh tìm kiếm ngay đầu trang (khắc phục việc phải cuộn tìm trong 23 card giống nhau ở `[SRC-A]`).

---

## PHẦN 9 – YÊU CẦU PHI CHỨC NĂNG (NON-FUNCTIONAL REQUIREMENTS)

1. **Bảo mật & Xác thực:** Mật khẩu băm Argon2id/bcrypt; `totp_secret` mã hóa AES-GCM; cookie `HttpOnly; SameSite=Lax; Secure`; kiểm tra `Origin` chống CSRF; CSP nghiêm ngặt; sandbox file tải về.
2. **Phân quyền & Kiểm toán:** RBAC 4 vai trò kiểm tra ở server-side; Audit Log bất biến lưu diff trước/sau, IP, thời gian.
3. **Hiệu năng:** Phân trang server-side mọi danh sách > 50 dòng (CRM, Công nợ, Audit Log); truy vấn Dashboard/Danh sách < 300ms; xử lý PDF client-side không làm treo trình duyệt.
4. **Độ tin cậy & Toàn vẹn dữ liệu:** Mọi thao tác import hàng loạt (KH, BHXH) phải validate toàn bộ và dùng batch/transaction an toàn; sao lưu CSDL tự động hàng ngày (Point-in-Time Recovery).
5. **Khả năng bảo trì & Nhập/Xuất:** Tham số nghiệp vụ (thuế suất, bảng giá, tài khoản MISA) cấu hình động trong DB; xuất Excel `.xlsx` chuẩn OOXML UTF-8 và CSV UTF-8 BOM.

---

## PHẦN 10 – CÂU HỎI MỞ & GIẢ ĐỊNH (OPEN QUESTIONS & ASSUMPTIONS)

### 10.1. Nội dung chưa xác minh (Pending / Restricted)
1. **Phân vùng `/modules/noibo/` trên `htechvn.net`:** Bị khóa mã bảo mật, chưa rõ danh mục tệp cụ thể bên trong (đã đề xuất cơ chế thay thế tương đương bằng phân vùng RBAC `LIB-004`).
2. **Giao thức API nội bộ của `invoice-builder` & `invoice-downloader`:** Chưa gửi request thật do nguyên tắc chỉ đọc; cần xác nhận nhà cung cấp MS-Invoice có cung cấp Open API/Token chính thức để thay thế việc nhập username/password.
3. **Mẫu file Import thực tế của MISA SME.NET / AMIS:** Cần kế toán trưởng cung cấp 3 file mẫu Excel chuẩn đang dùng tại doanh nghiệp để ánh xạ đúng tên cột 100% (`AR-006`).
4. **Cơ chế lưu trữ chữ ký số từ xa (`SIGN-001`) & tích hợp USB Token (`SIGN-002`):** Cần chốt nhà cung cấp dịch vụ ký số (Remote Signing / USB Token local agent) sẽ sử dụng.

### 10.2. Giả định & Rủi ro
- **Giả định:** AccOffice phục vụ vận hành nội bộ công ty (không bán gói thuê bao thu tiền nhân viên qua SePay).
- **Rủi ro:** API tra cứu MST công cộng (VietQR) có độ trễ cập nhật ~1 tháng hoặc thiếu MST 12 số của HKD → Giảm thiểu bằng cơ chế nguồn dự phòng và đối chiếu chéo CRM nội bộ (`TAX-004`).

---

## PHẦN 11 – ĐỀ XUẤT SẢN PHẨM CUỐI CÙNG (FINAL PRODUCT RECOMMENDATION)

### 11.1. Tổng hợp kiến trúc chức năng cuối cùng
Hệ thống **AccOffice** gồm **12 Module** với **64 chức năng** được chuẩn hóa (`24 Core`, `27 Enhancement`, `13 New`), trong đó:
- **Kế thừa trọn vẹn:** DOCX Engine tự động gắn thẻ, Tính VAT chuẩn 1đ & đơn giá 4 số lẻ, Bộ 5 công cụ PDF client-side, Tra cứu MST/BHXH 2 cấp, Sổ công nợ FIFO aging & Xuất `.xlsx`, AI OCR 13 trường, Kho phần mềm & Tri thức Markdown.
- **Cải tiến cốt lõi:** Bảo mật Auth (Password + TOTP 2FA + khóa theo IP/tài khoản), Tìm kiếm CRM phân trang server-side, Gia hạn dịch vụ có lưu lịch sử, Tích hợp CRM ↔ Phiếu/Hợp đồng ↔ Công nợ, Upload file >100MB, Bảo vệ phân vùng tài liệu mật bằng RBAC.
- **Tính năng mới chiến lược:** Xuất 3 tệp Import MISA (`AR-006`), Quản lý hạn thanh toán & đối trừ hóa đơn (`AR-002`), Hàng đợi phê duyệt (`ADM-002`), Hợp đồng bảng giá động (`DOC-005`), Lịch sử phiếu khách hàng (`DOC-007`), Command Palette (`DASH-002`), AI RAG phân quyền (`AI-003`), Cấu hình tham số động (`ADM-005`).

### 11.2. Lộ trình triển khai đề xuất
- **Giai đoạn 1 (MVP – Nền tảng & Tác nghiệp hàng ngày):** `AUTH`, `DASH`, `CRM`, `SVC` (kèm lịch sử gia hạn), `DOC` (DOCX Engine + Hợp đồng bảng giá + CRM auto-fill), `TAX` (VAT, MST, BHXH), `ADM-001/003/005`.
- **Giai đoạn 2 (Kế toán Công nợ, MISA & Phê duyệt):** `AR` đầy đủ (Hạn thanh toán, Đối trừ, FIFO Aging, Xuất MISA 3 file, Đối chiếu công nợ), `ADM-002` (Phê duyệt), `LIB` (>100MB, Biểu mẫu NH chuẩn hóa, Tài liệu mật RBAC), `SIGN`.
- **Giai đoạn 3 (Tự động hóa HĐĐT & AI Nâng cao):** `INV` (TK01, Tạo mẫu, Tải HĐ hàng loạt), `AI-002/003` (Streaming + RAG phân quyền), `SVC-004` (Nhắc việc tự động), `ADM-004` (Báo cáo quản trị).
