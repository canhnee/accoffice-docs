# AccOffice · Hướng dẫn cho kế toán nội bộ

| Công việc | Hướng dẫn |
|---|---|
| Tính VAT, đơn giá, tra MST và cơ quan BHXH | [Thuế & MST](core/srs/SRS-TAX.md) |
| Lập phiếu, hợp đồng từ mẫu Word, đọc giấy tờ bằng OCR | [Biểu mẫu](core/srs/SRS-DOC.md) |
| Tìm mẫu hóa đơn và báo giá | [Hóa đơn](core/srs/SRS-INV.md) |
| Ghép, nén, chuyển đổi PDF hoặc in Word (.docx) | [Ký số & PDF](core/srs/SRS-SIGN.md) |
| Tìm biểu mẫu ngân hàng và hướng dẫn nội bộ | [Kho tài liệu](core/srs/SRS-LIB.md) |
| Lưu, khôi phục hoặc đề nghị công bố tệp | [Tệp của tôi](core/srs/SRS-LIB-Personal.md) |
| Hỏi theo tài liệu, đọc chứng từ, so sánh tệp, lọc MST và xuất Excel | [Trợ lý AI](core/srs/SRS-AI.md) |

[Phạm vi MVP và các chức năng chờ kết nối đối tác](core/requirements/MVP-Scope.md)

[Đăng nhập và đổi mật khẩu](core/srs/SRS-AUTH.md) · [Tìm nhanh công cụ](core/srs/SRS-DASH.md) · [Quản trị](core/srs/SRS-ADM.md) · [Tổng quan đặc tả](core/srs/SRS-Overview.md)

## Kiểm tra nghiệp vụ

- [Các tình huống kiểm tra chính](core/testing/Acceptance.md)
- [Kho cá nhân và bàn giao](core/testing/Acceptance-Personal.md)
- [OCR, trò chuyện và tra cứu theo quyền](core/testing/Acceptance-AI.md)

## Chạy local

<details>
<summary>Hướng dẫn dành cho người cài đặt và kiểm thử</summary>

Cần Docker Desktop, JDK 17, Maven và Node.js kèm npm. Chạy từ thư mục `acc-office`.

[Compose](docker-compose.yaml) chạy PostgreSQL 16 có pgvector và MinIO. Dịch vụ embedding dùng profile tùy chọn `ai`. Backend và frontend chạy trên máy. Nếu nâng cấp dữ liệu cũ, xem [hướng dẫn migration](core/architecture/Migration-Strategy.md).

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

- `Initialize-Local.ps1` tạo `docs/.env`, cấu hình backend và bật đăng nhập nhanh cho frontend. `DEV_LOGIN_ENABLED=true` khôi phục tài khoản Admin khi khởi động. Chỉ dùng cho dev.
- Cấu hình AI bằng các biến `AI_*` trong `docs/.env`. Xem `.env.example` và giữ khóa thật ngoài Git.
- Bỏ `-KeepInfrastructure` để dừng cả PostgreSQL và MinIO.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Stop-Local.ps1 -KeepInfrastructure
```

Nếu muốn chạy riêng để debug, khởi tạo cấu hình và bật hạ tầng trước.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Initialize-Local.ps1
docker compose -f docs/docker-compose.yaml up -d --wait
```

Chạy `mvn.cmd spring-boot:run` trong `source/accoffice-backend` và `npm.cmd run dev` trong `source/accoffice-frontend`. Chạy `npm.cmd ci` trước nếu chưa cài thư viện.

Đổi thông tin đăng nhập trong `.env` không cập nhật tài khoản PostgreSQL trên volume đã khởi tạo.

</details>

## Tài liệu kỹ thuật và lưu trữ

[Kiến trúc](core/architecture/README.md) · [Triển khai](core/deployment/CICD-Deployment-Playbook.md) · [Đánh giá kỹ thuật](core/review/README.md) · [Nghiên cứu RAG](core/research/RAG-AccOffice.md) · [Tài liệu cũ](archive/README.md)

Ghi chú riêng trong `archive/private-notes` không đưa lên Git.
