# DASH · Không gian làm việc và tìm công cụ

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Người đã đăng nhập dùng Tổng quan để chọn công cụ, tìm nhanh trang cần mở và quay lại công việc gần đây. Admin và Kế toán sử dụng chung theo quyền của từng tài khoản.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| DASH-001 | **Trang chủ theo quyền**<br>Người đã đăng nhập mở Tổng quan để nhận biết tài khoản đang dùng và chọn nhóm công cụ kế toán. Admin có thêm khu vực Quản trị. Người chưa đăng nhập được đưa đến màn hình đăng nhập, người thiếu quyền không mở được trang quản trị bằng đường dẫn trực tiếp. | Hai vai trò thấy các công cụ đúng quyền, tên tài khoản hiển thị đúng. Các trang chỉ có khung phải thể hiện phần chưa tích hợp. Trang chủ không đưa số liệu CRM hoặc công nợ đã nằm ngoài MVP. |
| DASH-002 | **Điều hướng và tìm nhanh**<br>Người dùng chuyển công cụ bằng thanh điều hướng hoặc mở tìm kiếm bằng Ctrl+K/Cmd+K. Nhập tên có hoặc không dấu, dùng phím mũi tên và Enter để mở công cụ, Escape để đóng. Mỗi trang có URL riêng để đánh dấu và dùng Back/Forward. Giao diện hiện tại còn có các tab công việc để chuyển giữa trang đã mở. | Tìm và mở đúng công cụ được phép. Không có kết quả Quản trị với USER. Truy cập URL trực tiếp vẫn kiểm tra quyền, Back/Forward và các thao tác bàn phím phải dùng được. |
| DASH-003 | **Ghim và lịch sử công cụ**<br>Người dùng ghim công cụ thường dùng để mở nhanh từ Tổng quan và xem những công cụ vừa truy cập. Bỏ ghim đưa công cụ về danh sách chung. Mỗi tài khoản có danh sách riêng trên trình duyệt đang dùng, lịch sử giữ tối đa năm công cụ gần nhất. | Ghim còn sau khi tải lại, mở nhiều lần không tạo mục trùng, lịch sử mới nhất ở đầu. Đổi người dùng không hiện danh sách của tài khoản trước. Chưa có đồng bộ danh sách giữa thiết bị. |

## Hiện trạng triển khai

Đã có Tổng quan, thanh điều hướng, các tab công việc, tìm nhanh và ghim/lịch sử. Các trang chưa tích hợp nghiệp vụ vẫn là điểm mở công cụ để triển khai tiếp.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

## Luồng điều hướng

```mermaid
flowchart TD
    Open[Mở đường dẫn] --> Session{Phiên hợp lệ?}
    Session -->|Không| Login[Đăng nhập]
    Session -->|Có| Role{Được phép?}
    Role -->|Không| Home[Trang chủ]
    Role -->|Có| Page[Mở trang]
    Page --> Tool{Là công cụ?}
    Tool -->|Có| Recent[Cập nhật lịch sử]
    Home --> Select[Chọn trực tiếp hoặc tìm nhanh]
    Select --> Role
```

## Điều hướng Tệp của tôi · Dự kiến sau MVP

Cả hai vai trò mở [Tệp của tôi](SRS-LIB-Personal.md) từ Kho tài liệu hoặc tìm nhanh. Tìm nhanh chỉ gợi ý tên công cụ. Khi chuyển tab giữ thư mục, bộ lọc và vị trí đang xem trong phiên. Đổi tài khoản hoặc hết phiên phải xóa trạng thái riêng, gồm bản xem trước và đường dẫn tạm. Khi mở lại liên kết, kiểm tra quyền hiện tại.

## Bố cục và dữ liệu

Giao diện hiện có thanh điều hướng ngang, tab công việc và các nhóm công cụ trong Tổng quan. Điện thoại dùng menu thu gọn. Ghim và tối đa năm công cụ gần nhất được lưu trên trình duyệt theo ID tài khoản, chỉ lưu các đường dẫn công cụ đã biết. Chưa đồng bộ giữa thiết bị. Hồ sơ phiên lấy từ GET /api/auth/me.
