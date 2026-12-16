# AccOffice

Docker Compose tại [compose.yaml](compose.yaml) chạy hạ tầng local cho project **accouting-office**. Backend Java và frontend React chạy trực tiếp trên Windows.

## Chạy local

Tại thư mục acc-office, khi Docker Desktop đang chạy, thực hiện lệnh sau.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Start-Local.ps1
```

Script tạo cấu hình lần đầu, bật PostgreSQL và MinIO, build backend, chạy Java và Vite dưới nền rồi kiểm tra các dịch vụ. Xem [hướng dẫn local](LOCAL-DEVELOPMENT.md) để chạy riêng từng thành phần.

| Thành phần | Địa chỉ |
|---|---|
| Giao diện | http://localhost:5173 |
| Backend | http://127.0.0.1:8080 |
| API docs | http://127.0.0.1:8080/swagger-ui/index.html |
| PostgreSQL | 127.0.0.1, cổng 5432, database accoffice |
| MinIO API | http://127.0.0.1:9000 |
| MinIO Console | http://127.0.0.1:9001 |

Tài khoản khởi tạo và mật khẩu local nằm ở [.local/access.md](.local/access.md) sau lần chạy đầu tiên. File này cùng .env và log được Git bỏ qua.

## Tài liệu chức năng

- [SRS tổng thể](accouting-core/02-SRS/SRS-Overview.md)
- [38 chức năng MVP](accouting-core/01-Requirements/Feature-Catalog.csv)
- [Tiêu chí nghiệm thu đợt 1](accouting-core/05-Testing/Acceptance.md)
- [Phạm vi Core kế toán](AccOffice_Core_KeToan_Va_Kien_Truc.md)
- [Đặc tả khảo sát mở rộng](overview-accouting-crm/AccOffice_Master_Specification.md)
- [Danh mục khảo sát 64 chức năng](overview-accouting-crm/AccOffice_Feature_Catalog.csv)

## Luồng Git

Mỗi phần việc có nhánh riêng và Merge Request vào main trên GitLab, remote origin. Sau khi merge, cập nhật main bằng fast-forward và push cùng commit lên remote github. Kiểm tra hai remote trước mỗi lần đồng bộ. Backend, frontend và docs là ba repo riêng nên mỗi repo có một Merge Request. Chỉ đồng bộ main đã merge từ GitLab. Không force-push khi hai remote phân kỳ.
