# Phạm vi AccOffice MVP

[Danh mục gốc của MVP](Feature-Catalog.csv) gồm **38 mã trong 8 nhóm**. Bảng dưới đây mô tả phạm vi đã chốt, kể cả các mã chờ tích hợp. Xem [đặc tả theo nghiệp vụ](../srs/SRS-Overview.md) và [tình huống kiểm tra](../testing/Acceptance.md).

| Nhóm | Số chức năng | Mã giữ lại | Phạm vi và giới hạn |
|---|---:|---|---|
| AUTH | 4 | AUTH-001, AUTH-003, AUTH-004, AUTH-005 | Đăng nhập, hạn chế nhập sai, đăng xuất và đổi mật khẩu |
| DASH | 3 | DASH-001 đến DASH-003 | Trang chủ, điều hướng và tìm nhanh, ghim và lịch sử công cụ |
| DOC | 6 | DOC-001 đến DOC-006 | Mẫu Word, nhận diện vị trí điền, nhập tay hoặc tra MST, hợp đồng bảng giá, xuất và in |
| INV | 4 | INV-001 đến INV-004 | Đã có album mẫu và báo giá. Tra TK01-MS, tạo mẫu và tải PDF/XML hàng loạt chờ kết nối đối tác |
| TAX | 6 | TAX-001 đến TAX-006 | Tính VAT, đơn giá, VAT chênh và TNDN, tra MST, BHXH và nhập CSV |
| SIGN | 7 | SIGN-001 đến SIGN-007 | Có năm công cụ PDF. Word sang PDF chỉ nhận trực tiếp .docx. Hai cách ký số chờ tích hợp |
| LIB | 5 | LIB-001 đến LIB-005 | Kho MinIO, tệp lớn và thư mục, biểu mẫu ngân hàng, tài liệu nội bộ và bài viết |
| ADM | 3 | ADM-001, ADM-003, ADM-005 | Quản lý Admin/User, nhật ký và cấu hình tham số |
| Tổng | **38** | | |

## Phần mở rộng ngoài 38 mã

| Nhóm | Đặc tả | Tình trạng |
|---|---|---|
| [LIB-006 đến LIB-013](../srs/SRS-LIB-Personal.md) | Kho cá nhân, hạn mức lưu trữ, thùng rác, lưu nháp, công bố và bàn giao | Có luồng xử lý trên ứng dụng. Kiểm tra quyền và hạn mức trước khi bàn giao. |
| [AI-001 đến AI-003](../srs/SRS-AI.md) | Đọc giấy tờ để điền mẫu, hỏi đáp và tra cứu theo quyền | Đã có đến đợt 14 trên main. [Đợt 15–19](../srs/SRS-AI-Next.md) là đề xuất. |

Hai nhóm này được theo dõi riêng. Các mã quản lý khách hàng, gia hạn, công nợ, xuất MISA, lịch sử theo khách hàng, phê duyệt đa cấp, báo cáo quản trị và mở rộng xác thực trong [khảo sát ban đầu](../../archive/research/AccOffice_Feature_Catalog.csv) không thuộc phạm vi MVP.

## Tài liệu đối chiếu

[Hướng dẫn chạy local](../../README.md#chạy-local) · [Kiến trúc](../architecture/README.md)

[Đề xuất Core ban đầu](../../archive/research/AccOffice_Core_KeToan_Va_Kien_Truc.md) ghi nhận việc thu gọn từ 64 xuống 38 chức năng. Phần NestJS/Fastify và lộ trình 4–5 tuần trong bản đó là đề xuất trước khi khởi tạo source. Khi xem lại bối cảnh, tra [khu lưu trữ](../../archive/README.md).
