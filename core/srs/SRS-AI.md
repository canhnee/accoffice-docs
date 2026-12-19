# AI · Trợ lý hỏi đáp nội bộ AccOffice

**Đặc tả AI ngoài MVP 38 chức năng · Cập nhật tiến độ code ngày 19/12/2026 · Chưa nghiệm thu**

[Tổng quan SRS](SRS-Overview.md) · [Nghiên cứu RAG](../research/RAG-AccOffice.md) · [Kịch bản nghiệm thu](../testing/Acceptance-AI.md) · [Kiến trúc AI Core](../architecture/AI-Core-Architecture.md)

## Chọn nguồn trả lời · AI-002 và AI-003

Trang Trợ lý và cửa sổ chat nổi mặc định dùng **Tự động**. Backend nhận diện các yêu cầu rõ ràng bằng quy tắc. Với câu chưa rõ, mô hình chọn một công cụ qua Function Calling. Backend kiểm tra lựa chọn và thực hiện thao tác đọc. Người dùng có thể đổi chế độ cho câu hỏi tiếp theo.

| Chế độ | Đặc tả |
|---|---|
| Tự động | Câu hỏi thông thường gửi đến mô hình. Có thể tính hoặc tách VAT từ một số tiền và tìm mẫu hóa đơn, báo giá theo nhà cung cấp. Câu có ý định tra mã số thuế dùng dịch vụ TAX. Câu hỏi mã cơ quan BHXH tra danh mục. Khi có dấu hiệu hỏi tài liệu, quy trình, biểu mẫu hoặc sự cố cài đặt chữ ký số, hệ thống tìm bài và tệp đã được Admin bật, giới hạn theo quyền người hỏi. |
| Tài liệu nội bộ | Chỉ tìm trong kho được phép. Khi thiếu căn cứ, trợ lý đề nghị bổ sung tên tài liệu hoặc từ khóa. Không gọi dịch vụ MST. |
| Chat thường | Không gọi thêm công cụ tra cứu. Trợ lý vẫn dùng lịch sử hợp lệ của hội thoại. Tạo cuộc trò chuyện mới để bắt đầu với ngữ cảnh trống. |

### Cách chọn công cụ

- Với MST, CCCD, mã BHXH, số tiền và thuế suất, backend lấy giá trị từ câu hỏi. Model không được phép tự cung cấp mã cá nhân, tài khoản, URL hoặc câu lệnh. Dữ liệu từ API được trả trực tiếp. Nguồn tra MST cá nhân phụ thuộc cấu hình của đơn vị.
- Với câu hỏi chưa rõ, bộ chọn nhận câu hiện tại và chủ đề ngắn của lượt tra tài liệu gần nhất nếu còn hiệu lực. Model có thể chọn tìm tài liệu, danh mục BHXH, VAT, album hóa đơn, báo chưa hỗ trợ tra hóa đơn đã phát hành hoặc chat. Nếu Gateway không hỗ trợ gọi hàm, ứng dụng dùng quy tắc dự phòng. Một lượt có thể phát sinh hai yêu cầu Gateway và được tính một lượt chat.
- Với tài liệu, tìm từ khóa và tìm vector dùng chung điều kiện phân quyền. Hệ thống kết hợp thứ hạng, kiểm tra lại nguồn và trả trích dẫn. Khi câu hỏi nối tiếp cần chi tiết mới, hệ thống tìm lại tài liệu theo chủ đề. Chưa đủ căn cứ thì hỏi lại. Kết quả phụ thuộc cách diễn đạt và chất lượng kho.
- Tính VAT dùng một khoản VND và mức 0%, 5%, 8% hoặc 10% do người dùng nhập. Mặc định số tiền chưa thuế, nếu yêu cầu tách hoặc nói đã gồm VAT thì tính ngược. Giao diện nêu giả định và cảnh báo lệch làm tròn khi cần. Không quyết định thuế suất áp dụng cho người dùng.
- Mẫu hóa đơn và báo giá lấy từ album INV-004, hiển thị tối đa 5 dòng. Chưa nối nhà cung cấp để kiểm tra hóa đơn thật hay TK01. Không có thao tác ghi, ký, nộp hoặc phát hành từ chatbot.

### Ví dụ để kiểm tra

- “MST là gì?” dùng chat. “Tra MST doanh nghiệp” yêu cầu mã. Có thể gửi riêng mã ở lượt tiếp theo. Khi có mã doanh nghiệp 10 số hoặc mã chi nhánh, backend gọi BusinessLookup và hiển thị dữ liệu từ bộ nhớ đệm hoặc nhà cung cấp.
- “Tra MST cá nhân” nhận mã 10 số hoặc CCCD 12 số. Cần cấu hình nguồn tra cá nhân riêng. Khi chưa có, trợ lý báo rõ. V20 đánh dấu các lượt tra cá nhân mới để loại khỏi lịch sử và tóm tắt gửi đến Gateway. Không áp dụng hồi tố cho lịch sử cũ hoặc dữ liệu tự nhập trong Chat thường.
- “Mã cơ quan BHXH phường … tỉnh …” dùng danh mục TAX-005. Khi kết quả chưa duy nhất, trợ lý hỏi thêm địa bàn. Không suy đoán mã.
- “Quy trình tạm ứng nội bộ” tìm bằng từ khóa và vector nếu có. Chỉ Admin được tra tệp nội bộ giới hạn quyền. Tệp riêng và thùng rác bị loại. Khi thu hồi nguồn giữa lúc trả lời, hệ thống chặn phần tiếp theo, ẩn nội dung dở dang và loại khỏi ngữ cảnh. Nội dung đã đọc trước thu hồi không thể thu lại.

API chat nhận thêm trường tùy chọn `mode` với giá trị `AUTO`, `INTERNAL`, `GENERAL`. Client cũ vẫn có thể gửi `useKnowledge`. Chỉ có các tra cứu đọc được cài đặt sẵn. Chưa hỗ trợ tự chọn API bất kỳ, thay đổi dữ liệu hoặc phối hợp nhiều tra cứu trong một câu. Độ chính xác truy xuất và trả lời cần được nghiệm thu trên kho và Gateway thực tế.

## Chatbot giúp gì cho kế toán?

Khi gặp lỗi cài đặt hoặc cần tìm một thủ tục, kế toán có thể mô tả tình huống bằng tiếng Việt, đọc các bước ngắn và bấm vào đúng mục trong bài hướng dẫn để đối chiếu. Khi hỏi mã cơ quan BHXH, kế toán nhận kết quả từ danh mục đang dùng trong AccOffice. Nếu có nhiều địa bàn cùng tên, trợ lý hỏi lại trước khi đưa mã.

RAG là cách tìm thông tin liên quan trước khi viết câu trả lời. Có thể hình dung trợ lý mở đúng trang sổ tay mà người hỏi được phép đọc, trích phần cần thiết rồi giải thích. Khi sửa sổ tay, hệ thống cập nhật phần dùng để tìm kiếm. Không cần huấn luyện lại mô hình cho từng lần sửa.

### Một cuộc hội thoại minh họa

Dữ liệu dưới đây là ví dụ giả định để kiểm thử, không phải hướng dẫn vận hành thật.

| Lượt | Người nói | Nội dung |
|---|---|---|
| 1 | Kế toán | Máy mới cắm USB ký số mà không thấy thiết bị, làm sao giờ? |
| 2 | Trợ lý | Theo hướng dẫn nội bộ, hãy kiểm tra tên thiết bị rồi mở bộ cài phù hợp. [1] |
| 3 | Kế toán | Thế nếu vẫn chưa thấy thì sao? |
| 4 | Trợ lý | Bài này chưa nêu bước tiếp theo. Bạn có thể gửi mã lỗi đang hiện để mình tìm tiếp. |
| 5 | Kế toán | Bấm [1] |
| 6 | Hệ thống | Mở bài “Máy chưa nhận Token”, mục “Kiểm tra ban đầu”, tô sáng đoạn đã trích và hiện ngày cập nhật. |

## Phạm vi đề xuất

Giữ mã từ [danh mục khảo sát gốc](../../archive/research/AccOffice_Feature_Catalog.csv). [Phạm vi Core](../requirements/MVP-Scope.md) vẫn hoãn AI. Tách giai đoạn đầu để đánh giá trên nguồn có sẵn. Chỉ mở rộng sau khi đo chất lượng và thống nhất nơi xử lý dữ liệu.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| AI-001 | **Trích xuất thông tin từ giấy tờ theo xác nhận người dùng.** Kế toán chọn ảnh hoặc PDF ĐKKD/giấy tờ tùy thân, xem nội dung và đồng ý gửi tài liệu tới dịch vụ AI đã cấu hình. Hệ thống kiểm tra tệp, trích xuất các trường có thể đọc, để trống trường không chắc chắn và trả kết quả cho người dùng xem/sửa trước khi áp dụng vào biểu mẫu. Tài liệu chỉ xử lý tạm, không tự lưu vào kho. | Sai định dạng, dung lượng, số trang hoặc nội dung tệp bị chặn an toàn. Kết quả JSON được kiểm tra; dữ liệu người dùng đã nhập không bị ghi đè. Người dùng có thể sửa, áp dụng, hủy hoặc thử lại. DOC có thể chọn loại giấy tờ và ánh xạ trường nhận dạng tương ứng. |
| AI-002 | **Trò chuyện riêng với trợ lý.** Kế toán hoặc Admin đã đăng nhập mở Trợ lý, tạo cuộc trò chuyện, gửi câu hỏi tiếng Việt tối đa 4.000 ký tự, nhận phản hồi từng phần và có thể dừng. Khi hỏi tiếp, hệ thống dùng ngữ cảnh cuộc trò chuyện hiện tại. Người dùng xem lại, xóa cuộc trò chuyện và xem hạn mức trong ngày. | Gửi câu rỗng hoặc vượt giới hạn bị chặn. Mở lại đúng cuộc trò chuyện của mình. Câu hỏi tiếp nối hiểu đúng chủ đề, cuộc mới không mang theo chủ đề cũ. Dừng hoặc mất kết nối hiện rõ trạng thái dang dở. Gửi lại cùng yêu cầu không trừ lượt hai lần. |
| AI-003 | **Trả lời có căn cứ theo quyền.** Người hỏi mô tả vấn đề, chọn nguồn hoặc để tự động. Trợ lý tìm bài hướng dẫn LIB-005 theo nội dung, tra danh mục TAX-005 khi cần mã BHXH, trả lời kèm nguồn có thể mở. Admin chọn bài được dùng và xem tình trạng cập nhật. | Mỗi kết luận có căn cứ đúng phiên bản và người hỏi mở được. Mã trùng địa bàn phải hỏi lại, mã có số 0 đầu phải giữ nguyên. Thiếu dữ liệu thì nói rõ. Nguồn bị rút, xóa hoặc mất quyền không xuất hiện trong câu trả lời, gợi ý, đoạn trích hoặc lịch sử. |

Phạm vi AI-001 hỗ trợ upload/OCR ảnh và PDF ĐKKD/ID qua Gateway dùng chung; người dùng chọn, xem, sửa rồi mới áp dụng vào trường DOC phù hợp còn trống. Chưa đưa OCR hóa đơn vào INV. Đợt này không bao gồm CRM, hồ sơ khách hàng, toàn bộ tệp MinIO, duyệt web, tra cứu luật hiện hành, tư vấn quyết toán hay tự thao tác thay người dùng. Chatbot chỉ đọc.

## Quyền và nguồn

| Tác nhân | Hỏi và xem nguồn | Quản lý |
|---|---|---|
| Chưa đăng nhập | Không truy cập | Không có |
| Kế toán (USER) | Bài đã được chọn cho trợ lý và bản thân có quyền đọc, danh mục BHXH dùng chung | Xem, dừng, xóa và phản hồi trong hội thoại của mình |
| Quản trị (ADMIN) | Cùng phạm vi nguồn thử nghiệm với Kế toán | Thêm hoặc rút bài, chạy lại cập nhật, xem lỗi và số liệu tổng hợp. Không mặc nhiên được đọc hội thoại của người khác |

**Quyền đọc và quyền đưa vào chatbot là hai điều kiện riêng.** Bài mới mặc định chưa đưa vào chatbot. Khi Admin sửa nội dung, phiên bản cũ mất hiệu lực ngay, phiên bản mới chờ chọn lại. Xóa nguồn khỏi chatbot vẫn giữ bài gốc trong thư viện. Xóa bài gốc làm mọi phiên bản mất hiệu lực. Tệp nội bộ LIB-004 bị loại cả khi người hỏi là Admin trong đợt thử này.

## Nguồn Tệp của tôi · Giai đoạn sau thử nghiệm

Thử nghiệm đầu vẫn chỉ dùng LIB-005 và TAX-005. Giai đoạn sau liên kết [LIB-006 đến LIB-013](SRS-LIB-Personal.md) nếu đã duyệt chính sách xử lý dữ liệu. Mặc định tắt. Trợ lý không tự đọc toàn bộ kho của người hỏi.

~~~mermaid
flowchart TD
    A[Chọn nguồn hội thoại] --> B{Phạm vi}
    B -->|Chung| C[Bài đã duyệt hoặc danh mục BHXH]
    B -->|Cá nhân| D[Chọn tệp hoặc xem trước danh sách trong thư mục]
    D --> E{Đúng chủ, đúng phiên bản và được phép xử lý?}
    E -->|Không| F[Loại nguồn và báo cần chọn lại]
    E -->|Có| G[Tìm trong các tệp đã xác nhận]
    C --> H[Kiểm tra quyền và dẫn nguồn]
    G --> H
    H --> I[Trả lời trong hội thoại riêng]
~~~

- Người dùng xác nhận danh sách tệp và phiên bản cho từng cuộc trò chuyện. Tệp mới thêm vào thư mục không tự tham gia. Chỉ nhận tài liệu hoàn tất thuộc loại được duyệt. Loại tệp tạm, thùng rác, bản nháp, kho nội bộ và nguồn chỉ có quyền hỗ trợ.
- Trước khi lập chỉ mục, trước khi gửi mô hình và khi mở lại trích dẫn, kiểm tra cả quyền sở hữu, phạm vi đã chọn và chính sách gửi ra ngoài. Không dùng dữ liệu riêng làm nguồn trả lời cho người khác, kể cả Admin.
- Khi bỏ chọn, sửa, xóa, bàn giao hoặc khóa tài khoản, ngừng dùng nguồn cũ ngay. Ẩn câu trả lời phụ thuộc nguồn đó, hủy tóm tắt liên quan và dọn chỉ mục riêng khi không còn được phép sử dụng. Khôi phục tệp không tự cấp lại quyền AI. Người nhận bàn giao phải tự chọn nguồn. Backend phải giữ dấu vết phụ thuộc ngay cả khi citation/chunk bị mất liên kết.
- Khi muốn hỏi trên bản sao đã công bố, cần quy trình duyệt nguồn chung riêng. Việc công bố tệp không tự biến tệp thành bài hướng dẫn LIB-005.

## Màn hình và hành vi

- **Trợ lý** mở từ thanh công cụ, giữ nguyên tab đang làm. Cột trái có cuộc trò chuyện mới, lịch sử riêng và xóa có xác nhận. Trên điện thoại, lịch sử mở thành ngăn riêng. Chuyển tài khoản phải xóa trạng thái giao diện cũ.
- **Khung hỏi** có lựa chọn Tự động, Hướng dẫn hoặc BHXH. Hiện lượt còn lại, nhắc tránh nhập mật khẩu, CCCD và hồ sơ khách hàng. Enter gửi, Shift+Enter xuống dòng. Khi đang trả lời, nút gửi chuyển thành Dừng.
- **Câu trả lời** có chỉ dấu đang tìm, đang trả lời, hoàn tất hoặc bị dừng. Số nguồn đặt cạnh ý tương ứng. Thẻ nguồn hiện tiêu đề, mục, ngày cập nhật hoặc địa bàn và mã. Người dùng có thể báo “Sai nguồn”, “Thiếu bước” hoặc “Đã giải quyết”. Phản hồi không tự biến thành tài liệu mới.
- **Quản trị nguồn** hiển thị bài, phiên bản, người chọn, thời điểm và trạng thái chờ chọn, đang xử lý, sẵn sàng, lỗi hoặc đã rút. Lỗi một bài không chặn bài khác. Cho phép thử lại và xem lý do đã loại bỏ thông tin nhạy cảm.

## Quy tắc trả lời

~~~mermaid
flowchart TD
    A[Nhận câu hỏi] --> B{Đúng phiên, chủ sở hữu và hạn mức?}
    B -->|Không| C[Báo lỗi phù hợp]
    B -->|Có| D{Cần dữ liệu nào?}
    D -->|Hướng dẫn| E[Tìm đoạn được phép đọc]
    D -->|BHXH| F[Tra danh mục hiện tại]
    D -->|Chưa rõ| G[Hỏi bổ sung]
    E --> H{Đủ căn cứ và còn hiệu lực?}
    F --> H
    H -->|Có| I[Trả lời và cho mở nguồn]
    H -->|Không| J[Nêu phần thiếu hoặc mâu thuẫn]
~~~

| Tình huống | Hành vi bắt buộc |
|---|---|
| Có đủ căn cứ | Trả lời ngắn theo từng bước, giữ nguyên mã, số liệu và tên trong nguồn. Hiển thị trích dẫn ngay cạnh từng ý. |
| Câu hỏi gồm nhiều ý | Tách từng ý, tra đúng từng nguồn. Nêu rõ ý nào còn thiếu. |
| Địa danh trùng hoặc chưa rõ tỉnh | Hỏi người dùng chọn địa bàn. Không tự chọn kết quả đứng đầu. |
| Hai hướng dẫn khác nhau | Nêu hai điểm khác biệt và dẫn cả hai bài. Không tự quyết định bài nào có hiệu lực chỉ vì mới hơn. |
| Không có căn cứ hoặc ngoài phạm vi | Báo “Chưa tìm thấy thông tin phù hợp trong nguồn bạn có thể xem”. Không tiết lộ có tài liệu bí mật hay không. |
| Lỗi dịch vụ | Phân biệt lỗi tạm thời với không có dữ liệu. Khi còn truy cập được nguồn, cho mở bài gốc hoặc màn hình BHXH. |
| Nguồn thay đổi khi đang chat | Ngừng trả phần liên quan, phát sự kiện mất hiệu lực, không lưu kết quả thành chat thường và đánh dấu câu trả lời cũ cần tra lại. Khi mở lại lịch sử, ẩn cả câu trả lời phụ thuộc nguồn đã mất hiệu lực. Không dùng bản tóm tắt cũ để trả lời tiếp. |

## Vòng đời hội thoại và hạn mức

Áp dụng đề xuất từ danh mục gốc cho giới hạn câu hỏi, lịch sử riêng và thời gian lưu. Các thông số dưới đây cần được duyệt trước khi vận hành.

1. Mỗi người có hạn mức ngày cấu hình được, tính lại lúc 00:00 giờ Việt Nam. Giữ một lượt khi nhận câu hỏi hợp lệ. Hoàn lượt nếu lỗi hạ tầng hoặc dừng trước khi có nội dung trả lời. Hỏi lại làm rõ hoặc báo thiếu nguồn là một phản hồi hoàn tất. Không trừ lượt vì tải lại trang.
2. Khi cuộc trò chuyện dài, tóm tắt chủ đề và lựa chọn của người dùng, giữ các lượt gần nhất trong giới hạn mô hình. Mỗi câu hỏi vẫn tra nguồn lại. Lịch sử, bản tóm tắt và câu trả lời trước không phải bằng chứng nghiệp vụ.
3. Xóa thủ công làm hội thoại không còn truy cập được ngay. Dọn hội thoại không hoạt động quá 180 ngày, gồm cả tóm tắt và trích dẫn đi kèm. Không dùng nội dung chat để huấn luyện. Chốt riêng thời gian lưu của bản sao lưu và nhà cung cấp trước khi dùng dữ liệu thật.

## Hiện trạng và API

**Đã có trước AI Core** các API đọc bài `GET /api/articles/search`, `GET /api/articles/{id}`, danh sách tỉnh `GET /api/tax/bhxh/provinces` và địa bàn `GET /api/tax/bhxh?province=…`. Nhánh PROMPT 04 hiện bổ sung dịch vụ hội thoại, OCR, usage/quota và RAG như ghi ở [AI-Core-Architecture](../architecture/AI-Core-Architecture.md). Các endpoint thực tế chưa đồng nhất hoàn toàn với bảng đề xuất cũ bên dưới; khi tích hợp dùng endpoint map trong tài liệu kiến trúc.

**Bảng API dưới đây là đề xuất ban đầu, chưa phải danh sách route hiện hành.** Backend lấy tài khoản và vai trò từ phiên xác thực. Client không truyền quyền, nội dung nguồn hay câu lệnh hệ thống.

| Phương thức và đường dẫn | Mục đích |
|---|---|
| `POST /api/ai/conversations`, `GET /api/ai/conversations` | Tạo, liệt kê lịch sử riêng có phân trang và hạn mức |
| `GET /api/ai/conversations/{id}`, `DELETE /api/ai/conversations/{id}` | Đọc hoặc xóa theo chủ sở hữu |
| `POST /api/ai/conversations/{id}/messages` | Nhận `requestId, question, scope`. Trả luồng sự kiện `status, answer, sources, done, error`. Mỗi phần trả lời đã kiểm tra có mã nguồn tương ứng |
| `POST /api/ai/messages/{id}/stop`, `POST /api/ai/messages/{id}/feedback` | Dừng sinh hoặc gửi phản hồi cho tin của mình |
| `GET /api/ai/messages/{id}/sources/{ref}` | Kiểm tra lại chủ sở hữu, quyền và phiên bản rồi mở đúng nguồn |
| `GET /api/admin/ai/sources`, `PUT /api/admin/ai/sources/articles/{id}` | Xem tình trạng, chọn hoặc rút đúng phiên bản bài |
| `POST /api/admin/ai/sources/articles/{id}/reindex` | Thử lại tác vụ cập nhật phiên bản đã chọn |

Khi câu trả lời sử dụng lịch sử hoặc summary có nguồn, câu trả lời mới kế thừa provenance của các message thực tế đã đưa vào Gateway. Revoke/delete một nguồn làm vô hiệu hóa đệ quy nội dung kế thừa; bật lại nguồn không phục hồi các câu trả lời cũ. Đây là kiểm tra phía backend và áp dụng cả khi người dùng tắt RAG.

Hợp đồng streaming gồm `delta`, `done`, `error`, `duplicate`, `stopped` và `source_invalidated`. Sau `source_invalidated`, client xóa nội dung tạm và đồng bộ lịch sử; backend không lưu câu trả lời đó dưới trạng thái thành công.

Trước khi mở luồng, trả 400 nếu dữ liệu sai, 401 nếu hết phiên, 403 nếu thiếu quyền quản trị, 404 nếu không tìm thấy hoặc không sở hữu cuộc trò chuyện, 429 nếu hết lượt. Khi luồng đã mở, phát sự kiện lỗi cuối cùng kèm mã yêu cầu để truy vết. Không tự gửi lại câu hỏi khi kết nối bị ngắt.

## Những quyết định cần chốt trước khi thử với dữ liệu thật

- Ai chịu trách nhiệm chọn và kiểm tra lại bài sau mỗi lần sửa? Đề xuất Admin hiện tại.
- Có cho phép gửi câu hỏi và trích đoạn ra ngoài hạ tầng công ty không? Mặc định chỉ dùng dữ liệu giả lập khi chưa có quyết định.
- Cho phép lưu lịch sử bao lâu, giới hạn bao nhiêu lượt và chi phí tối đa mỗi tháng? Có cần chế độ không lưu lịch sử ngay từ đầu?
- Địa bàn BHXH lấy từ đợt nhập nào, ai xác nhận độ mới? Khi chưa rõ, chỉ ghi “Theo danh mục nội bộ”, không khẳng định là dữ liệu chính thức mới nhất.
