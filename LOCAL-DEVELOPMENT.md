# Chạy AccOffice trên Windows

Cần Docker Desktop đang chạy, JDK 17, Maven và Node.js cùng npm. Bố cục các repo tại máy như sau.

```text
acc-office/
  docs/
    compose.yaml
    .env
    scripts/
    .local/
  source/
    accoffice-backend/
    accoffice-frontend/
```

Compose tên **accouting-office** gồm PostgreSQL 16 và MinIO. BE và FE chạy trên máy. Dùng dấu gạch ngang vì [tên project Compose](https://docs.docker.com/compose/how-tos/project-name/) chỉ chấp nhận chữ thường, số, gạch ngang và gạch dưới.

## Khởi động cả ứng dụng

Từ thư mục acc-office, chạy lệnh sau.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Start-Local.ps1
```

Script tạo docs/.env bằng mật khẩu ngẫu nhiên nếu chưa có, sao chép cấu hình đó sang backend/.env, rồi bật hạ tầng và chạy BE/FE ẩn. Tài khoản đầu tiên có tên admin và mật khẩu được ghi tại [thông tin local](.local/access.md). Mật khẩu khởi tạo chỉ áp dụng khi bảng users còn trống.

Mỗi lần chạy lại, script dùng cấu hình hiện có. Nếu BE hoặc FE do chính script quản lý vẫn đang chạy, script giữ tiến trình đó. Để áp dụng code mới, dừng rồi chạy lại. Nếu đã build backend, thêm -SkipBuild để bỏ bước build.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Stop-Local.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Start-Local.ps1 -SkipBuild
```

Stop-Local.ps1 dừng BE/FE đã khởi động qua script và dừng hai container. Các volume giữ dữ liệu. Thêm -KeepInfrastructure để chỉ dừng BE/FE.

## Chạy từng thành phần để debug

Khởi tạo file cấu hình và bật hạ tầng từ thư mục acc-office.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Initialize-Local.ps1
docker compose -f docs/compose.yaml up -d --wait
```

Nếu đã chạy Start-Local.ps1, dừng các tiến trình ứng dụng trước khi mở bản debug ở cùng cổng.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Stop-Local.ps1 -KeepInfrastructure
```

Mở terminal tại source/accoffice-backend và chạy Maven, hoặc chạy AccOfficeApplication trong IDE với working directory là thư mục backend. Spring Boot tự đọc file .env tại thư mục làm việc.

```powershell
mvn.cmd spring-boot:run
```

Mở terminal khác tại source/accoffice-frontend.

```powershell
npm.cmd ci
npm.cmd run dev
```

Trong chế độ debug này, Ctrl+C dừng tiến trình ở terminal tương ứng.

## Địa chỉ và cấu hình

| Thành phần | Giá trị mặc định |
|---|---|
| Giao diện | http://localhost:5173 |
| Backend | http://127.0.0.1:8080 |
| Kiểm tra BE | http://127.0.0.1:8080/actuator/health |
| Swagger | http://127.0.0.1:8080/swagger-ui/index.html |
| PostgreSQL | Host 127.0.0.1, port 5432, database accoffice |
| PostgreSQL user | accoffice |
| MinIO API | http://127.0.0.1:9000 |
| MinIO Console | http://127.0.0.1:9001 |
| Bucket | accoffice-files, backend tạo khi upload đầu tiên |

Mật khẩu DB, MinIO và JWT nằm trong docs/.env. Initialize-Local.ps1 sao chép file này sang backend/.env mỗi lần chạy. Chỉnh cấu hình chung tại docs/.env. Không commit .env, .env.local, .local hoặc thông tin đăng nhập.

Cổng công khai của PostgreSQL, MinIO chỉ bind 127.0.0.1. Dùng PostgreSQL để lưu dữ liệu ứng dụng, MinIO để lưu tệp. [MinIO do Chainguard đóng gói](https://images.chainguard.dev/directory/image/minio/overview) được cố định theo digest trong compose.yaml. Image gọn không có shell để chạy curl. Start-Local.ps1 kiểm tra trực tiếp /minio/health/ready từ máy Windows. MinIO local chạy UID 0 để ghi được named volume mới.

Nếu cần thay cổng PostgreSQL, sửa DB_PORT trong docs/.env rồi chạy lại script. Nếu đổi MINIO_API_PORT, cập nhật cả MINIO_ENDPOINT. Cổng frontend 5173 và backend 8080 được cấu hình cùng Vite proxy nên khi đổi cần điều chỉnh đồng bộ. Khi volume DB đã được tạo, đổi DB_PASSWORD trong .env không tự đổi mật khẩu của user PostgreSQL đã tồn tại.

## Nhật ký và dữ liệu

Xem backend.log, backend.err.log, frontend.log và frontend.err.log tại docs/.local. processes.json ghi ID các tiến trình để script dừng đúng ứng dụng của workspace.

```powershell
docker compose -f docs/compose.yaml ps
docker compose -f docs/compose.yaml logs --tail 50 postgres minio
```

Volume accouting-office_postgres_data và accouting-office_minio_data giữ dữ liệu sau khi dừng hoặc khởi động lại Docker. Lệnh docker compose down thông thường cũng giữ named volume. Chỉ xóa volume khi chủ động muốn bỏ dữ liệu local.

## Kiểm thử

[Acceptance.md](accouting-core/05-Testing/Acceptance.md) mô tả bài test backend và luồng giao diện. Dùng database tên kết thúc bằng _test khi chạy test tích hợp. Kịch bản browser_check.py tạo tài khoản và sửa cấu hình nên chỉ chạy với dữ liệu thử riêng.
