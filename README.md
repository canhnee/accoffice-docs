# AccOffice

| Khu vực | Nội dung |
|---|---|
| [core/requirements](core/requirements/MVP-Scope.md) | Phạm vi và danh mục 38 chức năng MVP |
| [Tệp của tôi](core/srs/SRS-LIB-Personal.md) | Mở rộng LIB ngoài MVP, gồm phân quyền, sơ đồ MinIO và [kịch bản kiểm thử](core/testing/Acceptance-Personal.md) |
| [Trợ lý AI](core/srs/SRS-AI.md) | Đề xuất ngoài MVP, gồm [nghiên cứu RAG](core/research/RAG-AccOffice.md) và [kịch bản thử](core/testing/Acceptance-AI.md) |
| [core/srs](core/srs/SRS-Overview.md) | Đặc tả nghiệp vụ, sơ đồ và điều kiện nghiệm thu của đủ 8 module, 38 chức năng |
| [core/architecture](core/architecture/README.md) | Kiến trúc hệ thống Modular Monolith, lưu trữ dùng chung, DB, API, phân quyền và sẵn sàng AI RAG |
| [core/review](core/review/README.md) | Kết quả Architecture Review, Gap Analysis 48 chức năng, nợ kỹ thuật và lộ trình refactor |
| [core/testing](core/testing/Acceptance.md) | Tiêu chí nghiệm thu và kịch bản kiểm tra |
| [archive](archive/README.md) | Khảo sát, sơ đồ và đề xuất cũ |
| [scripts](scripts/Start-Local.ps1) | Khởi tạo, bật và dừng môi trường local |

## Chạy local

### Cấu hình AI Core (tùy chọn)

Backend đọc các biến `AI_*` trong `.env`; xem danh sách trống/mặc định trong `.env.example`. Không commit `.env` hoặc khóa thật. Có thể chạy AccOffice khi chưa đặt `AI_API_KEY`; các route AI sẽ báo chưa cấu hình và các module khác vẫn hoạt động. Chỉ thử AI sau khi đã chọn Gateway được tổ chức cho phép, xác minh xử lý dữ liệu và kiểm tra model OCR/chat/embedding/streaming riêng.

Compose dùng PostgreSQL 16 Alpine được build thêm pgvector 0.8.7; chỉ thay image khi người vận hành chủ động build và recreate service. Tên project `accouting-office`, named volumes hiện có và service MinIO được giữ nguyên. Migration `V13` bật extension và backfill vector từ JSONB; xem yêu cầu backup, nâng cấp và rollback trong [Migration-Strategy](core/architecture/Migration-Strategy.md).

Docker Compose tại [docker-compose.yaml](docker-compose.yaml) có tên accouting-office, chạy PostgreSQL và MinIO. Backend Java và frontend React chạy trên máy. Cần Docker Desktop, JDK 17, Maven và Node.js cùng npm.

Từ thư mục acc-office, chạy lệnh sau để build và mở cả ứng dụng.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Start-Local.ps1
```

| Thành phần | Địa chỉ hoặc tài khoản dev |
|---|---|
| Giao diện | http://localhost:5173 |
| AccOffice admin | admin / admin123 |
| Backend và Swagger | http://127.0.0.1:8080/swagger-ui/index.html |
| PostgreSQL | 127.0.0.1:5432, database accoffice, root / admin123 |
| MinIO API | http://127.0.0.1:9000 |
| MinIO Console | http://127.0.0.1:9001, root / admin123 |

Trang đăng nhập có nút **Đăng nhập nhanh tài khoản dev** dùng admin/admin123 qua API đăng nhập thông thường. DEV_LOGIN_ENABLED=true khôi phục tài khoản admin đã cấu hình khi backend khởi động, bao gồm mật khẩu, trạng thái hoạt động và quyền ADMIN. Nếu đã đúng cấu hình, backend giữ nguyên phiên hiện có. Đây là cấu hình dev được duy trì để test lâu dài.

Initialize-Local.ps1 giữ các tài khoản dễ nhớ trong .env.example và chỉ tạo khóa JWT ngẫu nhiên. File docs/.env là cấu hình local chung, được sao chép sang backend/.env. Frontend dùng .env.local với VITE_DEV_QUICK_LOGIN=true. Các file này và thư mục .local được Git bỏ qua.

Dừng ứng dụng cùng container bằng Stop-Local.ps1. Thêm -KeepInfrastructure để giữ PostgreSQL và MinIO.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Stop-Local.ps1 -KeepInfrastructure
```

Nếu muốn chạy riêng để debug, khởi tạo cấu hình và bật hạ tầng trước.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Initialize-Local.ps1
docker compose -f docs/docker-compose.yaml up -d --wait
```

Sau đó chạy mvn.cmd spring-boot:run ở source/accoffice-backend và npm.cmd run dev ở source/accoffice-frontend. Dùng npm.cmd ci nếu chưa có thư viện frontend. Backend đọc .env tại working directory. Vite chuyển /api đến 127.0.0.1:8080.

Compose giữ dữ liệu trong hai named volume accouting-office_postgres_data và accouting-office_minio_data. Đổi POSTGRES_USER hoặc POSTGRES_PASSWORD trong .env không tự cập nhật user ở volume PostgreSQL đã khởi tạo. Trên máy hiện tại, role root đã được bổ sung vào volume cũ để dùng root/admin123 mà vẫn giữ dữ liệu và quyền sở hữu cũ.

## Tài liệu và Git

Bắt đầu từ [phạm vi MVP](core/requirements/MVP-Scope.md). Ghi chú riêng và báo cáo ngày trong archive được Git bỏ qua.

- **Trạng thái tạm hoãn tích hợp đối tác:** Trong 38 chức năng MVP, 5 mã `SIGN-001`, `SIGN-002` (ký số USB Token / Remote CA) và `INV-001`, `INV-002`, `INV-003` (kết nối API MS-Invoice) tạm giữ ở trạng thái chờ đến khi chốt nhà cung cấp, tài liệu API/sandbox hoặc phương án thay thế (như đọc hàng loạt `.xml` hóa đơn chuẩn NĐ 123/TT 78).
- **Backlog ngoài MVP (để sau):** Scan ảnh/PDF giấy tờ (CCCD, ĐKKD) bằng OCR/Vision AI để điền phiếu Word; Chatbot AI RAG (`AI-002`, `AI-003`) triển khai sau khi hoàn tất các module nghiệp vụ.

Mỗi phần việc có nhánh và Merge Request vào main trên GitLab, remote origin. Sau khi merge, lấy main về bằng fast-forward và push cùng commit sang remote github. Kiểm tra hai remote trước khi đồng bộ.
