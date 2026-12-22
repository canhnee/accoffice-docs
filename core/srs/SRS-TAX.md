# TAX · Công cụ tính thuế và tra cứu

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Kế toán tính nhanh số tiền, tìm thông tin doanh nghiệp/cá nhân và mã cơ quan BHXH. Thuế suất được người dùng nhập/chọn hoặc lấy từ cấu hình. Các ví dụ số tiền trong tài liệu phục vụ kiểm tra phép tính.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| TAX-001 | **Tính VAT xuôi và ngược**<br>Kế toán nhập tiền trước thuế để tính VAT và tổng thanh toán, hoặc nhập tổng đã gồm VAT để tách phần trước thuế và VAT. Chọn thuế suất theo công việc, lần mở trang lấy mức mặc định từ cấu hình. Kết quả tiền hiển thị theo đồng nguyên và nêu rõ trường hợp chênh một đồng do làm tròn. | Ví dụ cộng VAT 8% cho 100.000 cho VAT 8.000 và tổng 108.000. Tách 108.000 ở 8% cho trước thuế 100.000. Kiểm tra thêm 0%, giá trị biên và trường hợp không tìm được nghiệm nguyên để cảnh báo. |
| TAX-002 | **Tính đơn giá từ tổng tiền**<br>Kế toán có tổng tiền đã gồm VAT và số lượng cần suy ra đơn giá để nhập vào chứng từ. Nhập tổng tiền, số lượng và thuế suất, hệ thống tính tiền trước thuế, VAT, đơn giá trước thuế và đơn giá đã gồm thuế. Đơn giá hiển thị bốn chữ số thập phân và cho sao chép. | Không chia cho số lượng bằng 0. Có ca số lượng thập phân. Khi nhân và làm tròn theo quy tắc đã đặc tả, đối chiếu được với tổng đầu vào hoặc giải thích chênh lệch. |
| TAX-003 | **Tính VAT chênh và TNDN gói dịch vụ**<br>Kế toán nhập giá thu khách, giá niêm yết hoặc chọn gói đã lưu trong ADM-005, số tiền xuất chênh và các mức thuế dùng cho phép tính. Công cụ tách các phần tiền, VAT và phần thuế chênh/TNDN để đối chiếu phương án thu. Đối chiếu với công thức và ví dụ kiểm tra bên dưới. | Hiển thị rõ từng đầu vào, khoản tính và tổng cộng. Thay thông số cập nhật kết quả nhất quán. Dùng bộ ví dụ do kế toán xác nhận trước khi nghiệm thu, không tự coi công thức hoặc mức thuế trong khảo sát là quy tắc đã chốt. |
| TAX-004 | **Tra cứu MST**<br>Kế toán chọn tra doanh nghiệp hoặc cá nhân, nhập mã số thuế và yêu cầu tra cứu. Hệ thống lấy thông tin từ nguồn tích hợp để hiển thị các trường nguồn có cung cấp, như tên và địa chỉ, rồi cho sao chép hoặc dùng điền biểu mẫu DOC-004. Người dùng cần biết trường nào thiếu hoặc dữ liệu tra cứu gặp lỗi. | MST sai định dạng được báo trước khi gửi. Không có kết quả, dịch vụ lỗi và dữ liệu thành công được phân biệt rõ. VietQR chỉ dùng cho doanh nghiệp. Nếu nguồn cá nhân chưa cấu hình, hướng dẫn mở cổng Cục Thuế. |
| TAX-005 | **Tra cơ quan BHXH theo địa bàn**<br>Kế toán chọn tỉnh/thành phố rồi xã/phường để tìm mã và tên cơ quan BHXH trong danh mục. Có thể tìm theo tên địa bàn, mã địa bàn hoặc mã cơ quan và sao chép kết quả. Danh mục được nhập/cập nhật bằng TAX-006. | Xã/phường phải thuộc tỉnh đã chọn. Kết quả khớp bộ dữ liệu đang dùng và nêu rõ trường hợp chưa có danh mục. Tìm có/không dấu và sao chép phải dùng được. |
| TAX-006 | **Nhập danh mục BHXH từ CSV**<br>Admin cập nhật danh mục địa bàn và cơ quan BHXH bằng tệp CSV. Hệ thống đọc cột tỉnh, xã/phường và mã/tên cơ quan, kiểm tra dữ liệu, cho xem kết quả nhập hoặc lỗi để Admin quyết định áp dụng. Sau cập nhật, công cụ TAX-005 tra trên danh mục mới. | Báo được dòng/cột sai, xử lý rõ bản ghi trùng và không làm hỏng danh mục khi tệp lỗi. Kiểm tra sáu cột theo mẫu bên dưới. Chỉ ghi sau khi xem trước và xác nhận đúng tệp, chế độ và phiên bản danh mục. |

## Hiện trạng triển khai

Kế toán dùng các công cụ tính tiền, tra MST và tra BHXH trong **Thuế & MST**. Admin nhập danh mục BHXH qua TAX-006. Khi không có kết quả, kiểm tra dữ liệu nguồn trước khi kết luận.

## Luồng nghiệp vụ

```mermaid
flowchart TD
    Choice[Chọn công cụ] --> Type{Tính tiền hay tra cứu?}
    Type -->|Tính tiền| Input[Nhập số tiền, số lượng hoặc thông số gói]
    Input --> Validate[Kiểm tra đầu vào]
    Validate --> Result[Hiện từng khoản và kết quả]
    Type -->|Tra cứu| Query[Nhập MST hoặc chọn địa bàn]
    Query --> Source[Nguồn API hoặc danh mục BHXH]
    Source --> Found{Có dữ liệu?}
    Found -->|Có| Copy[Xem và sao chép kết quả]
    Found -->|Không hoặc lỗi| Error[Thông báo để thử lại hoặc nhập tay]
```

## Quy tắc tính đơn giá (TAX-002)

Mở Tổng quan → Tính đơn giá & làm tròn hoặc vào `/tax?tool=unit`. Thuế suất ban đầu lấy từ ADM-005. Kế toán có thể chọn lại 0%, 5%, 8% hoặc 10% cho phép tính hiện tại.

1. Nhập tổng đã gồm VAT bằng chữ số liền nhau, từ 0 đến 9.007.199.254.740.991 đồng. Số lượng phải dương, tối đa 64 ký tự, dùng dấu phẩy hoặc dấu chấm cho phần lẻ. Khi nhập sai, ẩn kết quả và nút sao chép.
2. Lấy tổng chia cho (1 + thuế suất/100), làm tròn đến đồng để được tiền trước thuế. VAT bằng tổng trừ tiền trước thuế. Nếu tính VAT từ tiền trước thuế đã làm tròn cho số khác, hiển thị mức lệch.
3. Chia riêng tiền trước thuế và tổng đã gồm VAT cho số lượng. Làm tròn mỗi đơn giá đến 4 chữ số thập phân. Khi đúng nửa đơn vị thì làm tròn lên ở tất cả các bước.
4. Nhân từng đơn giá đã làm tròn với số lượng, làm tròn đến đồng rồi trừ số tiền tương ứng ban đầu. Nếu lệch, hiển thị số chênh có dấu bên cạnh đơn giá. Giữ nguyên tổng gốc.
5. Nút sao chép lấy chuỗi số theo định dạng Việt Nam, giữ đủ 4 số lẻ cho đơn giá và bỏ ký hiệu đồng.

Xem [ca nghiệm thu](../testing/Acceptance.md#thuế-và-đơn-giá). Với TAX-002, trình duyệt chỉ cần đọc cấu hình VAT. Dữ liệu nhập vào phép tính không gửi lên máy chủ.

## TAX-003 · Công thức đối soát VAT chênh và TNDN theo gói

Kế toán chọn bảng giá ADM-005 hoặc nhập tay. Giá thu khách, giá niêm yết và tiền xuất chênh đều đã gồm VAT.

- Tiền xuất chênh mặc định bằng phần dương của giá thu khách trừ giá niêm yết; khi nhập tay, số này giữ nguyên cho tới khi chọn dùng lại chênh lệch tự động.
- Giá thu chưa VAT bằng giá thu chia cho `(1 + VAT/100)`, làm tròn đến đồng.
- Tổng VAT tính trên tiền xuất chênh: `round(Tiền_xuất_chênh × VAT / (100 + VAT))`.
- Thuế chênh lệch (TNDN) tính trên phần tiền xuất chênh vượt giá niêm yết sau khi tách VAT: `round(max(0, Tiền_xuất_chênh - Giá_niêm_yết) × TNDN / (100 + VAT))`.
- Tổng thuế bằng Tổng VAT cộng Thuế chênh lệch (TNDN). Tổng thu bằng Giá thu chưa VAT cộng Tổng thuế.
- Các phép tính làm tròn nửa đồng lên. Giao diện nhận số tiền nguyên không âm tối đa 12 chữ số, VAT 0/5/8/10% và TNDN 10/13/18/20%.

## TAX-004 · Nguồn tra cứu

- Doanh nghiệp dùng 10 chữ số hoặc 10 chữ số kèm dấu gạch ngang và 3 chữ số. Khi bấm Tra cứu, backend gửi mã đến VietQR, kiểm tra mã trả về, hiển thị tên, địa chỉ, trạng thái và ghi chú độ trễ nếu có. Phân biệt nguồn thiếu trường, không tìm thấy, quá tải và lỗi kết nối. Không tạo hồ sơ CRM.
- **Cá nhân** chọn Cá nhân (TNCN), nhập MST 10 số hoặc CCCD 12 số. Có thể bổ sung họ tên và địa chỉ. Kết quả tự động phụ thuộc dữ liệu đã lưu và nguồn cá nhân được cấu hình riêng. Nếu thiếu nguồn, sao chép mã và mở [cổng Cục Thuế](https://tracuunnt.gdt.gov.vn/tcnnt/mstcn.jsp) để tự nhập và xác nhận. Thiếu nguồn không có nghĩa là cá nhân chưa có MST. Không gửi mã cá nhân sang VietQR.

## TAX-005 và TAX-006 · Danh mục BHXH

Admin nhập CSV hoặc TSV UTF-8 có thể có BOM, dấu phân cách là dấu phẩy, chấm phẩy hoặc tab. Dòng đầu theo đúng thứ tự dưới đây. Tệp tối đa 5 MB và 20.000 dòng dữ liệu. Mỗi cột bắt buộc có giá trị.

```csv
ma_tinh,ten_tinh,ma_xa,ten_xa,ma_cq,ten_cq
```

Giới hạn ký tự theo thứ tự là 20, 120, 20, 150, 30, 200. Mã dùng chữ Latin không dấu, số, dấu chấm, gạch dưới hoặc gạch ngang, giữ số 0 đầu. Mỗi cặp mã tỉnh và mã xã có một cơ quan. Từ chối cặp trùng trong tệp, tên tỉnh hoặc cơ quan không nhất quán với mã. Chế độ mặc định thêm hoặc sửa theo cặp mã. Thay thế toàn bộ xóa các địa bàn vắng mặt trong tệp.

Xem trước hiển thị tối đa 5 dòng và số dòng thêm, sửa, giữ nguyên trong tệp, xóa. Xác nhận gửi lại tệp và mã kiểm tra. Máy chủ khóa ghi, kiểm tra lại dữ liệu và từ chối khi nội dung tệp, chế độ hoặc danh mục thay đổi. Thao tác ghi và cập nhật danh mục chạy trong một giao dịch. Người dùng chọn tỉnh trước khi tìm xã hoặc cơ quan bằng mã hoặc tên có/không dấu.

## API

| Phương thức và đường dẫn | Quyền và kết quả |
|---|---|
| GET /api/settings/vat | Người đăng nhập đọc tỷ lệ VAT mặc định |
| GET /api/tax/packages | Người đăng nhập đọc tên và giá gói |
| GET /api/tax/mst/{mst} | Người đăng nhập tra doanh nghiệp. 400 sai mã, 404 không có kết quả, 429 quá tải, 502 lỗi nguồn |
| POST /api/tax/mst/batch | Tra nhiều mã doanh nghiệp, kiểm tra kết quả từng mã |
| POST /api/tax/mst/personal | Tra cứu cá nhân theo nguồn riêng |
| GET /api/tax/bhxh/provinces | Người đăng nhập đọc mã, tên và số địa bàn từng tỉnh |
| GET /api/tax/bhxh?province=01 | Người đăng nhập đọc địa bàn thuộc tỉnh đã chọn |
| POST /api/admin/bhxh/import | Admin gửi multipart gồm file và replace. Bỏ revision để xem trước, gửi revision đã nhận để áp dụng. 409 khi bản xem trước hết hiệu lực |
