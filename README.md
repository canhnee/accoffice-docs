# AccOffice · Hướng dẫn cho kế toán nội bộ

Chọn việc cần làm trong bảng dưới đây. Mỗi liên kết dẫn đến các bước thực hiện, dữ liệu cần chuẩn bị và cách kiểm tra kết quả.

| Tôi cần làm gì? | Mở ở đâu? | Kết quả cần kiểm tra |
|---|---|---|
| Tính VAT, tính đơn giá, tra mã số thuế hoặc cơ quan BHXH | [Thuế & MST](core/srs/SRS-TAX.md) | Đối chiếu số tiền, tên đơn vị, mã và nguồn tra cứu. |
| Lập phiếu hoặc hợp đồng từ mẫu Word | [Biểu mẫu](core/srs/SRS-DOC.md) | Chọn mẫu, nhập tay hoặc lấy dữ liệu từ MST hay giấy tờ. Soát thông tin trước khi lưu nháp, xuất DOCX hoặc in. |
| Tìm mẫu hóa đơn hoặc báo giá của nhà cung cấp | [Hóa đơn](core/srs/SRS-INV.md) | Xem đúng mẫu và báo giá đính kèm nếu có. |
| Ghép, nén, chuyển đổi PDF hoặc in Word | [Ký số & PDF](core/srs/SRS-SIGN.md) | Kiểm tra thứ tự trang và tệp đầu ra. |
| Tìm biểu mẫu ngân hàng hoặc hướng dẫn | [Kho tài liệu](core/srs/SRS-LIB.md) | Chọn đúng ngân hàng, thư mục và phiên bản cần dùng. |
| Lưu kết quả riêng, khôi phục tệp hoặc đề nghị chia sẻ | [Tệp của tôi](core/srs/SRS-LIB-Personal.md) | Bản nháp thuộc kho cá nhân. Kiểm tra phạm vi người xem trước khi đề nghị công bố. |
| Hỏi theo tài liệu, lọc danh sách MST hoặc xuất Excel | [Trợ lý AI](core/srs/SRS-AI.md) | Mở nguồn để kiểm tra và xác nhận số dòng trước khi xuất. |

**Các chức năng còn chờ kết nối đối tác** gồm ký số từ xa, ký trực tiếp trên phiếu, tra TK01-MS, khởi tạo mẫu hóa đơn và tải hóa đơn hàng loạt. Xem [phạm vi hiện hành](core/requirements/MVP-Scope.md) để phân biệt phần đã có và phần dự kiến.

[Đăng nhập và đổi mật khẩu](core/srs/SRS-AUTH.md) · [Tìm nhanh công cụ](core/srs/SRS-DASH.md) · [Quản trị](core/srs/SRS-ADM.md) · [Tổng quan đặc tả](core/srs/SRS-Overview.md)

## Kiểm tra nghiệp vụ

- [Các tình huống kiểm tra chính](core/testing/Acceptance.md)
- [Kho cá nhân và bàn giao](core/testing/Acceptance-Personal.md)
- [OCR, trò chuyện và tra cứu theo quyền](core/testing/Acceptance-AI.md)

## Chạy local

<details>
<summary>Hướng dẫn dành cho người cài đặt và kiểm thử</summary>

### Cấu hình AI Core (tùy chọn)

Backend đọc các biến `AI_*` trong `.env`; xem danh sách trống/mặc định trong `.env.example`. Không commit `.env` hoặc khóa thật. Có thể chạy AccOffice khi chưa đặt `AI_API_KEY`; các route AI sẽ báo chưa cấu hình và các module khác vẫn hoạt động. Chỉ thử AI sau khi đã chọn Gateway được tổ chức cho phép, xác minh xử lý dữ liệu và kiểm tra model OCR/chat/embedding/streaming riêng.

### Cài đặt và khởi chạy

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

</details>

## Tài liệu kỹ thuật và lưu trữ

[Kiến trúc](core/architecture/README.md) · [Triển khai](core/deployment/CICD-Deployment-Playbook.md) · [Đánh giá kỹ thuật](core/review/README.md) · [Nghiên cứu RAG](core/research/RAG-AccOffice.md) · [Tài liệu cũ](archive/README.md)

Ghi chú riêng trong `archive/private-notes` không đưa lên Git.

Mỗi phần việc có nhánh và Merge Request vào main trên GitLab, remote origin. Sau khi merge, lấy main về bằng fast-forward và push cùng commit sang remote github. Kiểm tra hai remote trước khi đồng bộ.
