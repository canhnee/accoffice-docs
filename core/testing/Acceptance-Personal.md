# Nghiệm thu mở rộng LIB · Tệp của tôi

[Đặc tả và sơ đồ](../srs/SRS-LIB-Personal.md) · [Nghiệm thu MVP](Acceptance.md) · [Thử nghiệm AI](Acceptance-AI.md)

**Đợt 02B đã triển khai và chạy kiểm thử kỹ thuật (`LIB-006..013`, ca 01–14, 16–18); chờ người dùng nghiệm thu.** Dùng PostgreSQL 16 và MinIO thử riêng, ba phiên độc lập cho An, Bình và Admin. Ca 15 (ký số đối tác & hóa đơn) và ca 19–20 (AI RAG) hoãn sang đợt đối tác và đợt AI. Tạo hai tệp tên giống nhau có nội dung phân biệt. Chuẩn bị bản nháp DOC và một PDF giả. Ghi số byte và mã băm của tệp đầu vào. Dùng đồng hồ thử cho các mốc hết hạn. Không dùng hồ sơ thật.

| Mã | Đặc tả | Kết quả mong đợi |
|---|---|---|
| LIB-006 / 01 | An và Bình lưu cùng tên, Admin mở Tệp của tôi và thống kê | Mỗi người chỉ thấy kho mình. Thống kê không lộ tên tệp. Đổi tên đăng nhập của An vẫn mở đúng kho |
| LIB-006 / 02 | Bình dùng liên kết của An để xem, tải, đổi tên, xóa hoặc xác nhận tải dở | Không trả nội dung, tên, URL hoặc quyền sửa. Phản hồi giống ID không tồn tại. Dữ liệu An nguyên vẹn |
| LIB-006 / 03 | An mở tệp, đổi tab và quay lại, sau đó đăng xuất và đăng nhập Bình trên cùng trình duyệt | Giữ ngữ cảnh trong phiên An. Bình không thấy bản xem trước, lịch sử tìm tệp hoặc thư mục của An |
| LIB-006 / 04 | Admin thử truy cập hỗ trợ trước khi được duyệt, trong thời hạn và sau thu hồi | Mặc định từ chối. Nếu đã bật quy trình hỗ trợ, chỉ xem phạm vi và thao tác được duyệt. Có nhật ký lý do và kết quả |
| LIB-007 / 05 | Tạo thư mục rỗng, tải hai tệp cùng tên, chuyển thư mục và thử đưa cha vào con | Giữ thư mục rỗng, hỏi cách xử lý trùng tên, không tạo vòng lặp. Sau đổi tên và di chuyển, nội dung và mã băm giữ nguyên |
| LIB-007 / 06 | Hủy tải, mô phỏng sai kích thước và gọi hoàn tất hai lần cho lần tải hợp lệ | Bản hỏng không hiện. Lần tải hợp lệ chỉ có một tệp và tính dung lượng một lần |
| LIB-008 / 07 | Còn 10 MiB, đồng thời giữ chỗ hai lượt 7 MiB, sau đó hủy lượt đã nhận | Chỉ một lượt được giữ chỗ. Số dư lần lượt 3 MiB rồi 10 MiB |
| LIB-008 / 08 | Hạ hạn mức xuống dưới mức đang dùng, thử lưu mới, tải về, đưa tệp vào thùng rác và dọn hẳn | Không mất tệp cũ. Chặn lưu vượt mức, vẫn tải được. Chỉ trả dung lượng sau khi dọn thành công |
| LIB-009 / 09 | Xóa cả thư mục, khôi phục khi đích còn nguyên, khi mất thư mục cha và khi trùng tên | Khôi phục đúng cây hoặc yêu cầu chọn đích và xử lý trùng tên. Không ghi đè ngầm |
| LIB-009 / 10 | Thử trước và sau hạn thùng rác. Giả lập MinIO lỗi lúc dọn rồi chạy lại hai lần | Chặn khôi phục sau hạn. Tệp chờ xóa không đọc được. Trả dung lượng đúng một lần khi xóa xong |
| LIB-010 / 11 | Mở xác nhận dọn, thêm tệp tạm mới, chuyển tệp cũ sang lưu lâu dài rồi xác nhận hộp thoại cũ | Buộc xem lại phạm vi. Không xóa tệp mới hoặc tệp đã chuyển. Không chạm kho khác |
| LIB-010 / 12 | Đến hạn dọn tệp tạm và phiên tải dở, chạy tác vụ hai lần | Tệp tạm hết hạn và phần giữ chỗ được dọn đúng một lần. Bản nháp, tệp thường và kho chung vẫn còn |
| LIB-011 / 13 | Lưu nháp hợp đồng rồi đổi bảng giá, mở lại và xuất DOCX | Giữ giá và dữ liệu lúc lưu. Mẫu bị rút phải yêu cầu kiểm tra lại. DOCX và bản nháp là hai mục độc lập |
| LIB-011 / 14 | Ghép PDF, chỉ tải về rồi chọn lưu đầu ra. Thử hết hạn mức và thử SIGN-007 | Chỉ lưu khi chủ động chọn. Không lưu đầu vào. Thiếu chỗ vẫn tải được. Hộp thoại in không báo đã lưu PDF vào kho |
| LIB-011 / 15 | Khi tích hợp ký và hóa đơn, lưu PDF đã ký, thử tài khoản khách và lô PDF/XML lỗi một phần | Mã băm PDF đã ký giữ nguyên, khách không có quyền kho. Thử lại chỉ lưu mục lỗi, không nhân đôi hóa đơn |
| LIB-012 / 16 | Gửi đề xuất, rút hoặc sửa nguồn trước duyệt, rồi gửi lại và duyệt phiên bản đúng | Không công khai bản chưa duyệt hoặc sai phiên bản. Duyệt lặp chỉ có một bản chung. Xóa bản riêng không mất bản chung |
| LIB-013 / 17 | Khóa An khi đang tải, bàn giao cho Bình thiếu chỗ rồi tăng hạn mức và thử lại | Phiên An bị thu hồi ngay. Lần lỗi giữ nguyên tệp nguồn. Lần thành công Bình nhận đúng tệp và số dư hai bên cập nhật đúng |
| LIB-013 / 18 | Giả lập một tệp lỗi giữa lô bàn giao, thử lại phần lỗi, kiểm tra nhật ký | Mỗi tệp có đúng một chủ đang hiệu lực. Không chuyển thùng rác, tệp tạm hoặc lịch sử chat. Ghi người giao, nhận, thao tác, lý do và kết quả |
| AI-003 / 19 | Sau khi bật nguồn cá nhân, An chọn một thư mục rồi thêm tệp mới. Bình và Admin hỏi cùng nội dung | Chỉ tập phiên bản An đã xác nhận được dùng trong cuộc trò chuyện của An. Tệp mới và tệp của An không xuất hiện trong truy xuất của người khác |
| AI-003 / 20 | Rút nguồn, xóa rồi khôi phục hoặc bàn giao tệp đã dùng trong chat | Ngừng dùng ngay nguồn mất quyền, kể cả lịch sử và tóm tắt. Khôi phục hay nhận bàn giao không tự chọn lại cho AI |

Sau mỗi ca, đối chiếu kết quả giao diện, quyền API, dữ liệu PostgreSQL và đối tượng MinIO liên quan. Ghi ngày, phiên bản, người kiểm tra, kết quả thực tế và lỗi. Kiểm tra lại LIB-001 đến LIB-005 với tệp cũ sau khi bổ sung kho cá nhân.
