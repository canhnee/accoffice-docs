# AccOffice

Tài liệu được chia thành ba nhóm để dễ tìm.

| Khu vực | Nội dung |
|---|---|
| [core/requirements](core/requirements/MVP-Scope.md) | Phạm vi hiện hành và danh mục 38 chức năng MVP |
| [core/srs](core/srs/SRS-Overview.md) | Đặc tả tổng thể, luồng xử lý và ba module AUTH, DASH, ADM |
| [core/testing](core/testing/Acceptance.md) | Tiêu chí nghiệm thu và kịch bản kiểm tra trình duyệt |
| [archive](archive/README.md) | Khảo sát 64 chức năng, đề xuất kiến trúc và sơ đồ trước khi thu gọn MVP |
| [scripts](scripts/Start-Local.ps1) | Các script khởi tạo, bật và dừng môi trường local |

```text
docs/
  core/
    requirements/
    srs/
    testing/
  archive/
  scripts/
  compose.yaml
  LOCAL-DEVELOPMENT.md
  README.md
```

Đọc [phạm vi MVP](core/requirements/MVP-Scope.md) trước khi triển khai. Xem [hướng dẫn local](LOCAL-DEVELOPMENT.md) để chạy ứng dụng. Compose tại thư mục này có tên accouting-office và chạy PostgreSQL cùng MinIO, backend và frontend chạy trên máy.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File docs/scripts/Start-Local.ps1
```

File .env, thông tin đăng nhập và log trong .local được Git bỏ qua. Ghi chú riêng và báo cáo ngày nằm trong archive/private-notes và archive/reports trên máy, cũng được Git bỏ qua.

Mỗi phần việc có nhánh và Merge Request vào main trên GitLab, remote origin. Sau khi merge, lấy main về bằng fast-forward và push cùng commit sang remote github. Kiểm tra hai remote trước khi đồng bộ.
