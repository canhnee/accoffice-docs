# DASH · Không gian làm việc

[Phạm vi](SRS-Overview.md) · Điều kiện đầu vào là phiên hợp lệ đã kiểm tra qua GET /auth/me.

| Mã | Thao tác | Kết quả cần đạt |
|---|---|---|
| DASH-001 | Vào / hoặc mở lại URL đã đánh dấu | Hiển thị tên người dùng và công cụ theo quyền. Chỉ ADMIN thấy mục quản trị. Khách về /login |
| DASH-002 | Ctrl+K hoặc Cmd+K, gõ tên có hoặc không dấu, dùng phím mũi tên và Enter | Mở đúng URL. Escape đóng tìm kiếm. Back và Forward hoạt động. Tìm trong các trang được phép |
| DASH-003 | Ghim, bỏ ghim hoặc mở công cụ | Ghim lên đầu, không lặp. Lịch sử xếp gần nhất trước và không lặp. Đổi tài khoản không lộ lịch sử người trước |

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

## Bố cục dự kiến

| Thanh bên | Vùng chính |
|---|---|
| AccOffice | Tìm nhanh · Tài khoản |
| Tổng quan | Lời chào và ngày làm việc |
| Các công cụ | Công cụ đã ghim, sau đó là các công cụ khác |
| Quản trị theo quyền | Truy cập gần đây |
| Đăng xuất | |

Trên điện thoại dùng menu thu gọn. Chọn lưu ghim và tối đa năm đường dẫn gần nhất trên trình duyệt theo ID người dùng. Chỉ lưu đường dẫn công cụ đã biết, không lưu truy vấn hay thông tin chứng từ. Chưa đồng bộ giữa thiết bị.
