# ADM · Quản trị nội bộ

[Phạm vi](SRS-Overview.md) · ADMIN truy cập /admin. Bố cục gồm ba thẻ Người dùng, Nhật ký và Cấu hình. USER chỉ đọc thuế suất mặc định tại màn hình thuế.

| Mã | Hợp đồng API | Điều kiện nghiệm thu |
|---|---|---|
| ADM-001 | GET, POST /admin/users. POST nhận username, email tùy chọn, fullName, role, password. PUT /admin/users/{id} nhận fullName, email, role, active | Tên và email duy nhất. Tạo mới mặc định hoạt động. Không tự khóa hoặc tự hạ quyền. Đổi quyền hay khóa phải thu hồi các phiên cũ. Không trả hash |
| ADM-003 | GET /admin/activity với page từ 0, size 1–100, userId, action, from, to tùy chọn | Trả items, page, size, totalElements, totalPages. Mới nhất trước. Lọc ngày theo giờ Việt Nam gồm cả hai đầu. Chỉ đọc, có người thực hiện, thời điểm, IP, hành động và chi tiết |
| ADM-005 | GET, PUT /admin/settings với vatRate, packages gồm label và price, legalEntities gồm name, taxCode và address. GET /settings/vat trả số cho hai vai trò | Lưu nguyên bộ hoặc từ chối toàn bộ. Mở lại trang thuế nhận mặc định mới. Bảng giá và pháp nhân lưu để dùng cho DOC, TAX sau này |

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
