# AUTH · Xác thực và quản lý phiên

[Phạm vi](SRS-Overview.md) · Cả hai vai trò dùng /login và /account. Quản trị viên cấp tài khoản. Không có đăng ký công khai.

| Mã | API và dữ liệu | Điều kiện nghiệm thu |
|---|---|---|
| AUTH-001 | POST /auth/login với username, password. GET /auth/me trả id, username, fullName, role | Username hoặc email, bỏ khoảng trắng hai đầu, không phân biệt hoa thường. Đúng và đang hoạt động trả accessToken và user. Sai trả 401 chung. Tài khoản khóa với mật khẩu đúng trả 403 |
| AUTH-003 | Kiểm tra ở /auth/login | Trong 15 phút, sau 5 lần sai cho một tài khoản hoặc 8 lần sai từ IP, chặn yêu cầu kế tiếp với 429 và thời gian chờ. Không khóa toàn hệ thống |
| AUTH-004 | POST /auth/logout hoặc /auth/logout?all=true | Thu hồi phiên hiện tại hoặc mọi phiên của chính mình, về trang đăng nhập. API kế tiếp từ phiên đã thu hồi trả 401 |
| AUTH-005 | POST /auth/change-password với oldPassword, newPassword | Kiểm tra xác nhận trên giao diện. Sai mật khẩu cũ, mật khẩu mới yếu hoặc trùng cũ đều bị từ chối. Thành công yêu cầu đăng nhập lại trên mọi thiết bị |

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
- JWT mặc định 12 giờ. Chọn lưu trong sessionStorage của tab để phù hợp API Bearer đang có. Đóng tab không tương đương thu hồi phiên phía máy chủ. JWT trước V3 cần đăng nhập lại.
- Tên và email của cùng tài khoản tính chung số lần sai. Dùng địa chỉ kết nối đến API. Nếu triển khai qua proxy cần cấu hình địa chỉ khách từ proxy tin cậy, tránh tính chung cả văn phòng.
- Đề xuất buộc đăng nhập lại cả phiên hiện tại sau khi đổi mật khẩu để đơn giản hóa xử lý trên máy dùng chung.
