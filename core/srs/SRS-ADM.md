# ADM · Quản trị người dùng và cấu hình dùng chung

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Admin vận hành AccOffice qua ba thẻ Người dùng, Nhật ký và Cấu hình tại /admin. Vai trò Kế toán dùng các công cụ nghiệp vụ, không được cấp tài khoản hoặc sửa các tham số dùng chung.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| ADM-001 | **Quản lý người dùng**<br>Admin cấp tài khoản cho nhân viên mới bằng tên đăng nhập, họ tên, email tùy chọn, mật khẩu ban đầu và vai trò Admin/Kế toán. Khi nhân viên đổi nhiệm vụ, Admin sửa hồ sơ hoặc quyền. Khi ngừng sử dụng, Admin khóa tài khoản và có thể mở lại sau. Khóa hoặc đổi quyền sẽ thu hồi phiên cũ. | Tài khoản mới đăng nhập được theo đúng vai trò. Tên/email trùng bị từ chối. Admin không tự khóa hoặc tự hạ quyền chính mình. Khóa tài khoản chặn đăng nhập, đổi quyền áp dụng ở phiên mới và có nhật ký. |
| ADM-003 | **Tra cứu nhật ký**<br>Admin xem ai đã thao tác gì và vào lúc nào để truy vết thay đổi. Có thể lọc theo tài khoản, hành động và khoảng ngày, mở chi tiết rồi chuyển trang kết quả. Ví dụ khi cấu hình hoặc tài khoản bị đổi, Admin tìm hoạt động tương ứng để xem người thực hiện và nội dung trước/sau. | Kết quả mới nhất trước, có người thực hiện, thời điểm giờ Việt Nam, hành động, IP và chi tiết. Các bộ lọc/phân trang trả đúng kết quả. UI chỉ cho đọc, không có thao tác sửa/xóa nhật ký hoặc hiển thị bí mật. |
| ADM-005 | **Cấu hình dùng chung**<br>Admin quản lý ba nhóm tham số. VAT mặc định là mức chọn sẵn khi mở công cụ tính, người dùng vẫn chọn lại cho công việc cụ thể. Bảng giá gồm tên gói dịch vụ và giá VND, dự kiến dùng trong VAT chênh và hợp đồng. Pháp nhân bên A gồm tên công ty, MST và địa chỉ của bên đứng tên hợp đồng. Admin thêm/sửa/xóa dòng rồi lưu để các công cụ liên quan dùng chung. | Dữ liệu hợp lệ lưu đủ và mở lại vẫn còn, dữ liệu sai từ chối cả lần lưu. Đổi VAT rồi mở trang Thuế nhận mức mặc định mới. Bảng giá/pháp nhân hiện mới lưu cấu hình, việc tự điền hợp đồng và tính VAT chênh sẽ nghiệm thu ở DOC/TAX. |

## Hiện trạng triển khai

Ba thẻ đã có API và giao diện. VAT mặc định đã nối với trang Thuế. Bảng giá và pháp nhân hiện lưu cấu hình, sẽ được nối vào TAX-003 và DOC-005.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

## Giải thích các nhóm cấu hình

- VAT mặc định là mức chọn sẵn khi mở công cụ VAT. Người dùng vẫn chọn lại cho phép tính đang làm.
- Bảng giá gói gồm tên gói dịch vụ và giá VND, dự kiến giúp chọn giá khi tính VAT chênh hoặc lập hợp đồng.
- Pháp nhân bên A là thông tin công ty đứng tên một bên trong hợp đồng, gồm tên, MST và địa chỉ.
- Hiện bảng giá và pháp nhân mới lưu dữ liệu. Cần engine TAX/DOC để tự điền vào phép tính hoặc hợp đồng.

## Ví dụ sử dụng

1. Admin tạo tài khoản quyền Kế toán cho nhân viên mới.
2. Nhân viên đăng nhập và dùng công cụ được phép.
3. Nhân viên đổi nhiệm vụ, Admin sửa quyền. Các phiên cũ bị thu hồi để quyền mới được áp dụng khi đăng nhập lại.
4. Nhân viên ngừng dùng hệ thống, Admin khóa tài khoản và có thể mở lại sau.
5. Khi cần truy vết, Admin vào Nhật ký để tìm thời gian, người thực hiện và nội dung thay đổi.

## Luồng sửa tài khoản

```mermaid
flowchart TD
    Request[Thay đổi tài khoản] --> Allowed{Là ADMIN?}
    Allowed -->|Không| Deny[403]
    Allowed -->|Có| Valid{Dữ liệu hợp lệ và giữ quyền bản thân?}
    Valid -->|Không| Error[400 hoặc 409]
    Valid -->|Có| Write[Lưu người dùng]
    Write --> Changed{Khóa hoặc đổi quyền?}
    Changed -->|Có| Revoke[Thu hồi phiên]
    Changed -->|Không| Audit[Ghi nhật ký]
    Revoke --> Audit
    Audit --> Done[Hoàn tất giao dịch và cập nhật danh sách]
```

## Các quy ước cần đối chiếu với kế toán

- Tên đăng nhập cố định, dài 3–80 ký tự ASCII gồm chữ, số, dấu chấm, gạch dưới và gạch ngang. Email không bắt buộc. Không xóa cứng người dùng.
- Giữ các mức VAT 0, 5, 8, 10 theo công cụ hiện có. Cấu hình là giá trị gợi ý khi mở trang, không suy ra quy định thuế hay tự áp dụng theo ngày. Giữ trường thời hạn cũ nếu có.
- Giá gói là số nguyên VND không âm. Tên gói và mã số thuế pháp nhân không lặp. Cho phép để trống danh sách pháp nhân khi chưa có thông tin.
- Ghi thay đổi cấu hình và hồ sơ trước/sau, không ghi bí mật. Cấu hình dev dùng admin/admin123 và khôi phục tài khoản khi DEV_LOGIN_ENABLED=true. Khi tắt cờ dev, chỉ tạo quản trị đầu tiên từ biến môi trường nếu bảng users trống và áp dụng kiểm tra mật khẩu thông thường.


## Quản trị lưu trữ · Dự kiến sau MVP

Theo [Tệp của tôi](SRS-LIB-Personal.md), Admin xem dung lượng và điều chỉnh hạn mức (LIB-008), xét đề xuất công bố (LIB-012) và bàn giao (LIB-013). Màn hình tài khoản không hiển thị tên hay nội dung tệp riêng. Nhật ký ghi cả việc đổi hạn mức, hỗ trợ, phê duyệt và bàn giao.

~~~mermaid
flowchart TD
    A[Khóa tài khoản] --> B[Thu hồi phiên và dừng tải dở]
    B --> C{Có tệp cần bàn giao?}
    C -->|Không| D[Giữ theo chính sách]
    C -->|Có| E[Chọn người nhận và xem trước]
    E --> F{Đủ chỗ và đã xác nhận?}
    F -->|Không| G[Giữ quyền sở hữu cũ]
    F -->|Có| H[Chuyển từng tệp đã xác minh]
    H --> I[Ghi kết quả và mục cần thử lại]
~~~

Khóa tài khoản có hiệu lực ngay cả khi chưa có người nhận hoặc bàn giao lỗi. Quyền hỗ trợ phải có phạm vi và thời hạn riêng.

## Giao tiếp API

- ADM-001 dùng GET, POST /admin/users. POST nhận username, email tùy chọn, fullName, role, password. PUT /admin/users/{id} nhận fullName, email, role, active.
- ADM-003 dùng GET /admin/activity với page từ 0, size 1–100, userId, action, from, to tùy chọn.
- ADM-005 dùng GET, PUT /admin/settings với vatRate, packages gồm label và price, legalEntities gồm name, taxCode và address. GET /settings/vat trả số cho hai vai trò.

Các đường dẫn trên bắt đầu bằng /api. Phản hồi danh sách nhật ký có items, page, size, totalElements và totalPages. Lọc ngày dùng UTC+7 và gồm cả ngày đầu/cuối. GET /api/settings/vat cho người có phiên đọc mức mặc định, các API /api/admin yêu cầu ADMIN.
