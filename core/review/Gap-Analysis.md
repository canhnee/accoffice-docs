# Phân tích khoảng trống (Gap Analysis)

Tài liệu đối chiếu **đủ 38 chức năng MVP** và **10 chức năng mở rộng (`LIB-006..013`, `AI-002..003`)** với SRS, mã nguồn Backend, mã nguồn Frontend, Database schema, API, phân quyền và test hiện có. Không thay đổi quy ước 3 trạng thái trong `process.md`.

**Chú giải nhãn kỹ thuật:** `MATCH` (Đáp ứng đặc tả), `PARTIAL` (Đáp ứng một phần), `MISSING` (Chưa triển khai), `CONFLICT` (Mâu thuẫn với đặc tả), `REFACTOR` (Cần cải tổ kiến trúc), `UNVERIFIED` (Chưa đủ bằng chứng).

---

## 1. Nhóm AUTH · Tài khoản và phiên đăng nhập (4 chức năng)

| Mã | Đánh giá (`main` / Local) | Bằng chứng (`Backend`, `Frontend`, `DB`, `Test`) | Khoảng trống & Nhận xét |
|---|---|---|---|
| **AUTH-001** | `MATCH` (Local: `REFACTOR` bảo mật) | **BE:** `AuthController.login`, `AuthService.login`, `BootstrapAdmin` (`admin/admin123`), `V1__init_core.sql` (`users`).<br>**FE:** `LoginPage.tsx` (hiện/ẩn mật khẩu, quick login dev).<br>**Test:** `AccountIntegrationTest`, `BootstrapAdminTest`, `tab_navigation.py`. | **Local chưa commit:** Thêm `refreshToken` (`V6__auth_refresh_tokens.sql`) và chuyển token từ `sessionStorage` sang `localStorage` (`httpClient.ts`). Cần rà soát: (1) `application.yml` local đặt fallback `JWT_SECRET` chuỗi cứng thay vì random UUID; (2) lưu token ở `localStorage` tăng rủi ro XSS; (3) `word_print.py` & `library_editor.py` vẫn mock `sessionStorage` nên bị lệch với local. |
| **AUTH-003** | `MATCH` | **BE:** `LoginAttempts.java` (5 lần/tài khoản, 8 lần/IP; khóa 5→10→15 phút), `V3__accounts_and_sessions.sql` (`login_attempts`).<br>**FE:** `LoginPage.tsx` (`parseLockoutSeconds` đếm ngược phút/giây).<br>**Test:** `AccountIntegrationTest`. | Đáp ứng đầy đủ đặc tả khóa lũy tiến và đếm ngược. |
| **AUTH-004** | `MATCH` | **BE:** `AuthController.logout(?all=true)`, `JwtTokenProvider.revoke/revokeAll`, `auth_sessions`.<br>**FE:** `AppShell.tsx` (đăng xuất), `AccountPage.tsx` (đăng xuất mọi thiết bị).<br>**Test:** `AccountIntegrationTest`, `tab_navigation.py`. | **Local:** `clearSessionTokens()` xóa cả access & refresh token trên `localStorage`. |
| **AUTH-005** | `MATCH` | **BE:** `AuthController.changePassword`, `PasswordPolicy.java` (≥8 ký tự, hoa/thường/số, ≤72 UTF-8 bytes), thu hồi mọi phiên.<br>**FE:** `AccountPage.tsx`.<br>**Test:** `PasswordPolicyTest`, `AccountIntegrationTest`. | Đáp ứng đầy đủ. |

---

## 2. Nhóm DASH · Trang chủ và điều hướng (3 chức năng)

| Mã | Đánh giá | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **DASH-001** | `MATCH` | **FE:** `DashboardPage.tsx` (lời chào theo giờ VN, bộ lọc lens, spotlight không dấu, lưới 5 desk, không chứa số liệu CRM/công nợ), `AppShell.tsx` (chặn `/admin` với `USER`). | Đáp ứng đầy đủ. |
| **DASH-002** | `MATCH` | **FE:** `router.tsx`, `AppShell.tsx` (dùng React 19 `<Activity>` giữ state giữa các tab), `CommandPalette.tsx` (`Ctrl+K` với `cmdk` + `foldVietnamese`).<br>**Test:** `tab_navigation.py`. | Đáp ứng đầy đủ. |
| **DASH-003** | `MATCH` | **FE:** `navigation.ts` (`pins`, `recent` max 5 desk, `toolPins` lưu `localStorage` theo `userId`), `DashboardPage.tsx`.<br>**Test:** `tab_navigation.py`. | Lưu cục bộ đúng phạm vi MVP. Khi mở rộng `LIB-006+` cần bổ sung xóa state preview/tìm kiếm khi đổi tài khoản. |

---

## 3. Nhóm ADM · Quản trị hệ thống (3 chức năng)

| Mã | Đánh giá | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **ADM-001** | `MATCH` | **BE:** `UserAdminController` (`GET /api/admin/users`, `POST /api/admin/users`, `PUT /api/admin/users/{id}`, `SecurityConfig` chặn `USER` → `403`, khóa/đổi role gọi `revokeAll`).<br>**FE:** `AdminPage.tsx`, `Users.tsx` (cấm tự khóa/hạ quyền).<br>**Test:** `AccountIntegrationTest`. | **Local:** `Users.tsx` đã sửa placeholder khớp phạm vi tìm (`tên đăng nhập, họ tên hoặc email`). Cần bổ sung test thu hồi phiên ngay khi đổi vai trò (`role` change revocation). |
| **ADM-003** | `MATCH` | **BE:** `ActivityLogController` (`GET /api/admin/activity`, BE mặc định `size=50`, FE `Activity.tsx` gửi `size=15`, lọc `userId/action/from/to`), `ActivityEventListener`, bảng `activity_log`.<br>**FE:** `Activity.tsx`.<br>**Test:** `AccountIntegrationTest`. | **Local:** `Activity.tsx` đã bổ sung nút `Xóa bộ lọc`. |
| **ADM-005** | `MATCH` | **BE:** `SettingsController` (`GET /api/settings/vat`, `GET/PUT /api/admin/settings`), `V2__seed_settings.sql`, `V3` (`legal_entities`).<br>**FE:** `Settings.tsx` (dùng `MoneyInput`).<br>**Test:** `AccountIntegrationTest`. | Đáp ứng đầy đủ. |

---

## 4. Nhóm TAX · Công cụ tính thuế và tra cứu (6 chức năng)

| Mã | Đánh giá | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **TAX-001** | `MATCH` | **FE:** `TaxToolsPage.tsx`, `DashboardPage.tsx` (widget VAT nhanh), `vatCalculator.ts` (`calcForwardVat`, `calcReverseVat`, `oneVndWarning`), `MoneyInput.tsx`.<br>**Test:** `tests/tax.test.mjs`. | Đáp ứng đầy đủ. |
| **TAX-002** | `MATCH` | **FE:** `UnitPricePanel.tsx`, `unitPriceCalculator.ts` (`BigInt`, 4 số lẻ, hỗ trợ `,` và `.`, cảnh báo `delta` và `vatDelta`).<br>**Test:** `tests/tax.test.mjs`. | Đáp ứng đầy đủ. |
| **TAX-003** | `MATCH` | **BE:** `TaxLookupController.packages` (`/api/tax/packages`).<br>**FE:** `DifferencePanel.tsx`, `difference.ts` (đã đồng bộ công thức `htechvn.net/modules/vat_chenh`).<br>**Test:** `tests/tax.test.mjs`. | Đáp ứng đặc tả đã đồng bộ; không ép kế toán nghiệm thu lại khi công thức nghiệp vụ không đổi. |
| **TAX-004** | `PARTIAL` | **BE:** `TaxLookupController.mst`, `BusinessLookup.java` (gọi VietQR).<br>**FE:** `MstPanel.tsx`.<br>**Test:** `BusinessLookupTest`. | Doanh nghiệp tra tự động đạt; **cá nhân** mới hỗ trợ copy và mở link ngoài cổng Cục Thuế (chưa tra tự động do CAPTCHA); bảng `mst_history` trong `V1` chưa dùng. **Cần tách hạng mục theo dõi riêng trong Roadmap** để PO chốt phương án fallback cho cá nhân. |
| **TAX-005** | `MATCH` *(chờ verify dữ liệu)* | **BE:** `TaxLookupController` (`/api/tax/bhxh/provinces`, `/api/tax/bhxh`), bảng `bhxh`.<br>**FE:** `BhxhPanel.tsx` (lọc không dấu, xem thêm 30 dòng, copy mã cơ quan). | Đáp ứng đặc tả kỹ thuật; vẫn giữ trạng thái chờ người dùng kiểm tra trên bộ dữ liệu BHXH thật. |
| **TAX-006** | `MATCH` *(chờ verify dữ liệu)* | **BE:** `BhxhImportController` (`POST /api/admin/bhxh/import`, preview + revision lock `409` + transaction `merge`/`replace`).<br>**FE:** `ImportPanel` trong `BhxhPanel.tsx`.<br>**Test:** `AccountIntegrationTest`. | Đáp ứng đầy đủ về mặt kỹ thuật; chờ người dùng nghiệm thu cuối cùng. |

---

## 5. Nhóm LIB · Kho tệp, biểu mẫu và bài hướng dẫn (5 chức năng MVP)

| Mã | Đánh giá (`main` / Local) | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **LIB-001** | `MATCH` trên `main` (`CONFLICT` ở local) | **BE:** `FileController`, `FileService`, `StoredFileRepository`, `V4__library_uploads.sql`.<br>**FE:** `Files.tsx`, `library.ts`.<br>**Test:** `AccountIntegrationTest`. | **Local chưa commit có bug SQL nghiêm trọng:** `FileService.search()` và `listFolders()` (`FileService.java` dòng 63, 66, 113, 116, 159, 162, 170, 182) viết cột `internal` thay vì `is_internal` → lỗi PostgreSQL (đã xác minh bằng `EXPLAIN`, chưa có test HTTP). |
| **LIB-002** | `MATCH` (`REFACTOR` cleanup) | **BE:** `FileController` (`/presign`, `/{id}/complete`, `/folder`, `DELETE`), `MinioStorageService.verifyAndCopy`.<br>**FE:** `Upload.tsx` (progress, abort, thư mục lồng cấp, `webkitdirectory`).<br>**Test:** `AccountIntegrationTest`, `library_editor.py`. | **Nợ kỹ thuật:** `FileService.cleanup()` chạy `storage.deleteObject` trong 1 `@Transactional` cho batch 100 dòng (1 lỗi làm rollback cả batch). |
| **LIB-003** | `PARTIAL` *(khoảng trống dữ liệu)* | **BE:** `BankDirectory.java` (`library-banks.json`), `FileController.banks` (`/api/files/banks`).<br>**FE:** `BankSelect.tsx`, `Files.tsx`.<br>**Test:** `AccountIntegrationTest`, `library_editor.py`. | **Tách riêng phần mềm vs dữ liệu:** Phần mềm quản lý & tìm mã ngân hàng đáp ứng đặc tả (đã được người dùng xác nhận `đã check`); khoảng trống duy nhất là **dữ liệu bộ 40 hồ sơ ngân hàng thật** chưa được nạp. |
| **LIB-004** | `MATCH` trên `main` (`CONFLICT` ở local) | **BE:** `FileService.listBySection` & `readable` kiểm tra `isInternal` và `ADMIN` (`403`).<br>**Test:** `AccountIntegrationTest`. | **Local:** Bug `internal` trong `FileService.search/folders` (xác minh qua `EXPLAIN`) ảnh hưởng trực tiếp tới tab Tài liệu nội bộ. |
| **LIB-005** | `MATCH` | **BE:** `ArticleController` (`/api/articles`, `POST`, `DELETE`).<br>**FE:** `Guides.tsx`, `MarkdownEditor.tsx` (`skipHtml`, chặn link ngoài không phải `https://`).<br>**Test:** `AccountIntegrationTest`, `library_editor.py`. | **Local:** Đã tối ưu thêm `/api/articles/search` + `GET /api/articles/{id}` (debounce 1500ms), rất tốt nhưng chưa có test cho `/search` và `/{id}`. |

---

## 6. Nhóm DOC · Phiếu và hợp đồng từ Word (6 chức năng)

| Mã | Đánh giá | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **DOC-001** | `UNVERIFIED` | **BE:** `TemplateController.list` (`GET /api/templates`).<br>**FE:** `DocumentsPage.tsx`, `Workspace.tsx` (lọc theo loại, nhà cung cấp, tìm không dấu; local đã gom 2 tab trùng lặp và dùng `?category=CONTRACT`). | Hạ từ `MATCH` xuống `UNVERIFIED` vì chưa có test tự động cho luồng `DOC` (`word_print.py:32` chỉ kiểm thử `SIGN-007`) và chưa nạp/kiểm chứng bộ mẫu thật của công ty. |
| **DOC-002** | `UNVERIFIED` (`REFACTOR`) | **BE:** `TemplateController.publish` (`validateArchive` chặn macro/ActiveX/embeddings/zip bomb, max 10 MB).<br>**FE:** `docxEngine.ts` (`detectSlots`: `dots`, `colon`, `cell`, `checkbox`), `word.ts` *(local thêm bắt lỗi `.doc` cũ)*, `Workspace.tsx`. | Chưa đủ bằng chứng kiểm thử đầy đủ trên mẫu thật gồm hộp kiểm, bảng phức tạp, tiếng Việt và chỉnh sửa tay (`word_print.py` không test luồng này). |
| **DOC-003** | `PARTIAL` (`REFACTOR`) | **BE:** `TemplateController.publish` (`POST /api/templates`).<br>**FE:** `ImportWorkspace` trong `Workspace.tsx` (bật/tắt/đổi nhãn/key/required, thử kết xuất). | **Chưa đủ bằng chứng MVP** trên mẫu thật. **Đề xuất mở rộng (ngoài câu chữ `SRS-DOC.md:15`, chờ PO chốt):** (1) `PUT/DELETE /api/templates/{id}`; (2) chọn NCC từ danh sách dùng chung; (3) nhập dữ liệu thử tùy chỉnh; (4) đưa `TemplateController` qua nền tảng `storage`. |
| **DOC-004** | `UNVERIFIED` | **BE:** `TaxLookupController.mst` (`/api/tax/mst/{mst}`), `TemplateController.original`.<br>**FE:** `FillWorkspace` (`matchMstField` không ghi đè ô đã sửa tay). | Chưa có test E2E/integration kiểm chứng luồng điền tự động & chỉnh sửa tay trên biểu mẫu thật (checkbox, bảng, tiếng Việt). |
| **DOC-005** | `UNVERIFIED` | **BE:** `TemplateController.entities` (`/api/templates/entities`), `TaxLookupController.packages`.<br>**FE:** `word.ts` (`words()` đọc tiền bằng chữ, `render()` kiểm tra `{ben_a}`, `{#lines}`, `{tong}`, `{bang_chu}`), `Workspace.tsx` (dùng `MoneyInput`). | Chưa có bằng chứng kiểm thử hợp đồng nhiều trang thật của kế toán (chỉ có unit/build cơ bản, thiếu E2E `DOC-005`). |
| **DOC-006** | `UNVERIFIED` | **FE:** `Preview.tsx`, `print.ts` (`docx-preview` trong iframe sandboxed + CSP, `--print-scale` A4, tải `.docx` và in/lưu PDF A4).<br>**Test:** `tests/word_print.py` *(lưu ý: dòng 32 chỉ test `SIGN-007`, không test xuất từ `DOC`)*. | Hạ từ `MATCH` xuống `UNVERIFIED` vì `word_print.py` chưa kiểm chứng xuất/in chứng từ từ `DOC-004/005`; đồng thời `word_print.py` đang mock `sessionStorage` (lệch `localStorage` ở local). |

---

## 7. Nhóm SIGN · Ký số và xử lý PDF (7 chức năng)

| Mã | Đánh giá (`main` / Local) | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **SIGN-001** | `MISSING` | **BE:** `SigningController.health` (`GET /api/signing/health` stub), `V1__init_core.sql` (`signing_links` chưa có entity/API).<br>**FE:** `RemoteSignPanel` trong `PdfWorkspace.tsx` (placeholder). | Chưa chốt nhà cung cấp ký số, cơ chế xác thực người ký và TTL link. |
| **SIGN-002** | `MISSING` | Chưa có luồng chuyển tài liệu từ `Preview.tsx` (`DOC-006`) sang ký số USB Token / từ xa. | Phụ thuộc chốt phương án `SIGN-001`. |
| **SIGN-003** | `PARTIAL` trên `main` (**`CONFLICT` + `REFACTOR` ở local**) | **FE (`main`):** `MergePdfPanel` + `pdfTools.ts` (`mergePdfs` bằng `pdf-lib`), `RadialPdfWheel.tsx`. | **Trên `main`:** Đã hỗ trợ kéo-thả để *thêm* tệp và nút Lên/Xuống để đổi thứ tự, nhưng **chưa hỗ trợ kéo-thả để đổi thứ tự** như `SRS-SIGN.md` dòng 15 → đánh giá `PARTIAL`.<br>**Local chưa commit (`PdfWorkspace.tsx` + `signingHistoryApi.ts` + `SigningHistoryController.java` + `V5__signing_history.sql`):** tự động upload mọi file PDF kết quả lên MinIO mà không hỏi người dùng, vi phạm nguyên tắc client-side của `SRS-SIGN` và opt-in của `LIB-011`. |
| **SIGN-004** | `MATCH` trên `main` (**`CONFLICT` ở local**) | **FE (`main`):** `PdfToPngPanel` + `pdfToPngs` (`pdfjs-dist`) + `packPngZip` (`jszip`). | Ngoài lỗi tự động upload ở local, `PdfToPngPanel` nén ZIP lại lần 2 khi bấm Download ở bản local. |
| **SIGN-005** | `MATCH` trên `main` (**`CONFLICT` ở local**) | **FE (`main`):** `ImagesToPdfPanel` + `imagesToPdf` (`pdf-lib`, khổ A4 dọc/ngang/tự động). | Bản local tự động upload file PDF A4 lên backend. |
| **SIGN-006** | `MATCH` trên `main` (**`CONFLICT` ở local**) | **FE (`main`):** `CompressPdfPanel` + `compressPdf` (3 mức, cảnh báo làm phẳng chữ/chữ ký số, chặn tải nếu lớn hơn gốc). | Bản local tự động upload file nén lên backend. |
| **SIGN-007** | `PARTIAL` | **FE:** `WordToPdfPanel` (`docx-preview` + `print.ts`).<br>**Test:** `tests/word_print.py`. | Hỗ trợ `.docx` chuẩn A4; **chưa hỗ trợ `.doc` cũ và `.odt`** (hiện báo hướng dẫn lưu lại sang `.docx`). |

---

## 8. Nhóm INV · Hóa đơn điện tử (4 chức năng)

| Mã | Đánh giá | Bằng chứng | Khoảng trống & Nhận xét |
|---|---|---|---|
| **INV-001** | `MISSING` | **BE:** `EInvoiceController.tk01` trả `READY_TO_IMPLEMENT`.<br>**FE:** `EInvoicePage.tsx` (`DeskScaffold`). | Chờ API & tài khoản tích hợp MS-Invoice. |
| **INV-002** | `MISSING` | Chưa có trong `WORKBENCH_TOOLS` (`navigation.ts`) và chưa có backend/UI. | Chờ đặc tả cấu hình mẫu & API MS-Invoice. |
| **INV-003** | `MISSING` | Chưa có backend/UI (chỉ có mục `inv-batch` planned trong `navigation.ts`). | Chờ API tải hàng loạt PDF/XML từ MS-Invoice. |
| **INV-004** | `MISSING` *(phụ thuộc dữ liệu nội bộ)* | Chưa có backend/UI (chỉ có mục `inv-quote` planned trong `navigation.ts`). | **Tách khỏi `INV-001..003`:** Không phụ thuộc API MS-Invoice; chỉ chờ bộ dữ liệu album mẫu hóa đơn và bảng báo giá theo 5 nhà cung cấp để triển khai độc lập. |

---

## 9. Chức năng mở rộng ngoài MVP (`LIB-006..013` & `AI-002..003`)

| Mã | Đánh giá | Bằng chứng & Khoảng trống |
|---|---|---|
| **LIB-006** *(Không gian riêng)* | `MISSING` | Chưa có `scope = 'PERSONAL'`, `owner_id`, API `/api/me/files`, UI *Tệp của tôi*. *(Thay đổi local `SigningHistoryController` chỉ lưu lịch sử công cụ PDF theo `user_id`, không phải kho tệp cá nhân hoàn chỉnh và sai kiến trúc lưu trữ.)* |
| **LIB-007** *(Tổ chức tệp cá nhân)* | `MISSING` | Chưa có bảng `folders` cho thư mục rỗng, chống ghi đè trùng tên cá nhân, kiểm tra vòng lặp cây thư mục. |
| **LIB-008** *(Hạn mức Quota)* | `MISSING` | Chưa có bảng `storage_quotas`, giữ chỗ `reserved_bytes` nguyên tử (`FOR UPDATE`), cấu hình hạn mức 10 GiB & ngoại lệ. |
| **LIB-009** *(Thùng rác 30 ngày)* | `MISSING` | Chưa có trạng thái `TRASH`, `deleted_at`, `purge_after` và API `/api/me/trash` khôi phục/xóa vĩnh viễn. |
| **LIB-010** *(Tệp tạm 7 ngày & dọn)* | `MISSING` | Chưa có trạng thái `TEMPORARY`, `expires_at` và luồng `preview` → `confirm` kèm token phiên bản. |
| **LIB-011** *(Lưu từ DOC/SIGN/INV)* | `MISSING` (`CONFLICT` ở local) | `PdfWorkspace.tsx` local đang **tự động upload** thay vì cho người dùng chủ động chọn lưu (opt-in) và chọn chế độ lâu dài/tạm. `DOC` và `INV` chưa nối lưu vào *Tệp của tôi*. |
| **LIB-012** *(Công bố ra kho chung)* | `MISSING` | Chưa có bảng `publication_requests`, quy trình gửi duyệt và copy bản sao độc lập. |
| **LIB-013** *(Bàn giao khi nghỉ việc)* | `MISSING` | Chưa có bảng `transfer_requests`/`transfer_items`, xem trước, chuyển quyền `owner_id` và xử lý lỗi từng phần. |
| **AI-002** *(Trò chuyện riêng AI)* | `MISSING` | Chưa có bảng hội thoại, đếm lượt ngày, SSE streaming reader ở frontend (`httpClient.ts` mới hỗ trợ JSON). |
| **AI-003** *(RAG có căn cứ & quyền)* | `MISSING` | Chưa có bảng `ai_source`/`ai_chunk`/`ai_citation`/`ai_conversation_sources`, chưa có pipeline tách đoạn/tìm kiếm kết hợp (từ khóa + `pg_trgm` + vector sau benchmark), cơ chế kiểm tra quyền nguồn và citation verifier. *(Ghi chú: thiếu `pgvector` không phải nguyên nhân duy nhất; cần đo tìm kiếm từ khóa/`pg_trgm` trước theo `RAG-AccOffice.md`.)* |
