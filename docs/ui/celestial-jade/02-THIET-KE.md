# Celestial Jade · Hệ thống giao diện đề xuất

**Kiếm Vân · Trúc Khê / Windows PC / Quyển I**  
Đang chờ duyệt hình ảnh, bố cục và điều hướng. Các số dưới đây dành cho trình bày. Mọi giá, phần thưởng, công thức, phím đang hoạt động, điều kiện mở và câu chuyện giữ nguyên cho tới khi có quyết định riêng về UI.

## I. Ngôn ngữ hình ảnh

Trên đường làng, người chơi nhận ra Lâm Vân và mục tiêu tiếp theo chỉ qua hai góc trên. Trong giao đấu, phải thấy chân nhân vật, mép đòn vồ và thời điểm phản kích trước khi đọc chữ. Khi dừng lại tu luyện, ngọc khuyết bên chân dung trở thành vòng tinh đồ lớn. Vào nhật ký, cùng họa tiết đó làm dấu đọc trên giấy.

| Vai trò | Màu gợi ý | Cách dùng |
|---|---|---|
| Huyền ngọc | #082B31, #103E41 | Nền lụa, gờ ngọc, mực loang dưới chữ sáng. Tối cục bộ thay vì tấm đen phủ cả cảnh |
| Thanh ngọc | #70E8C4, #C5F6DB | Mốc sẵn sàng, lớp quét mục đang chọn, ánh thổ nạp |
| Cổ kim | #C99D58, #FFE0A1 | Chỉ viền mảnh, lưỡi trăng, số quan trọng, đầu mây. Chỉ điểm tương tác ưu tiên mới phát sáng |
| Giấy và mực | #F4E6C6, #172F30 | Nhật ký, chú thích huyệt, hộp xác nhận. Trên giấy dùng chữ tối, không đặt chữ vàng nhạt |
| Ngà | #FFF4DE, #C1D5CE | Tên và nội dung trên nền tối, thông tin thứ cấp |
| Cảnh báo | #FF7A59, #FFC48C | Mất máu, vùng nguy hiểm, đòn không thể đỡ. Kèm biểu tượng vỡ hoặc dấu chấm than và chữ |
| Sinh lực / linh lực / thể lực | #E95348, #54B8ED, #5CDB96 | Tim, giọt nước, lá. Thứ tự ổn định ở HUD và trang nhân vật |

**Hoa văn.** Trăng khuyết ôm một viên ngọc cắt hình thoi là dấu chung. Đặt linh văn tại khóa, mối nối và đầu thanh. Chừa mặt phẳng sạch cho chữ, không phủ vân lên con số. Ngọc có độ trong theo bề dày và vết khoáng nhỏ, kim loại có cạnh sáng mảnh. Dùng tông giấy ấm cho ký ức và xác nhận. Tránh ánh nhựa, hào quang rộng thường trực và trang trí giống nút bấm.

**Chữ.** Cho bản mẫu đầu, tận dụng Cambria và Segoe UI đang có. Ứng viên đóng gói sau duyệt là Noto Serif và Be Vietnam Pro với bộ chữ Việt đầy đủ, cần chọn bản phông và rà giấy phép trước khi đưa vào game. Chưa tải hay cài phông. Không dùng chữ sinh sẵn trong ảnh cho nội dung thật.

| Bậc ở 1080p | Cỡ và cao dòng | Giới hạn |
|---|---|---|
| Tựa trang | 48 / 60, serif đậm vừa | Một dòng, giảm trang trí trước khi giảm cỡ |
| Tên nhân vật, boss | 32 / 42, serif | Có khoảng trống cho dấu trên và dưới |
| Hội thoại | 27 / 39, sans | Tối đa ba dòng mỗi nhịp, hỗ trợ phân trang |
| Nút và mục | 24 / 32, sans đậm vừa | Vùng nhấn tối thiểu 48 × 48 |
| Nhãn HUD và số | 22 / 28, sans | Số thẳng cột, phím không nghiêng. Không đặt thông tin sinh tử bằng chữ phụ |
| Ghi chú | 20 / 28 | Cho phép mở rộng để đọc, không dùng cỡ này cho cảnh báo |

Giữ cấu hình khung hình của dự án khi thử mẫu. Lưới 8 px, lề nội dung 64 px ngang và 48 px dọc, khe 16 hoặc 24 px, họa tiết được tràn ra mép. Ở 720p ưu tiên chữ quan trọng có chiều cao hiển thị ít nhất 16 px, rút mô tả phụ trước khi làm nhỏ chữ. Ở 1440p và 4K tăng kích cỡ theo khung, giữ pixel art lọc nearest và tách chữ khỏi texture. Màn rộng giữ vùng thao tác trong khung 16:9 theo cấu hình hiện tại. Chưa đổi camera hoặc vùng hiển thị thế giới.

**Mục tiêu dễ đọc.** Tương phản chữ thường tối thiểu 4,5:1 và chỉ dấu tương tác 3:1 trên nền cuối. Đây là tiêu chí duyệt sau này. Khi nền biến thiên, dùng nét viền hoặc mực đậm ngay sát chữ. Thử các chuỗi “Huyền Lân”, “Đột phá Trúc Cơ”, “Hồi Nguyên Đan”, “Trở lại trận văn”, “Đã khôi phục từ bản dự phòng”, “Thanh Vân Tiên Tông” và “Không thể đỡ”. Không xén dấu, không bóp chiều ngang.

## II. Thành phần dùng chung

| Thành phần | Cấu tạo và trạng thái |
|---|---|
| Chân dung và thanh tài nguyên | Ảnh cắt theo mặt, ngọc khuyết biểu thị tu vi, huy hiệu cảnh giới, ba thanh lõi màu có biểu tượng và số. Không dùng chung tu vi và linh lực |
| Huy hiệu kỹ năng | Hình vẽ giữ nguyên khi hồi. Mặt nạ hướng tâm và số giây. Thiếu lực có dấu giọt rỗng và chi phí. Mất khả dụng có biểu tượng khóa. Tên và điều kiện hiện khi trỏ hoặc focus |
| Ô đồ | Biểu tượng, số lượng nếu xếp chồng, trạng thái sở hữu, dấu đeo và tiêu điểm độc lập. Chưa có dùng nét mờ kèm nơi nhận. Khi nhấn chỉ gửi một lệnh |
| Phím | Mặt ngà, chữ mực, cạnh cổ kim. Chiều rộng theo tên phím. Có dấu riêng cho nhấn, giữ và nhả. Chuột trái/phải có hình nút tương ứng |
| Dòng chọn | Bình thường không nền, hover nét vàng, focus có ngọc trỏ và vệt lụa, nhấn thụt nhẹ, bị khóa có lý do. Đang dùng đánh dấu triện riêng |
| Chú thích | Cùng nội dung cho hover chuột và bàn phím. Lật hướng khi gần mép, không che mục đang so sánh. Tên, hiệu ứng, điều kiện, hành động theo thứ tự |
| Xác nhận | Cuộn giấy nhỏ, tựa và hậu quả cụ thể, một hành động an toàn và một hành động xác nhận. Hủy nhận focus mặc định khi có nguy cơ mất tiến độ |
| Thông báo | Chỉ một câu ngắn trên mỗi vùng. Gộp số vật phẩm giống nhau. Lỗi lưu tồn tại đến khi người chơi đọc hoặc thử lại. Đừng cho gợi ý góc máy thay cảnh báo chiến đấu |

**Danh mục biểu tượng cần vẽ sau duyệt.** Q lưỡi trăng, Tam Tài Kiếm ba kiếm, Kim Quang tia xuyên giáp, Mộc Sinh chồi non, Hàn Triều sóng lạnh, Ly Hỏa lõi lửa, Thạch Giáp khiên đá, Pháp Tướng bóng hộ pháp. Tim, giọt, lá, tu vi, khóa, phản kích và đỡ vỡ. Hai kiếm, hai áo, ngọc, bùa, hai viên đan, linh thảo, linh lộ, bạc và cống hiến. Tay/nút chuột, giữ phím, lưu tay, tự lưu, cảnh báo và bản dự phòng. Tất cả lấy nghĩa từ dữ liệu hiện có. Không gán hình Vân Trảm vào R.

**Chuyển động.** Focus đổi ngay, viền sáng trong 90–120 ms. Mở sổ 160–200 ms, đóng 100–140 ms. Tất cả có thể ngắt, không tăng thời gian chờ hành động. Cảnh báo sát thương và vùng phản kích hiện ngay theo nhịp game. Thiền bám pha thở từ mô hình. Giảm chớp thì tắt ánh lóe và giữ viền, chữ, hình dạng. Không đặt hiệu ứng rung riêng cho chữ hoặc vị trí phím.

## III. Thiết kế cho 14 hạng mục

### 01 · Gameplay HUD
[Khám phá](05-hanh-trinh.png) và [giao đấu](01-chien-dau.png) chia một khung. Trái trên dành tối đa 480 × 168 cho chân dung, tên, cảnh giới và ba tài nguyên. Phải trên rộng khoảng 410 cho một mục tiêu và lời nhắc L. Giữa trên hiển thị địa danh khi sang vùng rồi thu gọn. Khi vào trận thay bằng tên địch, pha, máu, phá thế và cơ chế cần xử lý. Khóa địch và dấu ảnh lang bám thế giới. Cần giữ tối thiểu vùng trung tâm x=480–1440, y=230–760 sạch khỏi menu cố định.

Lúc khám phá, thu thanh chiêu nếu không thao tác, vẫn hiện chiêu đang hồi khi cần. Hiện H và số đan, L/I cùng một tương tác theo khoảng cách. Nếu cần hướng dẫn, dùng một hàng rút gọn theo ngữ cảnh và xem toàn bộ phím trong Cài đặt. Tất cả bốn góc máy dùng cùng quy tắc.

**Thứ tự ưu tiên** · (1) Vùng đòn và chỉ dẫn không thể đỡ ở trên. (2) K phản kích, tình trạng vỡ thế và thời gian có thể hành động. (3) Lệnh đang hợp lệ như E bám thang, W/S khi leo, E nói chuyện hoặc G gọi Huyền Lân. (4) Thưởng, tự lưu và đổi góc. Nếu cùng lúc, di chuyển thông báo thường vào hàng phụ bên phải. Chỉ một gợi ý hành động ở giữa dưới. Trên thang ẩn lời nhắc chiến đấu không hợp lệ.

### 02 · Combat Skill Bar
Bốn huy hiệu tròn 88–96 px, cách 16–20 px, tâm theo trục giữa, sát mép dưới an toàn. Q luôn là Vân Trảm. R/T/Y hiển thị chính xác ba chiêu trang bị. Vòng phủ, số hồi, phí linh lực và dấu thiếu lực lấy từ dữ liệu thật. H cùng đếm đan và C đổi thế ở trái dưới. F giữ đỡ và Space né ở phải. J/K, Shift, Tab và B có chú giải ngắn theo ngữ cảnh, cung cấp bảng điều khiển đầy đủ. Nếu rời trận không thay đổi vị trí kỹ năng đang hồi.

### 03 · Pause Menu
Cột lụa bên trái, thế giới ở phải được hạ tương phản. Đầu vào mặc định Tiếp tục, dưới đó là Nhân vật, Cài đặt, Lưu/Tải, Thoát. Enter hay nhấp chọn, Esc lùi một cấp. Thoát yêu cầu xác nhận và ghi rõ tiến độ chưa lưu. Mất tiêu điểm tiếp tục dùng hành vi hiện tại. Từ tạm dừng trong giao đấu chỉ cho xem dữ liệu, không lách điều kiện trang bị hoặc lưu.

### 04 · Character Sheet
Tranh Lâm Vân cùng trang phục và tỷ lệ nhận diện gốc ở trái. Phải là cảnh giới, tâm pháp, tu vi, ba tài nguyên, trạng thái tông môn, ba ô trang bị. Chọn ô xem nguồn hiệu ứng và đường tới túi đồ khi đủ điều kiện. Không tạo chỉ số công, thủ, phẩm chất hay cấp độ chưa tồn tại. Không gán C mở trang vì C đã đổi thế.

### 05 · Cultivation Panel
Giữ V và bốn tab. Vòng tinh đồ bên trái, bên phải là cảnh giới, tu vi hiện tại/đích, huyệt đã mở/cần, tâm pháp và điều kiện truyện. Nút đổi theo hành động hợp lệ. Ví dụ ở 108/130 hiển thị “Cần thêm 22 tu vi” và nút thổ nạp nếu đủ điều kiện. Đột phá chỉ được kích hoạt khi game xác nhận đầy đủ. Trước lần cuối nêu rõ kết thúc Quyển I và cách lưu tay. Chỉ có Phàm Nhân, Luyện Khí, Trúc Cơ.

### 06 · Meditation Panel
Giữ sprite và cảnh thật. Thu HUD phụ. Dải nhịp dài 760–900 px, dấu thoi và cửa sổ ngọc có hai vạch biên tại 61,5% và 82,5% theo dữ liệu phiên bản hiện tại. Tách chỉ báo nhịp khỏi số tu vi. Hiện E hòa nhịp, N đứng, V mở sổ, Space né, tên linh địa và số lượt đan còn hiệu lực khi có. Đột phá bỏ gợi ý bấm E, chỉ dẫn giữ yên. Không thêm thử thách mới.

### 07 · Meridian System
Sáu huyệt theo đúng quan hệ. Khí Hải mở hai nhánh Đản Trung → Thần Môn và Mệnh Môn → Dũng Tuyền. Bách Hội cần cả hai nhánh. Vòng rỗng là chưa mở, khóa là thiếu điều kiện, lõi đặc kèm dấu khắc là đã mở. Chọn bằng W/S hoặc trỏ vào huyệt. Khung bên phải luôn cho biết tên, lợi ích, chân khí đang có, chi phí hoặc yêu cầu còn thiếu. Hình người chỉ là sơ đồ tu luyện giả tưởng.

### 08 · Cultivation Techniques
Tách hai nghĩa. Tâm pháp ở V là Thanh Tâm Quyết và Kiếm Tâm Kinh, chỉ một quyển đang vận hành. Tàng Kinh Các ở B giữ bảy công pháp, ba tầng, ngộ tính, giá, thời gian hồi và R/T/Y. Huy hiệu đang học, đang chọn và đang gán không dùng cùng dấu. Gán chiêu đã có ở ô khác phải chỉ rõ hai ô sẽ hoán đổi. Không thi triển khi đang trong sổ.

### 09 · Alchemy Panel
Lò đồng làm tiêu điểm, hai vật liệu có số đang có/cần và hai loại đan có số tồn. Chọn công thức để hiện hiệu lực, thời gian hồi hoặc số lượt, Enter luyện một viên và U dùng viên chọn. Hồi Nguyên Đan nhất quán một màu và một hình trên HUD, trong túi, cửa hàng và lò. Thiếu nguyên liệu hiển thị ngay dòng thiếu. Chỉ cập nhật số sau kết quả từ game.

### 10 · Inventory & Equipment
Bên trái ba vị trí vũ khí, áo và bảo vật. Giữa là tám mục hiện có theo lưới 4 × 2. Bên phải hiển thị tên, hình lớn, hiệu ứng, nguồn nhận và so sánh với vật cùng vị trí. Ngọc và bùa dùng chung ô. Nếu món đang đeo có thể tháo, nút phải là “Tháo”. Không tạo thao tác bán trang bị hay tháo kiếm khi hệ thống chưa hỗ trợ. I/L, A/D và W/S giữ luồng quen thuộc, có thể nhấp trực tiếp chọn ô.

### 11 · Quest Journal
Dùng cuộn giấy hai trang. Bên trái bốn dòng thật từ chronicle, đánh dấu chính/phụ, hoàn thành và nhiệm vụ lặp. Bên phải là chương, mục tiêu hành động đầu tiên, địa điểm, điều kiện, tiến độ và thưởng. Chỉ hiện hệ quả nhánh đã chọn. Không tiết lộ trước mất mát hoặc kết chương. Chữ dài cuộn trong vùng đọc, luôn giữ mục đang chọn và tiêu đề.

### 12 · Dialogue UI
Giữ cảnh trên, chân dung trái dưới, tên vàng trên mép lụa, nội dung ở giữa và tối đa bốn lựa chọn ở phải. Trường hợp câu dài cho phép nới khung tới khoảng 43% chiều cao. Dùng đúng câu thoại từ chronicle. W/S hoặc chuột chọn, E/Enter xác nhận, P lịch sử, Esc quay lại. Nút cuối có thể được cuộn vào tầm nhìn. Không tự chọn hộ hoặc tua qua lựa chọn nhân quả. Lão hái thuốc, trưởng lão và độc thoại có minh họa thay thế đúng vai trò.

### 13 · Settings
Ba trang. Hình ảnh gồm chế độ cửa sổ, chiều sâu, góc nhìn, rung và giảm chớp. Âm thanh tách toàn bộ và nhạc nền. Điều khiển cho xem phím theo ngữ cảnh và xung đột R/F. Duyệt riêng việc đổi phím tắt, gán lại phím hoặc lưu cấu hình toàn cục. Bản đầu chỉ dùng tùy chọn game đã có. Công tắc phải cho xem trạng thái bằng chữ và vị trí núm. F6, F10, F11, M đồng bộ ngược về trang này.

### 14 · Save / Load
Hai hàng lớn Lưu tay và Tự lưu. Dùng tranh địa danh, tên vùng suy ra từ vị trí, chương từ trạng thái truyện, cảnh giới và thời điểm sửa tệp nếu đọc được. Không bịa ảnh chụp hay tính tổng giờ chơi từ thời gian giao đấu. Chỉ ghi vào ô tay khi an toàn. Từ tựa chỉ Tải. Khi ghi đè ghi rõ tên ô. Tải giữa lượt nêu hậu quả và mặc định Hủy. Giữ đường dẫn, định dạng, dự phòng và kiểm tra phiên bản của journey_save. Khi ô lỗi không hiển thị như ô trống. Ô kết thúc ghi rõ “Đã kết thúc Quyển I”, khi tải quay đúng trang kết.

## IV. Các màn phụ và hợp đồng kỹ thuật

- Tựa game giữ tranh vista, bố cục núi xa và tên hiện có. Chỉ nút được nhấp mới kích hoạt. Cung cấp Vào làng, Tải, Cài đặt, Thoát. Không đưa cinematic vào đợt này.
- Hiệu thuốc và ngoại môn dùng chung khung giao dịch. Chỉ nêu loại tiền đúng với hàng, giá, số dư, sức chứa theo dữ liệu nếu có. Phân biệt mua, bán, góp và đổi. Không tạo bước nhấn đúp để giao dịch.
- Thất bại có nút thử lại và gợi ý theo đối thủ. Thắng dùng trang tinh đồ, đạo tâm đã chọn, kết quả lưu và hành động về tựa. Không ngụ ý còn chơi tiếp sau Trúc Cơ.
- Các trang mới đi qua một lớp điều phối. Game giữ quyết định, phát trạng thái và kết quả. Lớp giao diện chỉ đọc trạng thái và gửi ý định. Xử lý nhập theo lớp trên cùng. Trả focus đúng mục khi quay lại. Chuột chọn không đi xuyên xuống J/K hoặc lăn đổi góc. Không tự đặt lại tài nguyên, cooldown, tiến trình hoặc thời gian chiến đấu.
- Tách công cụ chụp, đo, sinh trạng thái mẫu khỏi HUD và vòng lặp chính sang công cụ chỉ dùng trong editor hoặc test sau khi được duyệt. Giữ API chiếu tọa độ và hiệu ứng sát thương cho người chơi. Không đưa FPS, cờ nội bộ hoặc đường dẫn máy vào menu.
- Sau duyệt mới dựng mẫu Godot. Ưu tiên HUD, chiêu và điều hướng tạm dừng. Tiếp theo là sổ, giao dịch và hội thoại. Sau cùng là xác nhận lưu/tải và trạng thái lỗi. Đây là thứ tự tích hợp trong cùng đợt thay UI.

## V. Tiêu chí cho lần duyệt tiếp theo

1. Trên 720p và 1080p, mọi phím chính và chỉ dẫn khẩn đọc được, kể cả khi đổi cả bốn góc. Không che tâm đòn vồ hay vùng ấn.
2. Khi đổi góc lúc Huyền Lân ra ấn, dòng không thể đỡ phải còn hiện. K phản kích không bị thông báo thưởng thay thế.
3. R trong sổ chỉ đổi ô. F sau khi đóng menu không tự đỡ. Chuột chọn nút không gây đòn đánh. Không thể vào nhầm lượt mới khi định tải.
4. Dùng bàn phím đi hết mọi mục và trở lại đúng vị trí. Kiểm tra khi tên dài, thiếu bạc, không đủ linh lực, đan đang hồi, cửa sổ mất tiêu điểm và có bốn lựa chọn thoại.
5. Không đổi luật 0.9.0. Nguồn hiển thị và giao dịch thống nhất. Hành vi hai ô lưu, phục hồi và mốc kết Trúc Cơ giữ nguyên. Chỉ thực hiện kiểm thử gameplay khi được phép.
