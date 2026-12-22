# AI · Trợ lý hỏi đáp nội bộ AccOffice

[Kiểm thử 14 tình huống](../testing/Acceptance-AI-Next.md) · [Kế hoạch đợt 15–19](../srs/SRS-AI-Next.md)

**Phần mở rộng ngoài MVP · Rà soát ngày 22/12/2026 · Chờ kế toán nghiệm thu**

**Chọn theo công việc**

- **Đọc chứng từ** dùng OCR sau xác nhận. Có thể hỏi tiếp và chuyển các trường sang [Biểu mẫu](SRS-DOC.md) để kiểm tra trước khi điền.
- **Phân tích tệp** đọc một hoặc hai tệp XLSX, DOCX, PDF có văn bản hoặc TXT ngay trên máy, tối đa 5 MB mỗi tệp. PDF quét dạng ảnh cần OCR.
- Tra nhiều MST doanh nghiệp, lọc địa bàn hoặc trạng thái rồi xác nhận xuất Excel trong **Tự động**. Mã lỗi cần được kiểm tra riêng.
- Hỏi quy trình tại **Tài liệu nội bộ**. Khi cần kiểm tra một điều khoản theo ngày, mở **Tra văn bản**, chọn ngày và nguồn, nhập cụm từ rồi xác nhận. Kiểm tra ngày hiệu lực trên đoạn trích.
- Mở biểu tượng chuông để đặt Excel mặc định hoặc nhắc hết hiệu lực văn bản đã duyệt. [Xem cách tính lượt](#han-muc-ai).

**Hiện trạng** · Đã có đến đợt 14 trên `main`. Nhật ký ghi nhận SIT đến đợt 4. Đợt 5–14 chờ xác nhận trên SIT. Đợt 15–19 mới là kế hoạch.

[Tổng quan SRS](SRS-Overview.md) · [Nghiên cứu RAG](../research/RAG-AccOffice.md) · [Kịch bản nghiệm thu](../testing/Acceptance-AI.md) · [Kiến trúc AI Core](../architecture/AI-Core-Architecture.md)

## Chọn nguồn trả lời · AI-002 và AI-003

Trang Trợ lý và chat nổi mặc định dùng **Tự động**. Yêu cầu rõ được xử lý bằng quy tắc. Với câu chưa rõ, mô hình có thể đề xuất một công cụ hoặc kế hoạch đọc tối đa ba bước theo đợt 13. Máy chủ kiểm tra phạm vi, quyền và đối số trước khi thực hiện.

| Chế độ | Đặc tả |
|---|---|
| Tự động | Câu hỏi thông thường gửi đến mô hình. Có thể tính hoặc tách VAT từ một số tiền và tìm mẫu hóa đơn, báo giá theo nhà cung cấp. Câu có ý định tra mã số thuế dùng dịch vụ TAX. Câu hỏi mã cơ quan BHXH tra danh mục. Khi có dấu hiệu hỏi tài liệu, quy trình, biểu mẫu hoặc sự cố cài đặt chữ ký số, hệ thống tìm bài và tệp đã được Admin bật, giới hạn theo quyền người hỏi. |
| Tài liệu nội bộ | Chỉ tìm trong kho được phép. Khi thiếu căn cứ, trợ lý đề nghị bổ sung tên tài liệu hoặc từ khóa. Không gọi dịch vụ MST. |
| Chat thường | Không gọi thêm công cụ tra cứu. Trợ lý vẫn dùng lịch sử hợp lệ của hội thoại. Tạo cuộc trò chuyện mới để bắt đầu với ngữ cảnh trống. |

### Cách chọn công cụ

- Với MST, CCCD, mã BHXH, số tiền và thuế suất, backend lấy giá trị từ câu hỏi. Model không được phép tự cung cấp mã cá nhân, tài khoản, URL hoặc câu lệnh. Dữ liệu từ API được trả trực tiếp. Nguồn tra MST cá nhân phụ thuộc cấu hình của đơn vị.
- Với câu hỏi đơn chưa rõ ở chế độ Tự động, bộ chọn nhận câu hiện tại. Chỉ khi hỏi tiếp về tài liệu, hệ thống mới kèm chủ đề ngắn của lượt tra gần nhất còn hiệu lực. Bộ chọn có thể đề nghị một trong 10 cách xử lý gồm chỉ đường, lọc doanh nghiệp, thống kê tệp cá nhân, xem hạn mức, tra tài liệu, tra BHXH, tính VAT, tìm mẫu hóa đơn, kiểm tra khả năng tra hóa đơn và chat. Yêu cầu ngoài danh sách, gọi nhiều hàm cùng lúc hoặc sai tham số sẽ dùng quy tắc dự phòng. Các yêu cầu đến Gateway vẫn được tính token riêng trong cùng một lượt chat.
- Với tài liệu, tìm từ khóa và tìm vector dùng chung điều kiện phân quyền. Hệ thống kết hợp thứ hạng, kiểm tra lại nguồn và trả trích dẫn. Khi câu hỏi nối tiếp cần chi tiết mới, hệ thống tìm lại tài liệu theo chủ đề. Chưa đủ căn cứ thì hỏi lại. Kết quả phụ thuộc cách diễn đạt và chất lượng kho.
- Tính VAT dùng một khoản VND và mức 0%, 5%, 8% hoặc 10% do người dùng nhập. Mặc định số tiền chưa thuế, nếu yêu cầu tách hoặc nói đã gồm VAT thì tính ngược. Giao diện nêu giả định và cảnh báo lệch làm tròn khi cần. Không quyết định thuế suất áp dụng cho người dùng.
- Mẫu hóa đơn và báo giá lấy từ album INV-004, hiển thị tối đa 5 dòng. Chưa nối nhà cung cấp để kiểm tra hóa đơn thật hay TK01. Không có thao tác ghi, ký, nộp hoặc phát hành từ chatbot.

### Ví dụ để kiểm tra

- “Tính năng mẫu hóa đơn ở đâu?” trả đường dẫn Hóa đơn → Album mẫu hóa đơn và báo giá (`/einvoice`) kể cả khi album trống. “Tìm mẫu hóa đơn MISA” vẫn tìm trong album (INV-004).
- “Tôi đã lưu bao nhiêu file rồi?” đếm tệp cá nhân đang lưu của chính tài khoản đăng nhập trong mọi thư mục. Mỗi tệp tính một lần, không cộng phiên bản, tệp dùng chung, tệp đang tải, đã hủy hoặc đang xóa vĩnh viễn. Ghi số tệp tạm và tệp trong thùng rác riêng, kèm liên kết Tệp của tôi (`/library?tool=personal`, LIB-006). Không đọc tên hay nội dung tệp. Câu hỏi và số liệu này không đưa vào lịch sử gửi cho mô hình. Đây là truy vấn thống kê tại chỗ, không lập chỉ mục tài liệu cá nhân.
- “MST là gì?” dùng chat. Ở chế độ Tự động, “Tra MST doanh nghiệp” yêu cầu mã. Khi có mã 10 chữ số hoặc mã chi nhánh dạng 10 số-xxx, backend tra trực tiếp bằng BusinessLookup. Nếu kết quả đã có trong 24 giờ, trả từ bộ nhớ đệm và ghi rõ nguồn. Nếu chưa có, gọi VietQR. Không dùng mô hình để đoán tên doanh nghiệp hay tình trạng hoạt động.
- “Tra cứu MST” kèm danh sách xuống dòng hoặc phân cách bằng dấu phẩy, dấu chấm phẩy hay khoảng trắng được tính một lượt hỏi. Tra lần lượt tối đa 10 mã doanh nghiệp khác nhau, giữ thứ tự và bỏ trùng. Quá giới hạn thì yêu cầu chia nhóm. Mã không tìm thấy hoặc lỗi dịch vụ được báo riêng, tiếp tục với mã khác.
- Sau yêu cầu tra MST, kế toán gửi riêng mã tiếp theo trong cùng hội thoại để tra tiếp, kể cả khi tin trước đã có mã. Dãy số đứng riêng chưa có ngữ cảnh thì hỏi rõ loại mã trước khi tra. Không chuyển CCCD 12 số sang VietQR. Chế độ Chat thường và Tài liệu nội bộ không tự gọi VietQR.
- “Tra MST cá nhân” nhận mã 10 số hoặc CCCD 12 số. Cần cấu hình nguồn tra cá nhân riêng. Khi chưa có, trợ lý báo rõ. V20 đánh dấu các lượt tra cá nhân mới để loại khỏi lịch sử và tóm tắt gửi đến Gateway. Không áp dụng hồi tố cho lịch sử cũ hoặc dữ liệu tự nhập trong Chat thường.
- “Mã cơ quan BHXH phường … tỉnh …” dùng danh mục TAX-005. Khi kết quả chưa duy nhất, trợ lý hỏi thêm địa bàn. Không suy đoán mã.
- “Quy trình tạm ứng nội bộ” tìm bằng từ khóa và vector nếu có. Chỉ Admin được tra tệp nội bộ giới hạn quyền. Tệp riêng và thùng rác bị loại. Khi thu hồi nguồn giữa lúc trả lời, hệ thống chặn phần tiếp theo, ẩn nội dung dở dang và loại khỏi ngữ cảnh. Nội dung đã đọc trước thu hồi không thể thu lại.

API chat nhận thêm trường tùy chọn `mode` với giá trị `AUTO`, `INTERNAL`, `GENERAL`. Client cũ vẫn có thể gửi `useKnowledge`. Chỉ có các tra cứu đọc được cài đặt sẵn. Ở chế độ Tự động, một tin có thể kết hợp tối đa ba yêu cầu độc lập về tệp cá nhân, hạn mức và VAT. Chuỗi tra MST doanh nghiệp, lọc và chuẩn bị Excel vẫn có quy trình riêng. Không cho mô hình tự chọn API bất kỳ hoặc tự thay đổi dữ liệu. Độ chính xác truy xuất và trả lời cần được nghiệm thu trên kho và Gateway thực tế.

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

## Đặc tả nghiệp vụ

Ba mã sau được theo dõi riêng với [38 mã MVP](../requirements/MVP-Scope.md).

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| AI-001 | **Trích xuất thông tin từ giấy tờ theo xác nhận người dùng.** Kế toán chọn ảnh hoặc PDF ĐKKD, giấy tờ tùy thân, hóa đơn hoặc hợp đồng, xem nội dung và đồng ý gửi tài liệu tới dịch vụ AI đã cấu hình. Hệ thống kiểm tra tệp, trích xuất các trường có thể đọc, để trống trường không chắc chắn và trả kết quả cho người dùng xem/sửa trước khi áp dụng vào biểu mẫu. Tài liệu chỉ xử lý tạm, không tự lưu vào kho. | Sai định dạng, dung lượng, số trang hoặc nội dung tệp bị chặn an toàn. Kết quả JSON được kiểm tra; dữ liệu người dùng đã nhập không bị ghi đè. Có thể sửa, hủy hoặc thử lại. Có thể hỏi tiếp trong trình xem rồi chuyển các trường sang Biểu mẫu. Người dùng chọn nguồn, kiểm tra đề xuất và xác nhận trước khi điền. |
| AI-002 | **Trò chuyện riêng với trợ lý.** Kế toán hoặc Admin đã đăng nhập mở Trợ lý, tạo cuộc trò chuyện, gửi câu hỏi tiếng Việt tối đa 4.000 ký tự, nhận phản hồi từng phần và có thể dừng. Khi hỏi tiếp, hệ thống dùng ngữ cảnh cuộc trò chuyện hiện tại. Người dùng xem lại, xóa cuộc trò chuyện và xem số lượt còn lại trong ngày. Mỗi lần gửi câu hỏi mới dùng một lượt, kể cả khi hỏi tiếp. Xem [quy tắc tính lượt](#han-muc-ai). | Gửi câu rỗng hoặc vượt giới hạn bị chặn. Mở lại đúng cuộc trò chuyện của mình. Câu hỏi tiếp nối hiểu đúng chủ đề, cuộc mới không mang theo chủ đề cũ. Dừng hoặc mất kết nối hiện rõ trạng thái dang dở. Gửi lại cùng yêu cầu không trừ lượt hai lần. |
| AI-003 | **Trả lời có căn cứ theo quyền.** Người hỏi mô tả vấn đề, chọn nguồn hoặc để tự động. Trợ lý tìm bài hướng dẫn LIB-005 theo nội dung, tra danh mục TAX-005 khi cần mã BHXH, trả lời kèm nguồn có thể mở. Admin chọn bài được dùng và xem tình trạng cập nhật. | Mỗi kết luận có căn cứ đúng phiên bản và người hỏi mở được. Mã trùng địa bàn phải hỏi lại, mã có số 0 đầu phải giữ nguyên. Thiếu dữ liệu thì nói rõ. Nguồn bị rút, xóa hoặc mất quyền không xuất hiện trong câu trả lời, gợi ý, đoạn trích hoặc lịch sử. |

OCR hỗ trợ điền mẫu từ cả bốn loại tài liệu. Với hóa đơn hoặc hợp đồng, mỗi lần đọc một ảnh hoặc PDF. Chưa hỗ trợ duyệt web hay tự động nộp hồ sơ. Tệp Excel chỉ tạo sau khi người dùng xác nhận.

## Lộ trình nâng cấp chatbot · AI-002 và AI-003

<details>
<summary>Chi tiết các đợt triển khai và giới hạn kỹ thuật</summary>

- **Đợt 1 (đã gộp `main`, chờ nghiệm thu):** Danh mục chức năng `AccOfficeCatalog` theo quyền, điều hướng SPA trên `/ai` và chatbot nổi, báo rõ chức năng chưa triển khai và lỗi VietQR ngoài.
- **Đợt 2 (đã gộp `main`, chờ nghiệm thu):** Tập kết quả có cấu trúc (`ai_conversation_results`, V23), bộ lọc doanh nghiệp AND/OR/NOT, theo dõi thiếu dữ liệu/mã lỗi, thống kê tệp cá nhân theo ngày giờ Việt Nam và phần mở rộng cụ thể.
- **Đợt 3 · D3.1.** Khi kế toán ghi số lượng MST trong yêu cầu tra cứu và xuất Excel, trợ lý đối chiếu với số mã khác nhau trước khi lọc. Nếu số lượng không khớp hoặc ngoài khoảng 1–10, trợ lý hỏi lại và giữ nguyên kết quả trước đó. Bộ điều phối công cụ `com.accoffice.ai.orchestrator` (giới hạn 4 bước, timeout 30s, phân loại nguồn dữ liệu và bảo vệ định danh cá nhân/số điện thoại/tệp cá nhân trước khi lập kế hoạch), dịch vụ xuất Excel tạm `com.accoffice.ai.export` (V24 `ai_exports`, Apache POI `.xlsx`, giữ số 0 đầu dạng text, chống Formula Injection, xác nhận/hủy trước khi tạo file, idempotent chống bấm trùng, kiểm tra lại quyền khi tải xuống, dọn định kỳ). Word/PDF chờ mẫu được duyệt.
- **Đợt 4 · D4.1.** Tại trang AI hoặc cửa sổ nổi, chọn **Tra văn bản**, ngày áp dụng, một nguồn được phép và cụm từ như “Điều 2”. Bấm **Đồng ý và tra cứu** để tìm trong nguồn đó một lần. Mở đoạn nguồn để đọc toàn bộ đoạn sau khi hệ thống kiểm tra lại quyền. Kết quả là trích dẫn nội bộ kèm mốc kiểm tra. Chưa có diễn giải câu hỏi tự do, đối chiếu cổng pháp luật bên ngoài hoặc phân tích tệp cá nhân.
- **Quản trị phiên bản.** Trong Kho tài liệu cho AI, Admin chọn **Hiệu lực** trên từng bản đã nạp, nhập cùng mã nhóm cho các phiên bản, ngày bắt đầu và ngày cuối nếu có. Tính cả hai ngày biên. Khi hai bản cùng hiệu lực trong phạm vi được xem, hệ thống chặn chọn nhóm đó. Nguồn chưa gắn ngày vẫn dùng để tìm nội dung, luôn kèm cảnh báo chưa xác minh hiệu lực. Gỡ mốc chỉ bỏ thông tin ngày. Tắt quyền AI để thu hồi nguồn. Sau khi đổi nội dung hoặc tắt nguồn cần duyệt lại mốc hiệu lực.
- **Đợt 4 · D4.2.** Tại biểu tượng chuông của trợ lý, từng người bật hoặc bỏ chọn Excel mặc định. Khi bật, chế độ Tự động nhận câu “Xuất kết quả vừa lọc” và giữ bước xác nhận. Yêu cầu chỉ định định dạng khác vẫn theo định dạng đã nhập. Chỉ lưu lựa chọn chủ động.
- **Nhắc hạn trong ứng dụng.** Tại chuông, chọn văn bản đang có hiệu lực với ngày kết thúc đã được duyệt, chọn giờ Việt Nam từ hôm nay đến hết ngày cuối. Mốc đã qua trong ngày hiện ngay. Mỗi tài khoản có một lịch cho mỗi nguồn, có thể sửa hoặc tắt. Khi trợ lý đang mở, chuông kiểm tra khi hiện lại trang và mỗi phút, hiển thị số lịch đến hạn cho đến hết ngày hiệu lực. Hệ thống kiểm tra quyền khi đọc, ẩn nguồn không còn quyền hoặc trùng hiệu lực và hủy lịch khi tắt nguồn hay đổi mốc. Chưa có nhắc hạn nộp thuế, hợp đồng hoặc gửi qua kênh bên ngoài.



</details>

| Đợt và mã | Đặc tả | Kết quả cần bàn giao |
|---|---|---|
| 1 · AI-002, AI-003 | **Tìm chức năng và kiểm chứng câu trả lời.** Kế toán hoặc Admin hỏi bằng tên, từ viết tắt hoặc mục đích. Trợ lý phân biệt hỏi đường, hỏi cách làm và yêu cầu tra dữ liệu. Nếu nhiều chức năng phù hợp, người dùng chọn trước khi đi tiếp. | Hiện tên mục, đường đi trên menu, liên kết mở đúng màn hình được phép và hướng dẫn có nguồn nếu có. Nêu rõ khi chưa triển khai, chưa có dữ liệu hoặc tra cứu thất bại. |
| 2 · AI-002, AI-003 | **Hỏi tiếp và thống kê dữ liệu thực.** Người dùng lọc danh sách doanh nghiệp vừa tra theo địa chỉ hoặc hỏi số tệp cá nhân theo ngày tải lên và loại tệp. Trợ lý xác định tập dữ liệu, hỏi lại khi thiếu điều kiện và áp dụng bộ lọc. | Hiện số lượng, tiêu chí, thời điểm và nguồn. Phân biệt kết quả rỗng với thiếu dữ liệu. Cho phép lọc tiếp trong cùng cuộc trò chuyện. |
| 3 · AI-002 | **Kết hợp công cụ và xuất tệp.** Người dùng yêu cầu tra cứu, lọc và xuất kết quả. Trợ lý hiển thị số dòng, trường dữ liệu, lỗi từng phần và định dạng để người dùng xác nhận trước khi tạo tệp. | Ưu tiên Excel. Word và PDF theo mẫu được duyệt sau. Chỉ báo thành công khi tệp có thể tải theo quyền. Không tự ghi vào kho, gửi cho người khác hay sửa dữ liệu gốc. |
| 4 · AI-002, AI-003 | **Phân tích tài liệu và tra cứu văn bản pháp luật.** Người dùng chọn tài liệu được phép, xác nhận phạm vi xử lý hoặc hỏi quy định tại một ngày cụ thể. Trợ lý đối chiếu đoạn liên quan với nguồn được duyệt. | Dẫn trang hoặc điều khoản, liên kết nguồn, ngày hiệu lực và thời điểm kiểm tra. Tách nhận xét khỏi trích dẫn. Báo rõ nếu chưa xác minh được hiệu lực. |
| 4 · AI-002 | **Ghi nhớ tùy chọn và nhắc hạn.** Người dùng chủ động lưu định dạng xuất mặc định hoặc chọn hồ sơ, mốc hạn và thời điểm muốn nhận nhắc. | Cho xem, sửa, xóa tùy chọn và tắt nhắc. Chỉ nhắc khi còn quyền và có ngày hạn xác thực. Không tự lưu nội dung hội thoại làm sở thích. |
| 5 · AI-002 | **Chọn công cụ và hiểu câu hỏi tiếp.** Trong chế độ Tự động, kế toán hoặc Admin hỏi số tệp, thu hẹp theo ngày và định dạng, lọc tiếp các doanh nghiệp đã tra hoặc xem lượt hỏi còn lại. | Kết quả lấy theo tài khoản và hội thoại. Câu hỏi xem hạn mức tính một lượt chat, gồm số đã dùng, đang giữ và còn lại trong ngày theo giờ Việt Nam. |
| 5 · AI-003 | **Tìm lại tài liệu khi thiếu căn cứ.** Nếu từ khóa do bộ chọn đề nghị không có nguồn hợp lệ, thử lại bằng nguyên văn câu hỏi. | Tối đa hai lần tìm theo quyền, mỗi lần tối đa năm đoạn. Không tìm lại nếu dừng, truy vấn tương đương hoặc dùng chế độ thủ công. |
| 6 · AI-002 | **So sánh VAT trong chat Tự động.** Kế toán nhập một khoản VND và yêu cầu so sánh hai mức thuế khác nhau. Hỏi tiếp “Còn 10%?” để tính lại trên giá nhập ban đầu. | Hiện trước thuế, VAT, tổng từng phương án và chênh lệch phương án hai trừ một. Không đề xuất thuế suất. |
| 7.1 · AI-001 | **Đọc hóa đơn trong Biểu mẫu.** Kế toán chọn Hóa đơn, xem trước một ảnh hoặc PDF và xác nhận gửi OCR. | Hiện số, ký hiệu, ngày, tên và MST hai bên, tiền trước thuế, VAT và tổng để kiểm tra. Ô không đọc được để trống. |
| 7.2 · AI-001, AI-002 | **Đọc chứng từ trong chat.** Trên trang AI hoặc chat nổi, chọn Đọc chứng từ, đính kèm một ảnh hoặc PDF, xem trước và xác nhận gửi OCR. Chọn tự nhận diện hoặc chỉ định hóa đơn, hợp đồng, ĐKKD, giấy tờ tùy thân. | Trả thông tin theo loại, giữ nguyên số và ngày. Khi không xác định được, yêu cầu chọn lại. Hỏi tiếp theo trường trong phiên xem. Không tự lưu hoặc đưa nội dung vào lịch sử chat. Chỉ tra VietQR sau khi người dùng chọn mã doanh nghiệp. |
| 7.3 · AI-002 | **Hỏi tiếp về chứng từ.** Kế toán hỏi tên bên bán, MST của họ, chuyển sang bên mua hoặc hỏi các trường hợp đồng, giấy tờ. | Trình xem trên hai khung chat giữ tối đa 10 lượt gần nhất và bên đang hỏi trong bộ nhớ. Trả theo trường OCR, hỏi rõ khi mơ hồ, không suy đoán hay gửi câu hỏi ra ngoài. |
| 8 · AI-001, TAX-001, TAX-004 | **Đối chiếu.** Kế toán xác nhận tra riêng từng MST doanh nghiệp, so tên và mã với VietQR. Kiểm tra tổng tiền trên hóa đơn VND, chọn thuế suất nếu hóa đơn có một mức. | Báo khớp, lệch hoặc thiếu dữ liệu theo từng phép kiểm tra. Chọn 0%, 5%, 8% hoặc 10% theo bản gốc để kiểm tra số học. Làm tròn VAT đến đồng, nửa đồng làm tròn ra xa số 0. Người dùng quyết định mức thuế và xác minh cảnh báo với bản gốc. |
| 9 · AI-001, DOC-004 | **Điền mẫu từ chứng từ.** Trong Biểu mẫu, kế toán chọn mẫu và đọc chứng từ hoặc chuyển trường vừa đọc từ chat. Xem trước nguồn và ô đích, chỉnh hoặc bỏ chọn rồi xác nhận. | Chỉ điền ô còn trống chưa sửa, không tự lưu, xuất tệp hoặc ghi đè dữ liệu. Giữ số 0 đầu và phân biệt đúng các bên. Dữ liệu chuyển từ chat chỉ gồm các trường vừa đọc, không kèm tệp. Xóa phần chờ sau khi áp dụng, hủy, rời trang hoặc hết 5 phút. |
| 10 · AI-003 | **Tìm đúng đoạn hướng dẫn.** Kế toán hỏi bằng chữ viết tắt hoặc tên đầy đủ, ví dụ MST và mã số thuế. Khi bài dài, xem đoạn trích có từ khóa để đối chiếu ngay. | Ưu tiên cụm từ và tiêu đề phù hợp, chọn đoạn tối đa 700 ký tự có nhiều từ khóa gần nhau. Giữ nguyên dấu, nguồn và phiên bản. Chỉ dùng nguồn có quyền đọc. |
| 11 · AI-002 | **Kết hợp các yêu cầu tại chỗ.** Ở chế độ Tự động, kế toán có thể đếm tệp cá nhân, xem hạn mức hôm nay và tính VAT trong một tin. Tách từng việc bằng “rồi”, “sau đó” hoặc dấu chấm phẩy. | Thực hiện theo thứ tự, tối đa ba việc độc lập. Một tin dùng một lượt chat. Không chuyển dữ liệu cá nhân sang mô hình, không tự gửi ra ngoài hay ghi dữ liệu. Yêu cầu lẫn thao tác chưa hỗ trợ cần tách riêng. |
| 12 · AI-002 | **Hỏi tiếp về doanh nghiệp.** Sau khi tra danh sách MST, hỏi “Những thằng nào ở Hà Nội?”, “Bỏ mấy thằng ngừng hoạt động đi”, “Còn bao nhiêu công ty?” hoặc quay về danh sách gốc. | Dùng kết quả còn hạn của đúng người và hội thoại. Lọc tiếp trên tập vừa lọc, không gọi lại VietQR. Yêu cầu nêu lại chủ đề sau khi chuyển sang việc khác. |
| 13 · AI-002 | **Chọn nhiều công cụ.** Trong Tự động, khi câu hỏi ghép chưa rõ, mô hình có thể đề xuất thứ tự đếm tệp cá nhân, xem hạn mức và tính VAT. | Máy chủ đối chiếu từng ý với câu gốc. Chỉ thực thi tối đa ba bước đọc được phép. Không nhận tài khoản, số tiền hoặc tham số truy vấn do mô hình cung cấp. Câu đã rõ tiếp tục xử lý tại chỗ. |
| 14 · AI-002 | **Phân tích tệp tại máy.** Mở kẹp giấy trong chat, chọn một hoặc hai tệp XLSX, DOCX, PDF có văn bản hoặc TXT. Tìm nội dung, xem vị trí, thống kê và so sánh dữ liệu. | Đọc trong trình duyệt, không gửi tệp lên máy chủ, không lập chỉ mục hay chạy công thức. Đóng trình xem để xóa dữ liệu tạm. PDF ảnh cần dùng luồng OCR riêng. |

### Phạm vi đợt 12–14

- **Đợt 12** dùng danh sách MST của chính người dùng trong cùng hội thoại. Với câu hỏi ngầm nhắc lại danh sách, lượt ngay trước phải là một lượt tra hoặc lọc doanh nghiệp đã hoàn thành. Khi đếm có kèm tiêu chí, lọc trước khi đếm. Tách mã lỗi và dòng thiếu dữ liệu. Khôi phục tập gốc không gia hạn kết quả.
- **Đợt 13** chỉ áp dụng cho Tự động. Có thể nối các việc bằng “rồi”, “sau đó”, dấu chấm phẩy hoặc “và” khi các ý độc lập. Với câu ghép có ý chưa rõ về kho tệp hoặc hạn mức, bộ chọn nhận phần chưa rõ và nhãn công việc cho phần đã biết. Không kèm lịch sử, danh sách tệp hoặc số tiền VAT đã nhận diện. Ví dụ “Tình hình lưu trữ nhé rồi tính VAT 8% cho 1 triệu”. Một lần gọi chọn công cụ có thể phát sinh token. Không tính thêm lượt chat cho từng bước.
- **Đợt 14** chọn Đọc chứng từ → Phân tích tệp trong trang AI hoặc cửa sổ nổi. Chọn một hoặc hai tệp XLSX, DOCX, PDF có văn bản hoặc TXT, tối đa 5 MB mỗi tệp. Chọn Đọc tệp, tìm từ khóa không dấu, hỏi số dòng, số trang, tổng theo cột hoặc xem phần trùng và khác. Trình đọc chỉ tìm và thống kê nội dung đã trích xuất, không gọi mô hình hay tự diễn giải văn bản. Đổi tệp, đặt lại hoặc đóng để bỏ kết quả.
- Trình đọc lấy tối đa 100 trang PDF, 2.000 đoạn Word, 5.000 dòng văn bản, 200.000 ký tự tìm kiếm mỗi tệp. Excel hỗ trợ tối đa 20 trang tính, 128 cột, 3.000 dòng dữ liệu mỗi trang và 5.000 dòng toàn tệp. Phần bị cắt có cảnh báo. Dòng đầu làm tiêu đề, công thức chỉ lấy giá trị đã lưu. Tổng cột có thể bao gồm cả dòng cộng sẵn. Khi so sánh, cộng theo tên cột trên các trang tính, so nội dung theo tập các dòng khác nhau sau khi bỏ dấu và chuẩn hóa chữ hoa, chữ thường. Kiểm tra lại trước khi dùng số liệu.
- **API** giữ nguyên giao thức chat và sự kiện tiến trình. Máy chủ chỉ nhận một hàm `plan_reads` với danh sách hai hoặc ba tên trong `personal_files`, `my_usage`, `vat`. Tên, thứ tự và phạm vi phải phù hợp với từng phần câu hỏi. Đề xuất sai trả lời yêu cầu tách tin. Không mở API chạy lệnh tùy ý. Phân tích tệp không có API tải lên. OCR là luồng riêng có xác nhận.

### Phạm vi đợt 10 và 11

- Đợt 10 hỗ trợ MST, CCCD, BHXH, GTGT, TNCN và TNDN. Ghép từ viết tắt với cụm đầy đủ khi tìm và xếp hạng. Giữ nguyên nội dung đã lập chỉ mục. Khi đoạn dài, ưu tiên phần ngắn nhất chứa nhiều từ khóa khác nhau rồi lấy thêm văn cảnh hai bên. Nếu không có từ trùng, dùng phần đầu. Không cần lập chỉ mục lại.
- Đợt 11 nhận từng việc đã nêu đủ thông tin trong chính câu đó. Ví dụ “Đếm tệp PDF của tôi rồi xem tôi còn bao nhiêu lượt AI; tính VAT 8% cho 1 triệu”. Mỗi việc dùng đúng tài khoản đăng nhập. Điều kiện lọc và số tiền không truyền giữa các bước. Kiểm tra phạm vi trước khi chạy, kiểm tra lệnh dừng giữa các bước, gửi tiến trình qua sự kiện có sẵn. Không đưa tin kết hợp vào lịch sử gửi mô hình.
- API và dữ liệu lưu trữ giữ nguyên. Không tự gọi nhiều hàm do mô hình đề xuất. Chưa hỗ trợ chuỗi tự do giữa các nguồn khác hoặc tác vụ ghi dữ liệu.

### Đợt 5 · Phạm vi đã làm

1. Với câu hỏi rõ, ưu tiên xử lý trực tiếp. Khi cần gọi mô hình, chỉ nhận một tên hàm hợp lệ và đối số đúng lược đồ. Không nhận ID tài khoản, đường dẫn API hoặc ID hội thoại do mô hình đề xuất. Với DeepSeek, bước chọn hàm tắt chế độ suy luận để dành giới hạn 180 token cho tên hàm và đối số. Bước tạo câu trả lời giữ nguyên cấu hình.
2. Bộ lọc tệp được dựng lại từ tối đa sáu lượt liên tiếp đã hoàn thành trong 15 phút gần nhất, trong cùng ngày Việt Nam. Đổi ngày giữ loại tệp, đổi loại giữ ngày. Đổi chủ đề hoặc cuộc trò chuyện sẽ ngắt chuỗi. Số lượng được đếm lại theo dữ liệu hiện tại. Câu hỏi và kết quả tệp, hạn mức được loại khỏi lịch sử gửi cho mô hình. Nếu phải chọn hàm, mô hình có thể nhận câu hỏi hiện tại trước khi biết công cụ cần dùng.
3. Với doanh nghiệp, tiếp tục dùng tập kết quả còn hạn của chính hội thoại. Chuỗi tra MST, lọc và xuất Excel vẫn cần xác nhận khi tạo tệp. Đợt này chưa hỗ trợ tự lập chuỗi hành động tùy ý, ghi tệp hay thay đổi quyền.
4. Không có API hoặc migration mới. Cả hai khung chat dùng luồng SSE hiện có. Mục **Tự động** có gợi ý xem lượt hỏi và đếm PDF. Hạn mức theo tháng và hạn mức của tài khoản khác nằm ngoài phạm vi tra cứu này.

### Quy tắc chung cho các đợt

- **Danh mục điều hướng.** Mỗi mục cần có mã, tên và từ đồng nghĩa, vị trí menu, đường dẫn, điều kiện truy cập, tình trạng triển khai và hướng dẫn nếu có. Đối chiếu danh mục với menu và quyền thực tế mỗi khi thêm, đổi hoặc ẩn chức năng. Mã có trong SRS chưa đủ để kết luận màn hình đã dùng được.
- **Nguồn và hành động.** Phân biệt dữ liệu AccOffice, API ngoài, bộ nhớ đệm, tài liệu nội bộ và kiến thức chung của mô hình. Chỉ khẳng định đã tra, đã mở hay đã tạo tệp khi có kết quả tương ứng. Khi lỗi, nói bước nào thất bại và phần nào vẫn dùng được. Không biến lỗi thành số 0 hoặc tự điền dữ liệu thiếu.
- **Phạm vi hội thoại.** Tách kết quả có cấu trúc theo tài khoản và cuộc trò chuyện, kèm nguồn, thời điểm, bộ lọc và trạng thái từng dòng. Kiểm tra lại quyền và độ mới trước mỗi lần dùng. Nếu hết hạn, đề nghị tra lại. Khi xóa cuộc trò chuyện, xóa cả kết quả đi kèm. Không dùng bản tóm tắt làm nguồn số liệu.
- **Quyền và chế độ.** Giữ giới hạn của Tài liệu nội bộ và Chat thường kể cả khi hỏi tiếp. Backend kiểm tra từng bước, kể cả tải tệp và gửi nhắc. Không tiết lộ tên mục, số liệu hoặc đường dẫn ngoài quyền. Không gửi dữ liệu chỉ xử lý tại chỗ cho mô hình. Việc chọn tệp để phân tích không tự cấp quyền lập chỉ mục.
- **Chi phí.** Ưu tiên xử lý tại chỗ cho câu rõ nghĩa. Chỉ dùng lại dữ liệu còn hiệu lực và đúng quyền. Giới hạn lịch sử theo chủ đề, tóm tắt khi cần và chọn mô hình theo độ phức tạp. Đo số lần gọi, token, thời gian và độ chính xác trên cùng bộ câu hỏi trước và sau thay đổi. Áp dụng [quy tắc tính lượt](#han-muc-ai) cho toàn bộ chuỗi xử lý một tin.

### Tình huống nghiệm thu theo đợt

| Ca | Thao tác và dữ liệu thử | Điều kiện đạt |
|---|---|---|
| D1.1 | Hỏi “Mẫu hóa đơn ở đâu?” khi album trống, sau đó “Tìm mẫu hóa đơn MISA”. Thử lại với tài khoản thiếu quyền. | Câu đầu dẫn đến album, câu sau tìm dữ liệu. Tài khoản thiếu quyền không nhận liên kết hoặc dữ liệu bị giới hạn. |
| D1.2 | Hỏi một chức năng chưa triển khai. Sau đó giả lập VietQR hết thời gian chờ và không có dữ liệu đệm. | Phân biệt chưa hỗ trợ với lỗi tra cứu. Không bịa đường dẫn, doanh nghiệp hoặc tuyên bố đã tìm trên web. |
| D2.1 | Tra 5 MST thử, trong đó 2 địa chỉ ở Hà Nội, 2 ở nơi khác, 1 mã lỗi. Hỏi “Trong số đó công ty nào ở Hà Nội?” rồi lặp lại ở cuộc trò chuyện mới. | Trả đúng 2 trong 4 mã tra thành công và nêu riêng 1 mã lỗi. Cuộc mới yêu cầu cung cấp danh sách. |
| D2.2 | Hỏi “Hôm nay tôi đã tải lên bao nhiêu file PDF?” với 2 PDF đã lưu hôm nay theo giờ Việt Nam, 1 PDF hôm qua, 1 tệp Word, 1 PDF tạm và 1 PDF của người khác. | Trả 2, nêu khoảng ngày và phạm vi Tệp của tôi. Đổi tài khoản không thấy kết quả cũ. Nếu không xác định được ngày tải lên thì báo thiếu dữ liệu. |
| D3.1 | Từ D2.1 yêu cầu “Xuất các công ty vừa lọc ra Excel”. Thử xác nhận, hủy và thu hồi quyền trước khi tải. | Tệp hợp lệ có đúng 2 doanh nghiệp. Hủy thì không tạo tệp. Mất quyền thì không tải được. |
| D4.1 | Hỏi về một điều khoản trong tài liệu đã chọn và văn bản có hai phiên bản hiệu lực khác nhau. | Mở được đúng đoạn nguồn và chọn đúng phiên bản theo ngày hỏi. Thiếu nguồn thì nêu giới hạn xác minh. |
| D4.2 | Lưu tùy chọn Excel, bật nhắc hạn rồi tắt, xóa tùy chọn và thử thu hồi quyền hồ sơ. | Chỉ áp dụng tùy chọn đã lưu cho đúng tài khoản. Không nhắc sau khi tắt hoặc mất quyền. |
| D5.1 | Hỏi số tệp cá nhân, tiếp tục “Còn PDF?”, “Hôm qua thì sao?”, “Thế Word?”. | Lần cuối chỉ tính Word hôm qua. Mở cuộc mới không kế thừa bộ lọc. |
| D5.2 | Hỏi “Tôi còn bao nhiêu lượt hỏi?” và “Còn OCR?”. | Trả đúng các bộ đếm của tài khoản đang đăng nhập, có tính lượt đang giữ. |
| D5.3 | Sau khi tra danh sách MST, hỏi “Có bao nhiêu công ty ở Hà Nội?”. | Lọc trong tập vừa tra, không gọi lại VietQR. |
| D5.4 | Giả lập từ khóa không có kết quả hoặc tài liệu bị thu hồi. | Tra tối đa một lần nữa bằng câu gốc và kiểm tra lại nguồn. |
| D6.1 | “So sánh VAT 8% và 10% cho 1 triệu”, rồi “Còn 5%?” | Tổng lần lượt 1.080.000 và 1.100.000 đ, chênh 20.000 đ. Lượt sau tổng 1.050.000 đ. |
| D6.2 | “Tách VAT 10% từ 1.100.000 đ”, rồi “Còn 8%?” | Giữ tổng 1.100.000 đ. Trước thuế 1.018.519 đ, VAT 81.481 đ. |
| D6.3 | Thiếu căn cứ, nhiều khoản tiền, mức trùng hoặc ngoài danh sách | Hỏi lại. Chỉ dùng tối đa sáu lượt VAT thành công liên tiếp trong cùng hội thoại, trong 15 phút và cùng ngày Việt Nam. Đổi chủ đề hoặc gặp phép tính lỗi thì ngắt. |
| D7.1 | Chọn hóa đơn, thử gửi khi chưa đồng ý, rồi xác nhận đọc một tệp. | Chỉ gửi sau xác nhận. Giữ số 0 đầu và số tiền như trên hóa đơn. Không tự điền vào hợp đồng, lưu hồ sơ hay tra cứu ngoài. |
| D7.2 | Đổi tệp hoặc loại giấy tờ sau khi xem kết quả. | Xóa kết quả và xác nhận cũ. ĐKKD và giấy tờ tùy thân vẫn dùng luồng hiện tại. |
| D7.3 | Chọn một tệp trên cả hai khung chat. Đổi tệp hoặc loại, thử gửi trước và sau xác nhận. | Mỗi lần đọc dùng hạn mức OCR. Chỉ gửi sau xác nhận. Đổi lựa chọn xóa kết quả và xác nhận cũ. |
| D7.4 | Đọc hóa đơn rồi hỏi “Công ty bán hàng là ai?”. Đọc hợp đồng rồi hỏi số hợp đồng. | Trả đúng trường đã đọc ngay trên máy. Thiếu dữ liệu thì báo rõ. Với MST doanh nghiệp hợp lệ, chọn đúng bên rồi bấm tra VietQR. Chỉ gửi mã đã chọn qua TAX-004. Không gửi ảnh, số CCCD hoặc tự tra. Kết quả có thể lấy từ bộ nhớ đệm. |
| D7.5 | Thử chứng từ không nhận diện được, hết lượt, đóng khi đang đọc và mở lại. | Báo lỗi phù hợp, bỏ phản hồi cũ. Đóng trình xem, đổi hội thoại hoặc đăng xuất sẽ xóa dữ liệu tạm. |
| D7.6 | Hỏi “Ai bán?”, “MST của họ?”, “Còn bên mua?”, đổi tệp hoặc đóng. | Kế thừa đúng bên và nội dung vừa hỏi. Xóa ngữ cảnh khi đổi chứng từ. Không gọi OCR lần hai. |
| D8.1 | Đối chiếu hai bên, thử tên khác, mã thiếu hoặc sai định dạng, dịch vụ lỗi. | Không tự gọi VietQR. Chỉ so kết quả đúng bên đã chọn, không coi lỗi là khớp. |
| D8.2 | Tiền trước thuế 1.000.000, VAT 80.000, tổng 1.080.000, chọn 8%, sau đó thử sai số hoặc thiếu tiền. | Báo chênh lệch tổng và VAT riêng. Không tự gán thuế suất hoặc coi ô trống là 0. |
| D9.1 | Chọn mẫu, xem đề xuất, sửa, bỏ chọn và áp dụng. Thử hủy, đổi mẫu và trường đã sửa rồi xóa. | Chỉ cập nhật trường đã xác nhận còn đủ điều kiện. Không đưa dữ liệu vào URL hay bộ nhớ lâu dài. |
| D9.2 | Hủy chuyển, rời trang hoặc chờ quá 5 phút. | Xóa dữ liệu chờ chuyển. |
| D10.1 | Hỏi “MST” khi hướng dẫn ghi “mã số thuế” ở cuối đoạn dài, thử chiều ngược lại. | Trích đúng vị trí có nội dung liên quan. Không lấy nguồn bị thu hồi hoặc ngoài quyền. |
| D11.1 | Hỏi “Đếm tệp của tôi rồi cho biết còn bao nhiêu lượt AI”. Thêm phép tính VAT sau dấu chấm phẩy. | Kết quả đúng thứ tự trong một lượt, không gọi mô hình. |
| D11.2 | Thử thêm lệnh xóa hoặc vượt 3 việc. Thử Chat thường và Tài liệu nội bộ. | Không chạy chuỗi ngoài phạm vi. Hai chế độ thủ công giữ cách xử lý riêng. |
| D12.1 | Tra nhiều MST, lọc địa chỉ, loại doanh nghiệp ngừng hoạt động rồi đếm lại. Đổi chủ đề, đổi hội thoại hoặc để kết quả hết hạn. | Giữ đúng tập con và không dùng nhầm kết quả cũ. |
| D13.1 | Mô hình đề xuất hai việc hợp lệ. Thử đổi thứ tự, chèn ID, đổi tiền hoặc gọi chức năng ngoài quyền. | Chỉ chạy khi đủ điều kiện, một lượt chat, ghi nhận token bước chọn công cụ. |
| D14.1 | Mở hai tệp thử, tìm tiếng Việt không dấu, so số liệu, đổi tệp và đóng. Thử tệp hỏng, quá giới hạn và PDF ảnh. | Thấy kết quả kèm vị trí, báo rõ giới hạn, không gửi nội dung ra ngoài và không giữ kết quả cũ. |

### Tích hợp tra văn bản và nhắc hạn

**API D4.1 đã có, cần migration V25.** `GET /api/ai/documents?date=YYYY-MM-DD` liệt kê nguồn theo ngày và quyền. `POST /api/ai/documents/review` nhận `id, version, date, phrase, consent`, giới hạn 150 ký tự, tối đa 5 đoạn, so khớp cụm từ không phân biệt dấu. Khi mở lại, gửi lại yêu cầu để kiểm tra quyền, phiên bản và ngày. Chỉ dùng bài viết hoặc tệp chung và nội bộ đã được phép, đã lập chỉ mục. Không tạo chỉ mục mới, không gọi mô hình, không lưu câu hỏi vào lịch sử. Admin xem, lưu và gỡ mốc qua GET, PUT, DELETE tại `/api/admin/ai/documents/{id}`. DELETE cần tham số `version`. Mốc duyệt gắn với phiên bản nội dung.

D4.2 dùng V26. `GET /api/ai/preferences` trả tùy chọn và lịch còn quyền. `PUT /api/ai/preferences/excel?enabled=true|false` bật hoặc xóa tùy chọn. `PUT /api/ai/reminders/{id}` lưu lịch với `version, deadline, remindAt`. Dùng DELETE cùng đường dẫn để tắt. Tài khoản lấy từ phiên đăng nhập.

## Quyền và nguồn

| Tác nhân | Hỏi và xem nguồn | Quản lý |
|---|---|---|
| Chưa đăng nhập | Không truy cập | Không có |
| Kế toán (USER) | Bài hướng dẫn, tệp chung được chọn và được phép đọc, danh mục BHXH | Quản lý hội thoại, tùy chọn và lịch nhắc của mình |
| Quản trị (ADMIN) | Nguồn đã chọn mà Admin được phép đọc, kể cả tài liệu nội bộ hạn chế | Chọn hoặc rút nguồn, quản lý hiệu lực, nạp lại, xem thống kê và đặt hạn mức |

**Quyền đọc và quyền đưa vào chatbot là hai điều kiện riêng.** Bài mới mặc định chưa đưa vào chatbot. Khi Admin sửa nội dung, phiên bản cũ mất hiệu lực ngay, phiên bản mới chờ chọn lại. Xóa nguồn khỏi chatbot vẫn giữ bài gốc trong thư viện. Xóa bài gốc làm mọi phiên bản mất hiệu lực. Tệp nội bộ LIB-004 bị loại cả khi người hỏi là Admin trong đợt thử này.

## Nguồn Tệp của tôi · Giai đoạn sau thử nghiệm

<details>
<summary>Phương án chưa triển khai cho nội dung tệp cá nhân</summary>

Hiện trợ lý có thể đếm tệp của chính người hỏi theo ngày và loại. Tính năng này chỉ dùng thông tin tệp. Các bước dưới đây là phương án tương lai nếu cho phép đọc nội dung [Tệp của tôi](SRS-LIB-Personal.md).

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

</details>

## Màn hình và hành vi

- **Trợ lý** mở từ thanh công cụ, giữ nguyên tab đang làm. Cột trái có cuộc trò chuyện mới, lịch sử riêng và xóa có xác nhận. Trên điện thoại, lịch sử mở thành ngăn riêng. Chuyển tài khoản phải xóa trạng thái giao diện cũ.
- **Khung hỏi** có lựa chọn Tự động, Tài liệu nội bộ hoặc Chat thường. Hiện lượt còn lại, nhắc tránh nhập mật khẩu, CCCD và hồ sơ khách hàng. Enter gửi, Shift+Enter xuống dòng. Khi đang trả lời, nút gửi chuyển thành Dừng.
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

1. Mỗi tài khoản có hạn mức riêng theo ngày Việt Nam, dùng chung giữa trang AI, cửa sổ nổi và tất cả thiết bị. Xem [quy tắc tính lượt và token](#han-muc-ai).
2. Khi cuộc trò chuyện dài, tóm tắt chủ đề và lựa chọn của người dùng, giữ các lượt gần nhất trong giới hạn mô hình. Mỗi câu hỏi vẫn tra nguồn lại. Lịch sử, bản tóm tắt và câu trả lời trước không phải bằng chứng nghiệp vụ.
3. Xóa thủ công làm hội thoại không còn truy cập được ngay. Dọn hội thoại không hoạt động quá 180 ngày, gồm cả tóm tắt và trích dẫn đi kèm. Không dùng nội dung chat để huấn luyện. Chốt riêng thời gian lưu của bản sao lưu và nhà cung cấp trước khi dùng dữ liệu thật.

<a id="han-muc-ai"></a>

## Hạn mức lượt hỏi và token theo ngày

Admin đặt [mức mặc định và ngoại lệ](SRS-ADM.md#quan-tri-han-muc-ai). Mức chung là số lượt **mỗi tài khoản** được dùng. Khi một người hết lượt, những người khác vẫn dùng phần của họ. Admin cũng chịu hạn mức khi sử dụng trợ lý.

### Một lượt được tính thế nào?

| Thao tác hoặc kết quả | Lượt hỏi chat | Lượt OCR |
|---|---:|---:|
| Gửi một tin nhắn mới, kể cả tin có nhiều ý, hỏi tiếp hoặc bổ sung thông tin | 1 | 0 |
| Một tin được xử lý qua nhiều bước như chọn công cụ, gọi API, tìm tài liệu, soạn câu trả lời | 1 cho cả tin | 0 |
| Trợ lý chỉ tính VAT tại chỗ, hỏi lại để làm rõ hoặc thông báo thiếu nguồn | 1 | 0 |
| Mở lịch sử, đọc trích dẫn, đổi chế độ, tạo hoặc xóa cuộc trò chuyện, tải lại trang | 0 | 0 |
| Nhấn gửi trùng hoặc kết nối lại với cùng mã yêu cầu | Không trừ thêm | Không trừ thêm |
| Chủ động yêu cầu trả lời lại bằng mã yêu cầu mới | 1 | 0 |
| Gửi một yêu cầu OCR thành công | 0 | 1 |
| Dữ liệu không hợp lệ, thiếu quyền hoặc bị từ chối trước khi xử lý | 0 | 0 |

Các hàng mô tả từng tình huống độc lập. Ví dụ, người dùng hỏi cơ quan BHXH, trợ lý hỏi lại tỉnh và người dùng gửi “Hà Nội”. Tổng cộng **hai lượt hỏi**, dù hệ thống tra cứu nhiều lần. Giới hạn 4.000 ký tự áp dụng cho từng tin, độc lập với số lượt mỗi ngày.

### Giữ lượt và chốt kết quả

1. Máy chủ xác định tài khoản và ngày nhận yêu cầu theo Asia/Ho_Chi_Minh. Kiểm tra mã yêu cầu trùng trước khi giữ lượt. Còn lại = tối đa giữa 0 và (hạn mức − đã dùng − đang giữ). Kiểm tra và giữ một lượt trong cùng giao dịch để hai tab không cùng dùng lượt cuối.
2. Chốt một lượt khi phản hồi hoàn tất hoặc người dùng dừng sau khi đã nhận nội dung. Dừng trước nội dung đầu tiên, lỗi hạ tầng hoặc nguồn bị thu hồi khiến phản hồi bị hủy thì hoàn lượt. Dòng trạng thái đang xử lý chưa phải nội dung. OCR lỗi hoàn lượt OCR.
3. Mất kết nối không tự tạo yêu cầu mới. Máy chủ đối soát yêu cầu dang dở khi hết thời gian chờ, chốt hoặc hoàn đúng một lần. Yêu cầu qua nửa đêm vẫn ghi vào ngày đã giữ lượt. Lúc 00:00 bắt đầu ngày mới, không cộng dồn lượt dư.
4. Hai giao diện hiển thị rõ “Còn X/Y lượt hỏi hôm nay”, số đang xử lý và thời điểm làm mới. Cập nhật khi gửi, khi kết thúc và khi quay lại tab. Khi hết lượt, giữ bản nháp, cho đọc lịch sử, giải thích lý do và giờ mở lại. Nếu Admin tắt quyền hoặc đặt 0, hướng dẫn liên hệ Admin thay vì hẹn ngày mai.

### Ngân sách token chat

- Hạn mức lượt và ngân sách token được kiểm tra độc lập. Một tin chỉ dùng một lượt nhưng cộng token đầu vào và đầu ra của **tất cả** lần gọi mô hình chat cho tin đó, gồm chọn công cụ, tóm tắt, thử lại và tạo câu trả lời. Không cộng hai lần khi nhà cung cấp trả cả tổng và chi tiết. OCR và lập chỉ mục nền nằm ngoài ngân sách token chat.
- Trước từng lần gọi, giữ phần dự kiến cho đầu vào và đầu ra tối đa, kể cả khi nhiều hội thoại chạy đồng thời. Nếu không đủ, dừng trước lần gọi đó và hoàn lượt nếu chưa trả nội dung. Một thao tác hoàn toàn tại chỗ vẫn dùng được khi còn lượt hỏi và không cần gọi mô hình.
- Khi hoàn tất, đối soát số token thực dùng và giải phóng phần dư. Hoàn lượt hỏi không xóa chi phí token đã phát sinh. Nếu thiếu số liệu, giữ mức dự phòng và đánh dấu chờ đối soát. Nếu nhà cung cấp báo vượt dự phòng, ghi nhận chênh lệch, cảnh báo Admin và chặn lần gọi tiếp theo khi hết ngân sách. Hạn mức token không bảo đảm trần hóa đơn.
- Khi bật giới hạn, hiển thị token còn lại riêng với lượt hỏi. Nếu còn lượt nhưng thiếu token cho yêu cầu, nêu đúng nguyên nhân. Mức token mặc định cần được duyệt trước khi bật.

### Tình huống nghiệm thu

| Mã | Đặc tả | Kết quả cần đạt |
|---|---|---|
| T1 | Cấu hình thử 2 lượt. Hỏi một câu ở cửa sổ nổi rồi hỏi tiếp trên trang AI, sau đó gửi câu thứ ba. | Còn lần lượt 1 rồi 0. Câu thứ ba bị chặn trước khi gọi công cụ. Tài khoản khác còn 2 lượt. |
| T2 | Còn 1 lượt, hai tab đồng thời gửi hai mã khác nhau. Gửi lại mã đã được nhận. | Chỉ một yêu cầu được xử lý. Không giữ lượt lần hai hoặc phát sinh hai câu trả lời. |
| T3 | Thử dừng trước và sau nội dung đầu tiên, thử lỗi gateway, thử thu hồi nguồn khi đang trả lời. | Lần lượt tính 0, 1, 0, 0 lượt. Không còn lượt giữ treo. Token đã phát sinh được đối soát riêng. |
| T4 | Giữ lượt lúc 23:59, nhận kết quả lúc 00:01 giờ Việt Nam. | Ghi nhận vào ngày trước, ngày mới còn đủ hạn mức. |
| T5 | Một câu RAG cần hai lần gọi mô hình, ngân sách chỉ đủ cho lần đầu, chưa có nội dung. | Không gọi lần hai, hoàn lượt hỏi, ghi token lần đầu và báo thiếu ngân sách. |
| T6 | Hết lượt chat nhưng còn lượt OCR hoặc ngược lại. | Chỉ chặn chức năng đã hết lượt. Đổi chế độ tra cứu không cấp thêm lượt. |

## Hiện trạng và API

<details>
<summary>Đường dẫn tích hợp và xử lý lỗi</summary>

Mỗi thao tác dùng tài khoản từ phiên đăng nhập. Hạn mức chung, ngoại lệ và xem trước tác động được mô tả tại [Quản trị](SRS-ADM.md#quan-tri-han-muc-ai). Các tình huống T1–T6 vẫn chờ người dùng nghiệm thu.

| Đường dẫn hiện có | Mục đích |
|---|---|
| `POST /api/ai/ocr` | Nhận giấy tờ sau xác nhận. Trong chat, gửi một tệp với `AUTO_DOCUMENT` hoặc loại chỉ định. Trả `documentType` và `fields`. Hợp đồng dùng `CONTRACT`. |
| `GET /api/ai/health` · `GET /api/admin/ai/health` | Kiểm tra trạng thái kết nối AI. |
| `GET /api/admin/ai/overview` · `GET /api/admin/ai/usage` | Admin xem tổng quan và dữ liệu sử dụng. |
| `GET /api/ai/usage` | Xem mức ngày, phần đã dùng, đang giữ và thời điểm đặt lại. |
| `GET, POST /api/ai/conversations` | Liệt kê hoặc tạo cuộc trò chuyện. |
| `GET /api/ai/conversations/{id}/messages` · `PATCH, DELETE /api/ai/conversations/{id}` | Đọc tin, đổi tên hoặc xóa cuộc trò chuyện của mình. |
| `POST /api/ai/chat/stream` · `POST /api/ai/chat/stop` | Gửi câu hỏi hoặc dừng trả lời. |
| `GET /api/ai/knowledge/{messageId}/{citation}` | Mở nguồn sau khi kiểm tra lại quyền và phiên bản. |
| `GET /api/ai/conversations/{id}/exports` | Liệt kê kết quả xuất trong hội thoại. |
| `POST /api/ai/exports/{exportId}/confirm` · `POST /api/ai/exports/{exportId}/cancel` · `GET /api/ai/exports/{exportId}/download` | Xác nhận, hủy hoặc tải Excel còn hạn. |
| `GET /api/admin/ai/knowledge` · `PUT /api/admin/ai/knowledge/{sourceType}/{sourceRef}` · `POST /api/admin/ai/knowledge/{sourceType}/{sourceRef}/reindex` | Admin xem, chọn, rút hoặc nạp lại nguồn. |

Khi câu trả lời sử dụng lịch sử hoặc summary có nguồn, câu trả lời mới kế thừa provenance của các message thực tế đã đưa vào Gateway. Revoke/delete một nguồn làm vô hiệu hóa đệ quy nội dung kế thừa; bật lại nguồn không phục hồi các câu trả lời cũ. Đây là kiểm tra phía backend và áp dụng cả khi người dùng tắt RAG.

Các sự kiện trong luồng trả lời gồm `route`, `export`, `delta`, `done`, `error`, `duplicate`, `stopped` và `source_invalidated`. Sau `source_invalidated`, client xóa nội dung tạm và đồng bộ lịch sử; backend không lưu câu trả lời đó dưới trạng thái thành công.

Trước khi mở luồng, trả 400 nếu dữ liệu sai, 401 nếu hết phiên, 403 nếu thiếu quyền quản trị, 404 nếu không tìm thấy hoặc không sở hữu cuộc trò chuyện, 429 nếu hết lượt. Khi luồng đã mở, phát sự kiện lỗi cuối cùng kèm mã yêu cầu để truy vết. Không tự gửi lại câu hỏi khi kết nối bị ngắt.

</details>

## Những quyết định cần chốt trước khi thử với dữ liệu thật

- Ai chịu trách nhiệm chọn và kiểm tra lại bài sau mỗi lần sửa? Đề xuất Admin hiện tại.
- Có cho phép gửi câu hỏi và trích đoạn ra ngoài hạ tầng công ty không? Mặc định chỉ dùng dữ liệu giả lập khi chưa có quyết định.
- Cho phép lưu lịch sử bao lâu, giới hạn bao nhiêu lượt và chi phí tối đa mỗi tháng? Có cần chế độ không lưu lịch sử ngay từ đầu?
- Địa bàn BHXH lấy từ đợt nhập nào, ai xác nhận độ mới? Khi chưa rõ, chỉ ghi “Theo danh mục nội bộ”, không khẳng định là dữ liệu chính thức mới nhất.
