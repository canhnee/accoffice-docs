# TAX · Công cụ tính thuế và tra cứu

[Phạm vi MVP](SRS-Overview.md) · [Danh mục chức năng](../requirements/Feature-Catalog.csv)

Kế toán tính nhanh số tiền, tìm thông tin doanh nghiệp/cá nhân và mã cơ quan BHXH. Thuế suất được người dùng nhập/chọn hoặc lấy từ cấu hình. Các ví dụ số tiền trong tài liệu phục vụ kiểm tra phép tính.

## Đặc tả nghiệp vụ

Cột Đặc tả mô tả mục đích, người sử dụng, đầu vào, luồng thao tác và kết quả. Cột Điều kiện nghiệm thu ghi các tình huống cần kiểm tra khi bàn giao.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| TAX-001 | **Tính VAT xuôi và ngược**<br>Kế toán nhập tiền trước thuế để tính VAT và tổng thanh toán, hoặc nhập tổng đã gồm VAT để tách phần trước thuế và VAT. Chọn thuế suất theo công việc, lần mở trang lấy mức mặc định từ cấu hình. Kết quả tiền hiển thị theo đồng nguyên và nêu rõ trường hợp chênh một đồng do làm tròn. | Ví dụ cộng VAT 8% cho 100.000 cho VAT 8.000 và tổng 108.000. Tách 108.000 ở 8% cho trước thuế 100.000. Kiểm tra thêm 0%, giá trị biên và trường hợp không tìm được nghiệm nguyên để cảnh báo. |
| TAX-002 | **Tính đơn giá từ tổng tiền**<br>Kế toán có tổng tiền đã gồm VAT và số lượng cần suy ra đơn giá để nhập vào chứng từ. Nhập tổng tiền, số lượng và thuế suất, hệ thống tính tiền trước thuế, VAT, đơn giá trước thuế và đơn giá đã gồm thuế. Đơn giá hiển thị bốn chữ số thập phân và cho sao chép. | Không chia cho số lượng bằng 0. Có ca số lượng thập phân. Khi nhân và làm tròn theo quy tắc đã đặc tả, đối chiếu được với tổng đầu vào hoặc giải thích chênh lệch. |
| TAX-003 | **Tính VAT chênh và TNDN gói dịch vụ**<br>Kế toán nhập giá thu khách, giá niêm yết hoặc chọn gói đã lưu trong ADM-005, số tiền xuất chênh và các mức thuế dùng cho phép tính. Công cụ dự kiến tách các phần tiền, VAT và phần thuế chênh/TNDN để đối chiếu phương án thu. Công thức chi tiết cần đối chiếu nguồn tham khảo và mẫu tính của kế toán khi triển khai. | Hiển thị rõ từng đầu vào, khoản tính và tổng cộng. Thay thông số cập nhật kết quả nhất quán. Dùng bộ ví dụ do kế toán xác nhận trước khi nghiệm thu, không tự coi công thức hoặc mức thuế trong khảo sát là quy tắc đã chốt. |
| TAX-004 | **Tra cứu MST**<br>Kế toán chọn tra doanh nghiệp hoặc cá nhân, nhập mã số thuế và yêu cầu tra cứu. Hệ thống lấy thông tin từ nguồn tích hợp để hiển thị các trường nguồn có cung cấp, như tên và địa chỉ, rồi cho sao chép hoặc dùng điền biểu mẫu DOC-004. Người dùng cần biết trường nào thiếu hoặc dữ liệu tra cứu gặp lỗi. | MST sai định dạng được báo trước khi gửi. Không có kết quả, dịch vụ lỗi và dữ liệu thành công được phân biệt rõ. Cần xác minh nguồn cho từng loại MST trước tích hợp. Phạm vi MVP không lưu hồ sơ CRM và không có OCR. |
| TAX-005 | **Tra cơ quan BHXH theo địa bàn**<br>Kế toán chọn tỉnh/thành phố rồi xã/phường để tìm mã và tên cơ quan BHXH trong danh mục. Có thể tìm theo tên địa bàn, mã địa bàn hoặc mã cơ quan và sao chép kết quả. Danh mục được nhập/cập nhật bằng TAX-006. | Xã/phường phải thuộc tỉnh đã chọn. Kết quả khớp bộ dữ liệu đang dùng và nêu rõ trường hợp chưa có danh mục. Tìm có/không dấu và sao chép phải dùng được. |
| TAX-006 | **Nhập danh mục BHXH từ CSV**<br>Admin cập nhật danh mục địa bàn và cơ quan BHXH bằng tệp CSV. Hệ thống đọc cột tỉnh, xã/phường và mã/tên cơ quan, kiểm tra dữ liệu, cho xem kết quả nhập hoặc lỗi để Admin quyết định áp dụng. Sau cập nhật, công cụ TAX-005 tra trên danh mục mới. | Báo được dòng/cột sai, xử lý rõ bản ghi trùng và không làm hỏng danh mục khi tệp lỗi. Cần thống nhất mẫu CSV và cách cập nhật/thay thế với bộ dữ liệu thực tế trước triển khai. |

## Hiện trạng triển khai

TAX-001 và TAX-002 có giao diện và tính tại trình duyệt. TAX-003 đến TAX-006 chưa hoàn thiện nghiệp vụ. MST/BHXH mới có endpoint khung.

Các đặc tả nghiệp vụ cho phần chưa triển khai là cơ sở trao đổi và phát triển, trạng thái thực hiện được ghi riêng trong báo cáo tiến độ. Chỉ chuyển đã check khi người dùng xác nhận đợt test theo quy ước workspace.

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

Xem [ca nghiệm thu](../testing/Acceptance.md#thuế-và-đơn-giá). Trình duyệt chỉ cần đọc cấu hình VAT. Dữ liệu nhập vào phép tính không gửi lên máy chủ.

## Các điểm cần làm rõ khi triển khai

- TAX-002 cần đối chiếu cách làm tròn đơn giá và tổng với bộ ví dụ thực tế.
- TAX-003 cần công thức chi tiết và định nghĩa từng khoản chênh được kế toán đối chiếu. Các mức thuế trong bản khảo sát là dữ liệu tham khảo.
- TAX-004 cần xác minh nguồn cho doanh nghiệp và cá nhân, trường trả về và cách báo dữ liệu thiếu.
- TAX-005/006 cần bộ danh mục thực tế, mẫu CSV và quy tắc cập nhật/thay thế khi nhập.

## Phần API đang có

GET /api/settings/vat trả VAT mặc định. GET /api/tax/mst/{mst} đang trả READY_TO_IMPLEMENT. GET /api/tax/bhxh/provinces đang trả rỗng. Các hợp đồng API nghiệp vụ còn lại sẽ được bổ sung khi triển khai.
