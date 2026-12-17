# Nghiên cứu RAG cho trợ lý AccOffice

17/12/2026 · Đề xuất kỹ thuật cho [AI-002 và AI-003](../srs/SRS-AI.md) · [Kế hoạch đo và kiểm thử](../testing/Acceptance-AI.md)

## Quyết định đề xuất

**Làm thử tính năng tìm nguồn trước khi đầu tư vào mô hình trả lời.** Dùng LIB-005 làm bộ tài liệu tiếng Việt, giữ TAX-005 là tra cứu dữ liệu có cấu trúc. Đo tìm từ khóa trước, sau đó so cùng bộ câu hỏi với tìm ngữ nghĩa và kết hợp hai cách. Chỉ đưa mô hình sinh vào khi đã tìm đúng đoạn và chứng minh được quyền truy cập. Chưa cần thêm một hệ quản trị dữ liệu riêng.

Ví dụ “USB ký số cắm rồi máy không thấy” có thể khớp bài “Khắc phục lỗi nhận diện Token” dù ít trùng từ. Ngược lại, mã lỗi `TK-017` và `TK-071` gần nhau về mặt chữ nhưng phải phân biệt tuyệt đối. Với “Mã BHXH của phường An Bình thuộc tỉnh nào?”, cần hỏi lại nếu trùng tên. Mỗi dạng câu hỏi cần một cách lấy bằng chứng khác nhau.

Theo [Lewis và cộng sự, RAG](https://arxiv.org/abs/2005.11401), có thể phối hợp mô hình sinh với bộ nhớ ngoài được truy xuất khi trả lời. Trong AccOffice, bộ nhớ ngoài là những đoạn bài đã chọn. **Tìm được đoạn liên quan chưa đảm bảo kết luận đúng.** Cần đánh giá riêng chất lượng tìm nguồn, mức độ câu trả lời bám nguồn và việc chặn dữ liệu không được phép.

**Ranh giới với kho cá nhân.** Xem [quyền chọn nguồn AI](../srs/SRS-AI.md) và [vòng đời tệp](../srs/SRS-LIB-Personal.md). Khi thử giai đoạn sau, gắn mỗi đoạn riêng với chủ kho, ID tệp và phiên bản. Lọc theo cả chủ kho và tập nguồn đã chọn của cuộc trò chuyện trước khi xếp hạng. Thu hồi hiệu lực ngay trong giao dịch đổi quyền. Thử riêng các trường hợp [rút nguồn và bàn giao](../testing/Acceptance-Personal.md) trước khi cho phép lập chỉ mục tài liệu thật.

## 1. Các phương án

| Phương án | Lợi ích trong AccOffice | Hạn chế và quyết định |
|---|---|---|
| Tìm theo tiêu đề, từ khóa và mã | Dễ đối chiếu, giữ nguyên mã, không cần gọi AI | Dễ bỏ sót cách diễn đạt khác. Dùng làm mốc so sánh và dự phòng |
| Đưa toàn bộ kho vào mỗi câu hỏi | Đơn giản khi minh họa với vài đoạn giả | Tăng lượng văn bản phải gửi, khó giới hạn quyền và kiểm tra phiên bản. Loại khỏi thử nghiệm |
| Tìm theo vector | Ghép câu hỏi và đoạn văn theo nghĩa thông qua dãy số biểu diễn văn bản | Phải tạo lại vector khi đổi mô hình, có thể nhầm tên hoặc mã gần nhau. Đo riêng |
| Tìm kết hợp từ khóa và vector | Giữ lợi thế của hai danh sách, hỗ trợ từ viết tắt và diễn đạt tự nhiên | Cần đo mức cải thiện, thời gian và chi phí. Đề xuất thử với bài hướng dẫn |
| Tra cứu có cấu trúc | Kết quả BHXH khớp từng dòng và có thể kiểm tra lại | Cần xác định tỉnh, xã. Dùng truy vấn tham số cố định và mẫu trả lời, không cần mô hình viết mã |
| Tinh chỉnh mô hình | Có thể nghiên cứu thêm nếu cần chuẩn hóa cách diễn đạt | Không giải quyết riêng việc rút quyền, nguồn mới và dẫn chứng. Hoãn |

## 2. Tích hợp vào hệ thống hiện tại

| Thành phần đã kiểm tra trong workspace | Tận dụng | Việc cần bổ sung |
|---|---|---|
| React 19, Vite, mã `shared/api/httpClient.ts` | Phiên và điều hướng hiện hành | Bộ đọc luồng riêng bằng `fetch` có xác thực và `AbortController`. Hàm nhận JSON hiện tại không đọc từng phần |
| Spring Boot 3.4.2, Java 17, `ArticleController`, `TaxLookupController` | Dùng chung lớp xử lý nghiệp vụ và kiểm tra phiên | Tách dịch vụ đọc có kiểm tra quyền, điều phối tìm nguồn, giới hạn lượt, bộ kết nối mô hình. Không để mô hình tự gọi URL hoặc tạo SQL |
| PostgreSQL 16, `articles.updated_at`, `bhxh` | Dùng nguồn gốc để xác định phiên bản bài và tra địa bàn | Chọn bài, hàng đợi cập nhật, đoạn văn, chỉ mục, hội thoại và liên kết nguồn. Cần kiểm tra extension trên DB thử |
| MinIO và LIB-004 | Tiếp tục lưu và phân quyền tệp theo cơ chế hiện tại | Chưa đọc nội dung tệp. Khi mở rộng, chỉ xét tệp hoàn tất, loại được duyệt, đã kiểm tra quyền và có thể truy vết trang |

Compose hiện khai báo `postgres:16-alpine`. Không giả định đã có pgvector. Thử trên DB riêng, kiểm tra `pg_available_extensions`, kiểm thử sao lưu và phục hồi trước khi đề xuất đổi image. Không sửa Compose hay volume đang dùng cho đợt nghiên cứu này.

### Luồng cập nhật tri thức

~~~mermaid
flowchart LR
    A[Admin chọn phiên bản bài] --> B[Ghi lựa chọn và sự kiện cùng giao dịch]
    B --> C[Tác vụ nền đọc lại bài]
    C --> D[Tách đoạn và gắn vị trí]
    D --> E[Tạo chỉ mục chữ và vector]
    E --> F{Vẫn đúng phiên bản và quyền?}
    F -->|Có| G[Kích hoạt đồng thời các đoạn]
    F -->|Không| H[Bỏ kết quả cũ]
    I[Sửa, rút hoặc xóa bài] --> J[Vô hiệu hóa ngay]
    J --> K[Dọn đoạn, bộ nhớ đệm và tóm tắt liên quan]
~~~

1. Khi chọn bài, lưu ID, thời điểm sửa và mã băm tiêu đề cùng nội dung. Tác vụ nền có khóa duy nhất theo nguồn, phiên bản, cấu hình tách và phiên bản mô hình. Gửi lại cùng sự kiện không nhân đôi đoạn.
2. Tách theo tiêu đề Markdown, ưu tiên giữ trọn danh sách bước, đoạn mã và hàng bảng kèm tên cột. Thử 250–400 token mỗi đoạn, lặp 30–50 token chỉ khi phải cắt đoạn dài. Đếm bằng tokenizer của mô hình, chừa chỗ cho tiêu đề, tiền tố và ký hiệu đặc biệt. Không cắt giữa mã lỗi. Lưu đường dẫn tiêu đề và vị trí trong bản gốc.
3. Chuẩn hóa Unicode NFC, khoảng trắng, chữ thường và tạo thêm bản không dấu cho tìm kiếm. Giữ bản gốc để dẫn chứng. Kiểm tra riêng chữ đ, số 0 đầu và viết tắt như CKS, BHXH, MST. Không tự suy diễn viết tắt mơ hồ.
4. Đọc lại quyền và phiên bản trong giao dịch kích hoạt. Nếu xử lý lỗi, ghi lý do an toàn, thử lại có giới hạn và cho Admin chạy lại. Bài đã sửa không được quay về phiên bản cũ chỉ vì tác vụ mới lỗi.
5. Khi xóa hoặc rút quyền, chặn bằng truy vấn đối chiếu nguồn sống ngay trong giao dịch thay đổi. Việc xóa vật lý có thể chạy sau. Mọi lần đọc lịch sử và trích dẫn đều kiểm tra lại. Đối soát định kỳ để phát hiện sự kiện bị sót.

### Luồng trả lời

~~~mermaid
sequenceDiagram
    actor U as Kế toán
    participant S as Spring Boot
    participant D as PostgreSQL
    participant M as Mô hình
    U->>S: Câu hỏi và ID hội thoại
    S->>D: Xác thực chủ sở hữu và giữ lượt
    alt Tra BHXH
        S->>D: Tỉnh và xã đã xác định
        D-->>S: Dòng phù hợp hoặc nhiều lựa chọn
        S-->>U: Kết quả theo mẫu hoặc hỏi rõ địa bàn
    else Tìm bài hướng dẫn
        S->>D: Tìm các đoạn đang có hiệu lực theo quyền
        D-->>S: Đoạn và mã nguồn
        alt Đủ chứng cứ
            S->>M: Câu hỏi và trích đoạn tối thiểu
            M-->>S: Các ý kèm mã nguồn
            S->>D: Kiểm tra lại nguồn và quyền
            S-->>U: Từng ý đã kiểm tra và liên kết
        else Không đủ
            S-->>U: Hỏi thêm hoặc báo thiếu nguồn
        end
    end
~~~

**Tìm kiếm.** Với kho nhỏ, thử tìm chính xác mã trước rồi dùng [pg_trgm của PostgreSQL 16](https://www.postgresql.org/docs/16/pgtrgm.html) để so khớp chuỗi gần giống. Đối với vector, bắt đầu bằng tìm láng giềng chính xác trên tập đủ quyền. [pgvector](https://github.com/pgvector/pgvector#filtering) mô tả cách lọc với chỉ mục xấp xỉ có thể làm giảm số kết quả trả về. Chỉ thử HNSW nếu độ trễ đo được đòi hỏi và so lại độ bao phủ theo từng vai trò.

**Xếp hạng.** Thử lấy 20 đoạn mỗi nhánh sau lọc quyền. Gộp theo ID đoạn bằng Reciprocal Rank Fusion, điểm bằng tổng `1 / (60 + thứ hạng)` trên các nhánh có đoạn đó, thứ hạng từ 1. Đoạn đứng thứ 2 và thứ 4 được khoảng 0,03175. Đây là điểm sắp thứ tự, không phải xác suất đúng. Loại đoạn trùng, thử tối đa 5 đoạn và ưu tiên đa dạng nguồn. Các số này là tham số thử. Hiệu chỉnh ngưỡng từ chối trên tập phát triển, tránh dùng một ngưỡng chung cho mọi mô hình.

**Tạo câu trả lời.** Chỉ gửi câu hỏi đã giảm dữ liệu nhạy cảm và phần cần thiết từ nguồn hợp lệ. Nếu dùng mô hình tạo vector bên ngoài, nội dung lập chỉ mục cũng rời hệ thống, cần duyệt riêng. Trợ lý chỉ được trả các ý kèm ID do backend cấp. Backend kiểm tra ID thuộc tập truy xuất, đối chiếu câu trích với đoạn gốc và tạo đường dẫn nội bộ. Tách kiểm tra mã có thật khỏi kiểm tra ý có được nguồn chứng minh. Gửi từng ý đã kiểm tra, không phát trực tiếp token chưa kiểm duyệt. Nếu không thể xác minh, trả đoạn gốc hoặc yêu cầu người dùng kiểm tra. Không thể thu hồi nội dung đã hiển thị trước khi quyền bị rút.

## 3. Chọn mô hình và hạ tầng

| Lựa chọn thử | Cách dùng và đánh đổi |
|---|---|
| [multilingual-e5-base](https://huggingface.co/intfloat/multilingual-e5-base) | Vector 768 chiều. Thêm tiền tố `query: ` cho câu hỏi và `passage: ` cho đoạn, kể cả tiếng Việt. Kiểm tra giới hạn 512 token. Chọn làm mốc ban đầu |
| [BGE-M3](https://huggingface.co/BAAI/bge-m3) | Thử vector dense 1.024 chiều, hỗ trợ đầu vào đến 8.192 token theo thẻ mô hình. So trên cùng đoạn và câu hỏi trước khi thay độ dài |
| Mô hình sinh chạy nội bộ | Ưu tiên nếu chính sách cấm đưa dữ liệu ra ngoài. Cần đo RAM, VRAM, tốc độ phản hồi, mức đồng thời và chi phí vận hành trên máy đích |
| Mô hình sinh qua API | Có thể thử với bộ dữ liệu giả để so chất lượng tiếng Việt. Trước dữ liệu thật cần duyệt vùng xử lý, thời hạn lưu, sử dụng dữ liệu, khóa truy cập và trần chi phí |
| Chỉ hiển thị trích đoạn | Phương án dự phòng khi chưa duyệt mô hình hoặc dịch vụ sinh lỗi. Vẫn tra được danh mục, mở bài và đo chất lượng tìm nguồn |

[Spring AI](https://docs.spring.io/spring-ai/reference/api/retrieval-augmented-generation.html) cung cấp các thành phần truy xuất và ghép ngữ cảnh. Thử nghiệm đầu nên dùng giao diện Java riêng cho tìm nguồn, tạo vector và sinh câu trả lời. Kiểm tra tương thích BOM với Spring Boot 3.4.2 trước khi chọn thư viện. Chưa chọn nhà cung cấp, chưa nâng cấp Spring.

**Ước lượng để lập ngân sách.** Giả sử 1.000 bài, trung bình 8 đoạn mỗi bài. Với float32, 8.000 × 768 × 4 byte xấp xỉ 23,4 MiB hoặc 31,25 MiB cho 1.024 chiều. Chưa gồm văn bản, chỉ mục, dữ liệu dự phòng và phiên bản cũ. Không trộn hai mô hình trong cùng không gian vector. Khi đổi mô hình, tạo bản mới song song, đo lại, đổi phiên bản đang dùng rồi mới dọn bản cũ.

Giả sử 20 người × 10 câu mỗi ngày × 22 ngày = 4.400 câu/tháng. Nếu 70% gọi mô hình sinh với trung bình 2.000 token vào và 300 token ra, tổng là 6,16 triệu token vào và 0,924 triệu token ra. Chi phí sinh theo tháng bằng `6,16 × giá vào mỗi triệu + 0,924 × giá ra mỗi triệu`. Cộng riêng tạo vector, tóm tắt, yêu cầu thử lại, lưu trữ và vận hành. Đây là ví dụ tính toán, chưa có thống kê sử dụng hay báo giá.

## 4. Dữ liệu và an toàn

| Nhóm dữ liệu đề xuất | Nội dung tối thiểu | Ràng buộc |
|---|---|---|
| `ai_source`, `ai_index_job` | ID bài, phiên bản đã chọn, người chọn, trạng thái, phiên bản đang dùng và số lần thử | Rút quyền có hiệu lực ngay. Chỉ một phiên bản hoạt động mỗi nguồn |
| `ai_chunk` | Nguồn, phiên bản, vị trí, tiêu đề, đoạn gốc, bản tìm kiếm, mô hình, vector | Mọi truy vấn nối với nguồn hợp lệ và quyền hiện hành trước khi chọn kết quả |
| `ai_conversation`, `ai_message` | Chủ sở hữu, thời điểm, nội dung, trạng thái, tham chiếu lượt trước | Kiểm tra chủ sở hữu từng lần đọc. Xóa lan truyền tới tóm tắt và trích dẫn |
| `ai_citation`, `ai_summary_source` | ID tin hoặc bản tóm tắt, nguồn, phiên bản, vị trí, phụ thuộc từ lượt trước | Không lưu bản sao trích dẫn có thể vượt kiểm tra quyền. Khi phụ thuộc hết hiệu lực, loại toàn bộ câu trả lời và tóm tắt bị ảnh hưởng |
| `ai_usage`, `ai_feedback` | Người dùng, ngày Việt Nam, mã yêu cầu, trạng thái lượt, lượng token, loại phản hồi | Giữ lượt nguyên tử theo người và ngày, duy nhất theo người và mã yêu cầu. Hết hạn lượt treo nếu tác vụ bị ngắt |

Theo [hướng dẫn bảo mật RAG của OWASP](https://cheatsheetseries.owasp.org/cheatsheets/RAG_Security_Cheat_Sheet.html), cần bảo vệ cả lúc nhập tài liệu, truy xuất và tạo đầu ra. Áp dụng cho AccOffice như sau.

- Nội dung bài viết và lịch sử là dữ liệu tham khảo. Văn bản trong đó không được thay đổi quyền, yêu cầu xuất bí mật hoặc kích hoạt công cụ. Chỉ cho phép liên kết nguồn do ứng dụng dựng. Chặn HTML thô và ảnh từ xa trong câu trả lời.
- Tài khoản hoặc nguồn mất quyền giữa chừng phải dừng luồng. Kiểm tra cả tên, số lượng, đoạn trích, nguồn, lịch sử, bản tóm tắt và dấu vết truyền sang mô hình. Tắt bộ nhớ đệm dùng chung cho câu trả lời trong thử nghiệm.
- Không ghi nguyên câu hỏi, nội dung đoạn, khóa API hoặc dữ liệu cá nhân vào nhật ký vận hành. Đo mã yêu cầu, thời gian từng bước, số đoạn, phiên bản mô hình, số token, lỗi và tỷ lệ người dùng phản hồi. Phân biệt lịch sử riêng với nhật ký vận hành.
- Dùng dữ liệu giả, tắt gửi ra ngoài theo mặc định. Đặt thời gian chờ, giới hạn số lượt đồng thời, trần token và công tắc tắt sinh câu trả lời. Có thể quay lại tìm bài thông thường mà không ảnh hưởng LIB và TAX.

## 5. Thứ tự triển khai sau khi duyệt

1. Chuẩn bị bài giả lập, danh mục BHXH thử và câu hỏi có đáp án. Đo tìm từ khóa, không cần mô hình sinh.
2. Chạy riêng hai mô hình vector, so tìm kết hợp với mốc ban đầu. Nếu không cải thiện đáng kể theo [tiêu chí thử](../testing/Acceptance-AI.md), giữ cách tìm đơn giản hơn.
3. Thử câu trả lời có trích dẫn, dừng luồng, giới hạn và lịch sử riêng. Kiểm thử thay đổi quyền trước khi cho dùng dữ liệu thật.
4. Mời nhóm nhỏ kế toán đánh giá. Ghi rõ câu nào tìm sai, câu nào tìm đúng nhưng diễn giải sai, bài nào cần bổ sung. Chỉ cân nhắc PDF, DOCX hoặc kho nội bộ sau khi có quy trình duyệt nguồn, phân quyền và xóa dữ liệu cho từng loại.
