# Trợ lý kế toán · Kế hoạch sau đợt 14

**Đề xuất, chưa triển khai đợt 15–19.** [SRS hiện hành](SRS-AI.md) mô tả phần đã có. Phạm vi dưới đây mở rộng AI-001, AI-002 và AI-003, ngoài 38 mã MVP.

## Mốc đối chiếu trước khi giao việc

Bản đợt 14 dùng backend `79d3f6d` và frontend `8631bc7`. Đã có lọc tiếp doanh nghiệp, kế hoạch đọc tối đa ba bước và phân tích hai tệp tại máy. Đợt 15A mở rộng cách hiểu câu và xử lý thiếu thông tin. Đợt 15B mới xử lý nhiều hóa đơn bằng OCR. Xem [giới hạn từng luồng](SRS-AI.md#phạm-vi-đợt-1214).

## Thứ tự bàn giao

1. Chạy [14 tình huống trên bản hiện tại](../testing/Acceptance-AI-Next.md). Ghi riêng lỗi đã tái hiện, phần thiếu dữ liệu kiểm thử và yêu cầu mới. Sửa lỗi hồi quy trước khi mở rộng.
2. Thực hiện 15A trên các câu thất bại. So lại cùng tập câu và dữ liệu. Dừng để kế toán đánh giá trước khi triển khai 15B.
3. Mỗi đợt sau bàn giao riêng. Đo từ đợt 14 để có số liệu so sánh. Đợt 19 bổ sung chỉ số chất lượng và chi phí vào phần quản trị AI đã có.

## Đợt 15A · Hiểu câu hỏi tự nhiên

| Mã | Đặc tả | Kết quả nghiệm thu |
|---|---|---|
| D15A.1 · AI-002 | Kế toán nhập câu không dấu, viết tắt hoặc sai chính tả. Nhận diện ý định, giữ nguyên số tiền, mã số, dấu âm và ngày. | “loc ho t may ong o ha noi” lọc đúng tập đang dùng. “5 củ” trong phép tính VAT hiểu là 5.000.000 đ và nhắc lại số tiền. Đơn vị mơ hồ thì hỏi lại. |
| D15A.2 · AI-002 | Khi hỏi tiếp, chỉ dùng kết quả còn hạn của chính người dùng trong cùng hội thoại. Giữ quy tắc đợt 12 về lượt ngay trước và việc quay về tập gốc. | “Còn mấy ông?” trả số dòng sau lọc. “Nhầm, quay lại danh sách ban đầu” khôi phục tập gốc. Đổi chủ đề, hết hạn hoặc mở cuộc mới thì hỏi lại đối tượng. |
| D15A.3 · AI-002 | Trợ lý hỏi đúng thông tin còn thiếu, nhận câu bổ sung hoặc lệnh hủy. Không suy ra thuế suất, MST hay tài khoản từ gợi ý của mô hình. | “Tách VAT từ 10.800.000 đ” → hỏi mức thuế → “8%” → trước thuế 10.000.000 đ. “Thôi bỏ đi” xóa yêu cầu chờ. |
| D15A.4 · AI-002 | Yêu cầu rõ dùng công cụ hiện có. Khi chưa rõ, mô hình chỉ đề xuất công cụ được phép. Máy chủ kiểm tra đối số và quyền trước mỗi lần chạy. | Với câu ghép, giữ giới hạn đợt 13. Kế hoạch sai, vượt ba bước hoặc chứa thao tác ghi thì hỏi lại hoặc đề nghị tách câu. Không thực hiện ngầm một phần. |
| D15A.5 · AI-002, AI-003 | Kiểm tra kết quả trước khi trả lời. Tách dữ liệu khớp, thiếu căn cứ, kết quả rỗng và lỗi dịch vụ. | VietQR lỗi một mã thì nêu mã lỗi, giữ các dòng thành công. Tài liệu mất quyền thì bỏ trích dẫn và nội dung phụ thuộc. Không thay kết quả bằng dữ liệu mô hình tự đoán. |

**Ví dụ cần hỏi lại.** Với “tra giúp t mấy thằng hôm qua vừa hỏi, lọc Hà Nội rồi xuất Excel”, nếu không xác định được tập gốc thì xin danh sách MST hoặc yêu cầu mở đúng hội thoại. Không tìm xuyên lịch sử. Có tập hợp lệ thì dùng luồng lọc và xác nhận xuất hiện có. Chỉ tạo tệp sau khi người dùng thấy số dòng, trường xuất và đồng ý.

### Ràng buộc triển khai 15A

- Chỉ mở rộng chế độ Tự động. Giữ nguyên chọn nguồn thủ công, các trường hợp xử lý tại máy và cơ chế dừng. Không gửi tệp, lịch sử riêng hay mã định danh bị chặn cho bộ chọn.
- Tối đa một yêu cầu chờ bổ sung cho mỗi tài khoản và hội thoại. Chỉ nhận câu trả lời phù hợp ở lượt kế tiếp trong 15 phút, cùng ngày Việt Nam. Hủy, đổi chủ đề, hết hạn hoặc mất quyền thì bỏ yêu cầu. Không lấy nội dung trợ lý làm dữ liệu đầu vào cho phép tính.
- Giữ cách tính lượt và ngân sách theo [SRS hạn mức](SRS-AI.md#hạn-mức-lượt-hỏi-và-token-theo-ngày). Một tin có nhiều bước vẫn tính theo một lượt. Từng lần gọi Gateway được tính token riêng.
- Dùng API chat và sự kiện tiến trình hiện có. Không mở API chạy lệnh tùy ý. Nếu cần đổi hợp đồng API hoặc lưu thêm dữ liệu, cập nhật đặc tả vòng đời và quyền trước khi code.

## Đợt 15B–19 · Phạm vi dự kiến

| Mã | Đặc tả | Kết quả nghiệm thu |
|---|---|---|
| D15B · AI-001, AI-002 | Kế toán chọn nhiều hóa đơn, mỗi tệp một hóa đơn. Xem số tệp, giới hạn, lượt OCR có thể dùng và xác nhận trước khi gửi. Cho xem và sửa từng dòng trước khi xuất Excel. | Ba tệp gồm hai bản trùng và một tệp lỗi phải còn ba dòng trạng thái. Đánh dấu nghi trùng theo MST người bán, ký hiệu và số hóa đơn. Thiếu khóa thì yêu cầu kiểm tra. Không tự loại dòng. Thử lại chỉ xử lý tệp lỗi. |
| D16 · AI-002 | Kế toán chủ động lưu tên gọi doanh nghiệp, MST và tùy chọn làm việc của mình. Xem, sửa, xóa hoặc tắt ghi nhớ. | Hai tài khoản dùng cùng biệt danh vẫn tách dữ liệu. Trùng tên thì hỏi chọn. Sau khi xóa không còn gợi ý. Không tự lưu chứng từ, CCCD hoặc toàn bộ hội thoại. |
| D17 · AI-002, AI-003 | Mở rộng nhắc hạn đợt 4.2. Người dùng chọn hồ sơ, mốc hạn, thời điểm và loại cảnh báo. Mỗi cảnh báo nêu căn cứ và cho phép tắt. | Chạy lại cùng mốc không nhắc trùng. Đổi hạn thì cập nhật, mất quyền hoặc tắt thì ngừng. Không tự gửi ra ngoài hay tự nộp hồ sơ. |
| D18 · AI-003 | Kế toán nhập vấn đề và ngày áp dụng. Tra nguồn chính thức đã duyệt, hiển thị số văn bản, điều khoản, khoảng hiệu lực, đường dẫn và thời điểm kiểm tra. | Thử trước, trong và sau khoảng hiệu lực. Nếu nguồn thiếu, mâu thuẫn hoặc chưa kiểm tra được thì cảnh báo, không khẳng định văn bản áp dụng. Tách nguồn chính thức khỏi kho nội bộ đợt 4.1. |
| D19 · AI-002, AI-003 | Admin lọc theo thời gian, loại tác vụ và mô hình để xem tỷ lệ đúng trên tập đã chấm, lỗi, thời gian, token và chi phí. | Đối chiếu báo cáo với lần chạy mẫu. Phân biệt đúng nghiệp vụ với HTTP thành công. Thiếu đơn giá thì hiện “Chưa có đơn giá”. Không hiển thị nội dung chứng từ hoặc câu hỏi riêng. |

Trước khi triển khai 15B cần chốt giới hạn lô và cách cộng tiền khi có dòng nghi trùng. Đợt 18 cần danh sách nguồn được duyệt và cách cập nhật hiệu lực. Đợt 19 cần đơn giá theo mô hình và ngày áp dụng.

## Bàn giao cho agent

Thư mục gốc trên máy phát triển là `C:\projects\acc-office`. Đọc `AGENTS.md` và nhật ký riêng nếu có. Agent chỉ có repo docs vẫn có thể dùng đặc tả và bộ kiểm thử liên kết ở trên.

| Phần | Điểm bắt đầu |
|---|---|
| Backend | `source/accoffice-backend/src/main/java/com/accoffice/ai/chat/` gồm `ChatRoute`, `AgentMemory`, `LocalReadPlan`, `AiChatService`. Đọc thêm `ai/ocr`, `ai/rag` khi liên quan. |
| Frontend | `source/accoffice-frontend/src/features/ai/` gồm `AiPage.tsx`, `AiFloatingWidget.tsx`, `OcrReview.tsx`, `FileAnalysis.tsx`. |
| Kiểm thử | Backend trong `src/test/java/com/accoffice/ai/`. Frontend trong `tests/`. Bổ sung ca tái hiện trước khi sửa. |

Bàn giao mã tình huống, phiên bản, kết quả trước/sau và phần chưa kiểm tra. Chỉ người dùng xác nhận nghiệm thu. Không tự chuyển sang “đã check”.
