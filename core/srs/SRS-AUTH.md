# AUTH · Đăng nhập và tài khoản cá nhân

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Nhóm này giúp nhân viên vào AccOffice bằng đúng tài khoản, sử dụng công cụ theo quyền và kết thúc phiên khi rời máy. Admin cấp tài khoản tại ADM-001, cả Admin và Kế toán dùng các trang Đăng nhập và Tài khoản.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| AUTH-001 | **Đăng nhập**<br>Admin và Kế toán vào hệ thống bằng tên đăng nhập hoặc email và mật khẩu. Hệ thống kiểm tra thông tin, trạng thái tài khoản và cấp phiên để mở các công cụ đúng quyền. Trong môi trường dev, nút Đăng nhập nhanh gửi tài khoản admin đã cấu hình qua cùng luồng đăng nhập. | Đăng nhập bằng tên hoặc email trả đúng hồ sơ. Sai thông tin có lỗi dễ hiểu, tài khoản khóa không vào được. Nút dev hoạt động khi các ô nhập đang trống và không tạo nhiều yêu cầu khi đang chờ. |
| AUTH-003 | **Hạn chế nhập sai**<br>Hệ thống tạm dừng đăng nhập khi có nhiều lần sai để hạn chế dò mật khẩu. Ngưỡng hiện tại là 5 lần sai cho một tài khoản hoặc 8 lần sai từ một địa chỉ IP. Lần khóa đầu 5 phút, tái phạm tăng lên 10 rồi tối đa 15 phút. Màn hình cho biết thời gian chờ còn lại. Đăng nhập đúng xóa lịch sử sai của tài khoản. | Trong thời gian khóa, yêu cầu tiếp theo bị từ chối và hiện thời gian chờ. Hết hạn có thể thử lại. Đúng mật khẩu xóa lịch sử sai của tài khoản. Tài khoản khác ở IP khác vẫn sử dụng được. |
| AUTH-004 | **Đăng xuất**<br>Admin và Kế toán kết thúc phiên đang dùng khi rời máy. Lựa chọn Đăng xuất mọi thiết bị thu hồi tất cả phiên của chính tài khoản đó, hữu ích khi đã đăng nhập ở nhiều máy. Sau thao tác, giao diện trở về trang đăng nhập. | Phiên bị thu hồi không gọi được API tiếp theo. Đăng xuất một phiên giữ các phiên khác. Đăng xuất mọi thiết bị làm mọi phiên cũ của tài khoản mất hiệu lực. |
| AUTH-005 | **Đổi mật khẩu**<br>Người dùng vào Tài khoản, nhập mật khẩu hiện tại, mật khẩu mới và xác nhận lại. Hệ thống kiểm tra mật khẩu cũ, độ phù hợp của mật khẩu mới và yêu cầu đăng nhập lại sau khi lưu. Trang có nút hiện/ẩn mật khẩu để kiểm tra khi nhập. | Mật khẩu cũ sai, xác nhận không khớp hoặc mật khẩu mới không hợp lệ phải được báo rõ. Đổi thành công thu hồi mọi phiên. Tài khoản dev sẽ được khôi phục theo cấu hình ở lần khởi động backend kế tiếp. |

## Hiện trạng triển khai

Các luồng đã có trên API/giao diện, đang chờ người dùng check. Nút đăng nhập nhanh dev gọi cùng API bằng tài khoản đã cấu hình.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

## Luồng đăng nhập

```mermaid
sequenceDiagram
    actor U as Nhân viên
    participant F as Trang đăng nhập
    participant A as AUTH
    participant P as PostgreSQL
    U->>F: Nhập định danh và mật khẩu
    F->>A: POST /auth/login
    A->>P: Kiểm tra tài khoản và số lần sai
    alt Vượt ngưỡng
        A-->>F: 429 và thời gian chờ
    else Sai thông tin
        A->>P: Lưu lần sai theo định danh và IP
        A-->>F: 401
    else Đúng nhưng bị khóa
        A-->>F: 403
    else Hợp lệ
        A->>P: Lưu phiên và ghi nhật ký
        A-->>F: JWT và hồ sơ
        F->>A: GET /auth/me
        A->>P: Kiểm tra phiên còn hiệu lực
        A-->>F: Hồ sơ và vai trò
        F-->>U: Mở trang được phép
    end
```

## Bố cục và quyết định triển khai

- Trang đăng nhập có tên hoặc email, mật khẩu, nút hiện mật khẩu, lỗi và nút gửi. Trang cá nhân có hồ sơ, ba ô mật khẩu và lựa chọn đăng xuất.
- Môi trường dev có nút đăng nhập nhanh bằng admin/admin123. VITE_DEV_QUICK_LOGIN=true bật nút. Backend DEV_LOGIN_ENABLED=true khôi phục tài khoản dev ở mỗi lần khởi động, chỉ thu hồi phiên khi cấu hình tài khoản thay đổi. Nút vẫn dùng POST /auth/login và các giới hạn đăng nhập hiện có.
- Dùng BCrypt. Mật khẩu mới có ít nhất 8 ký tự, có hoa, thường và số, tối đa 72 byte UTF-8. Không chuẩn hóa nội dung mật khẩu.
- JWT mặc định 2 ngày kèm refresh token xoay vòng 7 ngày (`V6`, khóa hàng `FOR UPDATE OF s` khi rotate). Trong khi chờ Product Owner duyệt cơ chế lưu lâu dài, giữ phạm vi lưu tại `sessionStorage` theo từng tab như `main` (ràng buộc request và refresh theo `sessionEpoch` + `jti` để tránh retry chéo phiên hoặc ghi đè token sau đăng xuất):
  - **Tab độc lập:** mở tab mới có thể đăng nhập tài khoản khác độc lập; đăng xuất tab này không ảnh hưởng tab độc lập khác.
  - **Tab nhân bản / cùng phiên:** dùng chung `sessionId` (`jti`) được phối hợp refresh qua Web Locks (`navigator.locks`) và phát sự kiện `REFRESHED` trên `BroadcastChannel` (không lưu token vào `localStorage`) để tránh mất phiên khi 2 tab clone cùng hết hạn; đồng thời đồng bộ sự kiện đăng xuất qua `BroadcastChannel`/`storage` để xóa ngay token, cache và dữ liệu hiển thị ở mọi tab cùng phiên. Mọi phản hồi JSON/Blob/ArrayBuffer đều kiểm tra lại `sessionEpoch` sau khi đọc xong body trước khi trả dữ liệu.
  - **Đóng rồi mở lại tab:** mất `sessionStorage` của tab và yêu cầu đăng nhập lại. Đóng tab không thu hồi phiên phía máy chủ (dùng Đăng xuất / Đăng xuất mọi thiết bị để thu hồi).
- Tên và email của cùng tài khoản tính chung số lần sai. Dùng địa chỉ kết nối đến API. Nếu triển khai qua proxy cần cấu hình địa chỉ khách từ proxy tin cậy, tránh tính chung cả văn phòng.
- Đổi mật khẩu thu hồi cả phiên hiện tại và yêu cầu đăng nhập lại.


## Giao tiếp API

- POST /api/auth/login nhận username và password, trả accessToken và user. GET /api/auth/me đọc hồ sơ phiên.
- POST /api/auth/logout thu hồi phiên hiện tại, thêm ?all=true để thu hồi mọi phiên của tài khoản.
- POST /api/auth/change-password nhận oldPassword và newPassword. Xác nhận mật khẩu được kiểm tra ở giao diện.
- Phản hồi lỗi dùng 400 cho dữ liệu sai, 401 cho sai thông tin/hết phiên, 403 cho tài khoản bị khóa với mật khẩu đúng và 429 khi còn thời gian khóa.
