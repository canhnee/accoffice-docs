# LIB mở rộng · Tệp của tôi

**Mở rộng ngoài 38 chức năng MVP · Chờ người dùng nghiệm thu.** Dọn tự động mặc định tắt khi chưa chốt chính sách xóa.

[Kho hiện tại](SRS-LIB.md) · [Tổng quan](SRS-Overview.md) · [Kịch bản nghiệm thu](../testing/Acceptance-Personal.md) · [Chatbot](SRS-AI.md)

## Ranh giới với AI/RAG

Trợ lý có thể đếm tệp của người hỏi nhưng không tự đọc nội dung kho cá nhân, bản nháp, tệp tạm hoặc thùng rác. Khi tìm theo nội dung, chỉ dùng bài hướng dẫn hoặc tệp chung, nội bộ đã được Admin chọn và người hỏi có quyền đọc. Xem [quyền và nguồn](SRS-AI.md#quyền-và-nguồn).

## 1. Khi nào lưu ở đâu?

Kế toán An điền dở hợp đồng và chọn **Lưu nháp**. Hôm sau An mở lại đúng các trường đã điền, xuất Word và chọn **Lưu vào tệp của tôi**. Bình không thấy bản nháp hoặc bản Word của An. Nếu cả nhóm cần một mẫu trắng, An chọn đúng bản đã bỏ thông tin khách hàng và đề xuất đưa vào kho chung. Admin kiểm tra trước khi công bố bản sao. Xóa bản cá nhân sau đó không làm mất bản chung.

| Nhu cầu | Nơi lưu | Ai quản lý |
|---|---|---|
| Cả phòng cần bộ cài, tài liệu hướng dẫn hay biểu mẫu ngân hàng | Kho dùng chung | Admin quản lý, người dùng đọc theo quyền |
| Tài liệu cần giới hạn ở vai trò quản trị | Kho nội bộ LIB-004 | Các Admin được phép theo quy tắc hiện tại |
| Một người đang làm dở, cần lưu kết quả hoặc tệp xử lý ngắn hạn | Tệp của tôi | Chủ tài khoản, kể cả khi chủ tài khoản là Admin |
| Hồ sơ chính thức cần lưu lâu dài | Kho nghiệp vụ được công ty chỉ định | Theo quy trình lưu hồ sơ. Phạm vi này chưa đặc tả hệ thống lưu trữ chứng từ chính thức |

Kho nội bộ của tổ chức và kho riêng của từng Admin là hai nơi khác nhau. Việc đánh dấu một tệp là “đã ký” hoặc “hóa đơn” không tự biến bản cá nhân thành bản lưu chính thức.

## 2. Các mục trên giao diện

~~~text
Kho tài liệu → Tệp của tôi
├── Dung lượng kho cá nhân
├── Tài liệu của tôi
├── Bản nháp
├── Tệp đã tạo
├── Tệp tạm
├── Thùng rác
└── Đề xuất công bố

Quản trị → Lưu trữ
├── Thống kê và hạn mức
├── Duyệt công bố
├── Bàn giao
└── Nhật ký sự kiện
~~~

Đây là cách nhóm chức năng trên giao diện. Bài hướng dẫn vẫn nằm trong PostgreSQL. Mẫu Word gốc vẫn do DOC quản lý. Không tạo bản sao các nguồn này chỉ để hiển thị cây.

**Tệp của tôi** cho phép tìm theo tên, tạo thư mục và tải tệp. Mở từng nhóm để xem nội dung. Dung lượng hiển thị theo nhóm. **Dọn tệp tạm** và **Làm trống thùng rác** là hai thao tác riêng, cần xác nhận. Bộ lọc ngày và dung lượng riêng trên màn hình này chưa được triển khai.

## 3. Đặc tả nghiệp vụ

LIB-006 đến LIB-013 được theo dõi riêng với [danh mục MVP](../requirements/Feature-Catalog.csv). P0, P1 và P2 biểu thị mức ưu tiên trong thiết kế ban đầu.

| Mã | Đặc tả | Điều kiện nghiệm thu |
|---|---|---|
| LIB-006 | **Không gian riêng · P0.** Kế toán hoặc Admin đăng nhập, mở Tệp của tôi và xem dữ liệu thuộc tài khoản hiện tại. Lần đầu mở thấy kho trống và hướng dẫn tải tệp. | Hai tài khoản có thể lưu tệp trùng tên mà không thấy dữ liệu của nhau. Đổi tên đăng nhập giữ nguyên kho. Đăng xuất hoặc đổi tài khoản xóa kết quả tìm kiếm và bản xem trước trên giao diện. |
| LIB-007 | **Tổ chức tệp · P0.** Chủ kho tải lên, tạo thư mục, tìm, xem, tải xuống, đổi tên và di chuyển trong kho của mình. Khi trùng tên, chọn tên khác hoặc giữ cả hai với hậu tố. | Giữ được thư mục rỗng. Không ghi đè ngầm, không di chuyển thư mục vào chính nó hay thư mục con. Hủy tải không tạo tệp dùng được. Di chuyển sang kho chung phải qua LIB-012. |
| LIB-008 | **Hạn mức · P0.** Chủ kho xem dung lượng theo nhóm. Admin đặt hạn mức mặc định và ngoại lệ theo tài khoản. Nếu thiếu chỗ khi lưu, hiển thị phần cần giải phóng và cho tải kết quả về máy. | Hai lượt lưu đồng thời không vượt hạn mức. Hạ hạn mức không xóa dữ liệu. Chủ kho vẫn tải xuống, dọn tệp và xem dung lượng. |
| LIB-009 | **Thùng rác · P1.** Chủ kho xóa tệp hoặc thư mục, xem ngày xóa và ngày hết hạn, khôi phục về chỗ cũ hoặc chọn chỗ mới. Xóa vĩnh viễn cần xác nhận. | Khôi phục cả cây khi còn nguyên. Nếu thư mục cha đã mất, hỏi đích mới. Báo xung đột tên. Tệp trong thùng rác không xuất hiện trong tìm kiếm thông thường hay chatbot. |
| LIB-010 | **Tệp tạm · P1.** Chủ kho chọn lưu ngắn hạn, thấy hạn dọn và có thể chuyển sang Tài liệu của tôi trước hạn. Khi chủ động dọn, xác nhận danh sách sẽ xóa vĩnh viễn. | Dọn đúng nhóm đã xác nhận, không đụng tệp mới thêm sau lúc mở hộp thoại, bản nháp, hồ sơ chung hay kho khác. Tác vụ chạy lại không trừ dung lượng lần hai. |
| LIB-011 | **Lưu từ công cụ · P1.** Người dùng chọn lưu nháp hoặc lưu đầu ra của DOC, SIGN, INV, đặt tên và xác nhận thư mục. Khi thành công có liên kết mở tệp vừa lưu. | Chỉ tải về máy thì không tạo bản cá nhân. Bản nháp mở lại đúng dữ liệu. Tệp đầu ra tải lại đúng nội dung. Thử lại sau mất mạng không tạo hai bản. |
| LIB-012 | **Đưa bản sao ra kho chung · P2.** Chủ kho chọn một tệp hoàn chỉnh, đích dùng chung và lý do. Hệ thống nêu rõ ai sẽ thấy. Admin được xem phiên bản gửi duyệt, chấp nhận hoặc từ chối kèm lý do. | Không công khai trước duyệt. Chặn duyệt nếu bản nguồn đã đổi, bị xóa, chủ kho rút yêu cầu hoặc bị khóa. Duyệt thành công tạo bản độc lập. Không cấp quyền duyệt cả thư mục cá nhân. |
| LIB-013 | **Bàn giao · P2.** Khi nhân viên chuyển việc, Admin chọn người giao, người nhận đang hoạt động, phạm vi tệp và lý do. Xem trước số tệp, dung lượng và xung đột trước khi xác nhận. | Chỉ chuyển tệp công việc được chọn, loại tệp tạm, thùng rác, lịch sử chat và quyền AI. Không mất tệp khi thiếu chỗ hay lỗi sao chép. Có kết quả từng tệp và nhật ký. |

Hủy tải dở chỉ hủy phiên tải. Xử lý tệp đã lưu theo LIB-009 và phân biệt tệp tạm với tệp trong thùng rác.

## 4. Phân quyền

| Thao tác | Chủ kho | Kế toán khác | Admin đang quản lý người khác |
|---|---|---|---|
| Tìm, xem tên, nội dung, tải tệp | Có | Không | Mặc định không. Chỉ trong phạm vi hỗ trợ hoặc bản gửi duyệt |
| Đổi tên, di chuyển, xóa, khôi phục | Có | Không | Không qua chế độ hỗ trợ |
| Xem số liệu dung lượng | Kho của mình | Không | Có, mặc định không liệt kê tên tệp |
| Cấp hạn mức và bàn giao | Không bằng quyền chủ kho | Không | Có qua màn hình quản trị, bắt buộc ghi nhật ký |
| Đề xuất công bố | Có | Không | Chỉ duyệt bản được gửi. Không tự công bố tệp riêng của người khác |
| Dùng làm nguồn AI cá nhân | Chọn rõ từng nguồn khi tính năng được mở | Không | Không dùng quyền hỗ trợ, duyệt hay bàn giao để hỏi AI |

~~~mermaid
flowchart TD
    A[Nhận yêu cầu tệp] --> B{Phiên còn hiệu lực?}
    B -->|Không| X[Từ chối]
    B -->|Có| C{Loại kho}
    C -->|Chung hoặc nội bộ| D[Áp dụng quyền LIB hiện tại]
    C -->|Cá nhân| E{Đúng chủ kho?}
    E -->|Có| F[Kiểm tra trạng thái tệp và thao tác]
    E -->|Không| G{Admin thực hiện nghiệp vụ riêng?}
    G -->|Không| X
    G -->|Có| H{Đúng phạm vi, lý do và thời hạn?}
    H -->|Không| X
    H -->|Có| I[Ghi nhật ký và giới hạn thao tác]
    I --> F
~~~

**Hiện tại** yêu cầu truy cập hỗ trợ kho riêng bị từ chối (403) và ghi nhật ký.

**Truy cập hỗ trợ dự kiến.** Admin mở một phiên riêng, chỉ định tài khoản, tệp hoặc thư mục, lý do và thời hạn. Mặc định chỉ đọc, tải xuống cần quyền riêng trong phiên. Hiển thị dải cảnh báo đang truy cập kho khác. Ghi người thao tác, chủ kho, đối tượng, thời điểm, lý do và kết quả kể cả khi bị từ chối. Hết hạn hoặc thu hồi thì dừng cấp quyền. Cần chốt người phê duyệt và thời hạn tối đa trước khi bật. Khi chưa có cơ chế phê duyệt, tắt truy cập hỗ trợ.

## 5. Hạn mức và vòng đời

| Nhóm | Mặc định trong mã nguồn | Khi đến hạn |
|---|---|---|
| Tài khoản | 10 GiB, Admin có thể cấu hình | Chặn lưu mới nếu vượt hạn mức |
| Tài liệu, bản nháp, tệp đã tạo | Không tự hết hạn | Chủ kho chủ động đưa vào thùng rác |
| Tệp tạm | 7 ngày từ khi lưu thành công | Xóa vĩnh viễn, không qua thùng rác. Cảnh báo ngay khi lưu |
| Thùng rác | 30 ngày từ khi xóa | Xóa vĩnh viễn |
| Phiên tải chưa hoàn tất | Tối đa 24 giờ, tách biệt với thời hạn URL tải | Hủy phiên, trả phần giữ chỗ, dọn dữ liệu tạm sau khi quyền ghi hết hạn |

Tệp tạm và thùng rác có ngày hết hạn. Tự xóa khi hết hạn chỉ chạy nếu bật `app.storage.auto-purge-enabled` (mặc định tắt). Các mốc này vẫn cần phê duyệt trước khi áp dụng chính sách xóa tự động. Hiển thị ngày giờ cụ thể theo giờ Việt Nam. Chuyển tệp tạm sang lưu lâu dài hủy hạn cũ. Chuyển tệp thường vào thùng rác vẫn tính dung lượng. Tệp tạm và thùng rác không lồng trong nhau.

~~~mermaid
stateDiagram-v2
    [*] --> Uploading : Giữ chỗ
    Uploading --> Cancelled : Hủy hoặc hết hạn
    Cancelled --> [*] : Trả chỗ
    Uploading --> Ready : Xác nhận bản lưu dài hạn
    Uploading --> Temporary : Xác nhận tệp tạm
    Temporary --> Ready : Giữ lại
    Ready --> Trash : Xóa
    Trash --> Ready : Khôi phục
    Trash --> Purging : Hết hạn hoặc xác nhận xóa hẳn
    Temporary --> Purging : Hết hạn hoặc xác nhận dọn
    Purging --> Purging : Thử lại khi kho lỗi
    Purging --> [*] : Đã xóa và trả dung lượng
~~~

Dung lượng có thể lưu = tối đa giữa 0 và (hạn mức − tổng byte đã dùng − byte giữ cho các lượt tải đang hoạt động). Tính theo byte, chỉ làm tròn khi hiển thị. Một đối tượng chỉ thuộc một nhóm. Tệp chờ xóa bị chặn đọc ngay, vẫn tính dung lượng cho tới khi xác nhận đã xóa. Không cộng bản sao do hệ thống tạo tạm trong quá trình xác minh.

**Ví dụ.** Hạn mức 10 GiB, đã dùng 8 GiB gồm 1 GiB thùng rác, đang giữ chỗ 1 GiB. Còn lưu được 1 GiB. Đưa thêm 2 GiB vào thùng rác vẫn còn 1 GiB. Dọn thành công toàn bộ 3 GiB trong thùng rác thì còn 4 GiB.

## 6. Cách lưu trên MinIO và PostgreSQL

<details>
<summary>Thiết kế lưu trữ cho nhóm kỹ thuật</summary>

Giữ bucket cấu hình hiện tại, mặc định `accoffice-files`. Phần bên dưới là tiền tố khóa đối tượng. Không cần tạo bucket cho từng tài khoản hoặc di chuyển dữ liệu đang chạy. Kho chung và nội bộ hiện dùng metadata phân quyền trên cùng vùng `library/`.

~~~text
accoffice-files/
├── library/{uuid}                           Tệp LIB hiện có
├── templates/{uuid}.docx                    Mẫu Word hiện có
├── staging/{uuid}                           Tải dở của kho hiện có
├── staging/personal/{uploadId}              Đề xuất, chỉ ghi tạm
└── users/
    ├── 101/objects/{uuid}                   Tệp của An
    ├── 205/objects/{uuid}                   Tệp của Bình
    └── 310/objects/{uuid}                   Tệp của một Admin
~~~

Giữ khóa ổn định trong cùng tài khoản. Thư mục, nhóm, tên hiển thị và trạng thái xóa nằm trong PostgreSQL. Đổi tên, chuyển nhóm hay khôi phục không cần chép lại đối tượng. Backend lấy chủ kho từ phiên và dữ liệu đã xác thực. Không chấp nhận khóa MinIO hoặc đường dẫn do người dùng cung cấp để quyết định quyền.

~~~mermaid
erDiagram
    ACCOUNT ||--o| STORAGE_QUOTA : has
    ACCOUNT ||--o{ FOLDER : owns
    ACCOUNT ||--o{ PERSONAL_FILE : owns
    FOLDER o|--o{ FOLDER : contains
    FOLDER o|--o{ PERSONAL_FILE : groups
    ACCOUNT ||--o{ UPLOAD_SESSION : reserves
    UPLOAD_SESSION o|--o| PERSONAL_FILE : completes
    PERSONAL_FILE ||--o{ PUBLICATION_REQUEST : proposes
    PERSONAL_FILE ||--o{ TRANSFER_ITEM : tracks
    ACCOUNT ||--o{ ACCESS_EVENT : performs
~~~

Đây là mô hình khái niệm. Mỗi tệp lưu chủ sở hữu, ID thư mục, tên hiển thị, loại, số byte đã xác nhận, khóa đối tượng, phiên bản, nguồn tạo, trạng thái và các mốc hết hạn. Thư mục cha phải cùng chủ kho. Bản nháp DOC có thêm dữ liệu điền và phiên bản mẫu để mở lại. Ghi nhận dung lượng của dữ liệu nháp. Nhật ký lưu ID và kết quả, tránh ghi nội dung tệp, URL ký sẵn hoặc dữ liệu biểu mẫu.

~~~mermaid
sequenceDiagram
    actor U as Chủ kho
    participant B as Backend
    participant P as PostgreSQL
    participant M as MinIO
    U->>B: Chọn tệp, kích thước và đích
    B->>P: Kiểm tra chủ kho và giữ dung lượng nguyên tử
    alt Thiếu chỗ
        B-->>U: Báo phần còn thiếu
    else Đủ chỗ
        B-->>U: Cấp quyền ghi tạm giới hạn cho phiên tải
        U->>M: Gửi tệp vào staging
        U->>B: Yêu cầu hoàn tất theo ID phiên
        B->>P: Kiểm tra lại người gửi, hạn và trạng thái
        B->>M: Đối chiếu kích thước và sao chép đúng phiên bản
        B->>P: Ghi tệp hoàn tất và chuyển giữ chỗ sang đã dùng
        B-->>U: Trả ID tệp và số dư
    end
~~~

Yêu cầu hoàn tất lặp lại trả đúng bản đã tạo. Khi sai kích thước hoặc hết quyền, không công bố tệp. Nếu đã chép đối tượng nhưng giao dịch thất bại, ghi nhận để đối soát và dọn bản mồ côi. Với tệp cá nhân, đề xuất xem và tải qua backend để kiểm tra quyền trên từng yêu cầu. Không mở bucket công khai.

</details>

## 7. Công bố và bàn giao

~~~mermaid
flowchart TD
    A[Tệp cá nhân sẵn sàng] --> B{Mục đích}
    B -->|Dùng chung| C[Chủ kho gửi đúng phiên bản]
    C --> D{Admin duyệt và bản còn hợp lệ?}
    D -->|Không| E[Giữ riêng và báo lý do]
    D -->|Có| F[Tạo bản sao độc lập trong kho chung]
    B -->|Bàn giao| G[Admin chọn người nhận và tệp]
    G --> H{Tài khoản và hạn mức hợp lệ?}
    H -->|Không| I[Giữ nguyên tệp nguồn]
    H -->|Có| J[Sao chép và kiểm tra bản đích]
    J -->|Lỗi| I
    J -->|Đạt| K[Chuyển quyền, cập nhật dung lượng và dọn bản cũ]
~~~

- **Công bố** giữ bản cá nhân. Bản chung tuân theo quyền và chính sách của đích. Duyệt lại cùng đề xuất không tạo bản chung thứ hai. Không tự đưa bản sao vào RAG.
- **Bàn giao** chuyển quyền từng tệp. Đặt bản đích trong “Được bàn giao” của người nhận, giữ đường dẫn tương đối và xử lý trùng tên. Chỉ chuyển quyền sau khi xác minh bản đích. Hủy liên kết nguồn AI, yêu cầu công bố đang chờ và quyền truy cập cũ. Khi một số tệp lỗi, liệt kê thành công và thất bại, chỉ thử lại mục lỗi.
- **Khóa tài khoản** thu hồi phiên ngay, dừng tải dở và ngăn tạo yêu cầu mới. Không tự xóa kho hay chuyển quyền cho người khác. Nếu còn tệp công việc, cần bàn giao hoặc quyết định lưu giữ trước khi xóa tài khoản vĩnh viễn.

## 8. API kho cá nhân

<details>
<summary>Đường dẫn tích hợp và mã lỗi</summary>

API kho chung đang có tại [SRS-LIB](SRS-LIB.md#api). Các đường dẫn dưới đây áp dụng cho kho cá nhân và quản trị lưu trữ.

| Phương thức và đường dẫn | Kết quả và quyền |
|---|---|
| `GET /api/me/storage`, `GET /api/me/files` | Thống kê, tìm theo nhóm, thư mục và phân trang trong kho mình |
| `GET /api/me/folders`, `POST /api/me/folders`, `PATCH /api/me/folders/{id}` | Liệt kê, tạo, đổi tên hoặc chuyển thư mục cùng chủ |
| `POST /api/me/uploads`, `POST /api/me/uploads/{id}/complete`, `DELETE /api/me/uploads/{id}` | Giữ chỗ, xác nhận hoặc hủy phiên thuộc người gọi |
| `GET /api/me/files/{id}/content`, `PATCH /api/me/files/{id}` | Xem, tải, đổi tên hoặc đổi thư mục của tệp đang hoạt động |
| `GET /api/me/trash`, `DELETE /api/me/trash/{id}` | Xem thùng rác hoặc xóa vĩnh viễn mục đã chọn |
| `POST /api/me/trash`, `POST /api/me/trash/{id}/restore` | Đưa tệp hoặc cây thư mục vào thùng rác và khôi phục |
| `POST /api/me/cleanup/preview`, `POST /api/me/cleanup/confirm` | Trả phạm vi, số byte và mã xác nhận có hạn gắn với chủ kho, danh sách và phiên bản. Nếu phạm vi thay đổi, yêu cầu xem lại |
| `POST /api/me/drafts`, `GET /api/me/drafts/{id}` | Lưu và mở bản nháp biểu mẫu |
| `POST /api/me/files/save-result` | Lưu tệp kết quả từ công cụ |
| `GET /api/me/publications`, `POST /api/me/publications`, `DELETE /api/me/publications/{id}` | Xem, gửi hoặc rút yêu cầu công bố |
| `PUT /api/admin/storage/default-quota`, `GET /api/admin/storage/events` | Đặt hạn mức mặc định và xem nhật ký lưu trữ |
| `GET /api/admin/storage/publications`, `GET /api/admin/storage/publications/{id}/content` | Xem đề xuất và nội dung được gửi duyệt |
| `GET /api/admin/storage/transfers`, `GET /api/admin/storage/transfers/{id}/items` | Xem các đợt bàn giao và kết quả từng tệp |
| `POST /api/admin/storage/support-access/{targetUserId}` | Từ chối và ghi nhật ký vì chưa bật quy trình hỗ trợ |
| `GET /api/admin/storage`, `PUT /api/admin/storage/{userId}/quota` | Thống kê và đặt hạn mức, không trả nội dung tệp |
| `POST /api/admin/storage/publications/{id}/decision` | Xét duyệt đúng phiên bản được gửi |
| `POST /api/admin/storage/transfers/preview`, `POST /api/admin/storage/transfers/confirm` | Xem trước và xác nhận bàn giao có kiểm tra lại quyền và hạn mức |

Phiên hết hạn trả 401, thiếu quyền quản trị trả 403, không tìm thấy hoặc không sở hữu tệp trả cùng lỗi 404. Xung đột phiên bản, hạn mức hoặc trạng thái trả 409 kèm mã nguyên nhân phù hợp với người có quyền.

</details>

## 9. Điểm cần chốt

1. Hạn mức mặc định, giới hạn mỗi tệp, loại tệp được phép và thời gian lưu tạm, thùng rác, bản sao lưu.
2. Người duyệt phiên hỗ trợ, quyền tải xuống, thời lượng và việc thông báo cho chủ kho.
3. Nơi tiếp nhận hồ sơ chính thức, người chịu trách nhiệm bàn giao và quy tắc giữ dữ liệu khi nhân viên nghỉ việc.
4. Chính sách cho phép xử lý từng loại tài liệu bằng AI. Mặc định chưa lập chỉ mục kho cá nhân.
