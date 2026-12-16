# Phạm vi AccOffice MVP

Bản hiện hành ngày 16/12/2026 gồm **38 chức năng trong 8 module**, phục vụ kế toán nội bộ. [Danh mục chức năng](Feature-Catalog.csv) giữ mã để đối chiếu với [SRS](../srs/SRS-Overview.md) và [tiêu chí nghiệm thu](../testing/Acceptance.md).

| Nhóm | Số chức năng | Mã giữ lại | Phạm vi |
|---|---:|---|---|
| AUTH | 4 | AUTH-001, AUTH-003, AUTH-004, AUTH-005 | Đăng nhập, hạn chế nhập sai, đăng xuất và đổi mật khẩu |
| DASH | 3 | DASH-001 đến DASH-003 | Trang chủ, điều hướng và tìm nhanh, ghim và lịch sử công cụ |
| DOC | 6 | DOC-001 đến DOC-006 | Mẫu Word, nhận diện vị trí điền, nhập tay hoặc tra MST, hợp đồng bảng giá, xuất và in |
| INV | 4 | INV-001 đến INV-004 | Tra TK01-MS, tạo mẫu, tải hóa đơn PDF/XML và thư viện mẫu, báo giá |
| TAX | 6 | TAX-001 đến TAX-006 | Tính VAT, đơn giá, VAT chênh và TNDN, tra MST, BHXH và nhập CSV |
| SIGN | 7 | SIGN-001 đến SIGN-007 | Ký số từ xa, ký trên phiếu và năm công cụ xử lý PDF |
| LIB | 5 | LIB-001 đến LIB-005 | Kho MinIO, tệp lớn và thư mục, biểu mẫu ngân hàng, tài liệu nội bộ và bài viết |
| ADM | 3 | ADM-001, ADM-003, ADM-005 | Quản lý Admin/User, nhật ký và cấu hình tham số |
| Tổng | **38** | | |

Ngoài MVP có 26 chức năng trong bản khảo sát ban đầu.

| Nhóm | Số chức năng | Cách xử lý |
|---|---:|---|
| CRM-001 đến CRM-006 | 6 | Bỏ quản lý danh bạ khách hàng và hồ sơ 360° |
| SVC-001 đến SVC-004 | 4 | Bỏ theo dõi dịch vụ, gia hạn và chăm sóc khách hàng |
| AR-001 đến AR-007 | 7 | Bỏ công nợ, tuổi nợ và xuất MISA |
| AUTH-002, AUTH-006, AUTH-007 | 3 | Bỏ 2FA và bộ yêu cầu bảo mật nâng cao riêng. Vẫn kiểm tra quyền Admin/User ở API |
| AI-001 đến AI-003 | 3 | Hoãn OCR, Chat và RAG |
| DOC-007, ADM-002, ADM-004 | 3 | Bỏ lịch sử phiếu theo khách hàng, phê duyệt đa cấp và báo cáo quản trị |

Kiến trúc đang triển khai dùng **React 19, TypeScript, Vite, Java 17, Spring Boot 3, PostgreSQL 16 và MinIO**. [Compose và cách chạy local](../../README.md#chạy-local) áp dụng cho mã nguồn hiện tại.

[Đề xuất Core ban đầu](../../archive/research/AccOffice_Core_KeToan_Va_Kien_Truc.md) ghi nhận việc thu gọn từ 64 xuống 38 chức năng. Phần NestJS/Fastify và lộ trình 4–5 tuần trong bản đó là đề xuất trước khi khởi tạo source. Khi xem lại bối cảnh, tra [khu lưu trữ](../../archive/README.md).
