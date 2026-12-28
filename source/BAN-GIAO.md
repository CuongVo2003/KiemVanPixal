# Kiếm Vân · Trúc Khê | 0.9.0 · Quyển I

Mở `build/v0.9.0/Windows/KiemVan.exe` hoặc giải nén `build/v0.9.0/KiemVan-Windows-x64.zip`. Bản 0.8.0 giữ riêng tại `build/v0.8.0/`. Xem [Story Bible](../docs/narrative/00_STORY_BIBLE.md), [phạm vi triển khai](NARRATIVE-0.9.md) và [phím chơi](../HUONG-DAN.txt).

- Phạm vi dừng khi Trúc Cơ. Các cơ chế tu luyện sau đó của 0.8.0 chỉ còn ở bản cũ. Không sản xuất cinematic, không phát hành công khai 1.0. Giữ nhãn phiên bản thử nghiệm cho các chi tiết chưa được duyệt.
- Trạng thái nhiệm vụ, lựa chọn, túi đồ và tiền nằm trong chronicle.gd. Vật phẩm sử dụng chung kho của inner_path.gd. Điểm cống hiến và bạc tách riêng. Ba ô trang bị tác động lên chỉ số, chưa đổi ngoại hình. Khảo hạch và giao dịch ngoại môn đặt tại Thủy Đình. Lão hái thuốc dùng biến thể sprite hiện có. Không bổ sung tất cả NPC trong danh sách định hướng.
- journey_save.gd ghi JSON phiên bản 1 ở `user://truc-khe-auto.json` và `user://truc-khe-hand.json`. Ghi tệp tạm, giữ .bak và khôi phục cảnh từ dữ liệu khi tải. F8/F9 ở màn hình đầu hoặc tạm dừng. Kết thúc tự lưu tại trang kết và không cho đi tiếp. Lưu tay riêng trước khi Trúc Cơ nếu muốn trở về chơi.
- Bản dựng ban đầu chưa chạy thử trước khi bàn giao. Các bài tự động 0.8 chỉ phản ánh tuyến cũ, đặc biệt hội thoại và điều kiện chiến thắng đã thay đổi. Chưa xác nhận chu trình lưu và tải trên máy người chơi.

## Bản vá khởi động 0.9.0

Sửa thụt dòng khi tự lưu trong `inner_path.gd` và khai báo kiểu tọa độ dòng hội thoại trong `chapter_ui.gd`. Đã chạy riêng `tests/startup.gd` với Godot 4.8 ở chế độ headless, từ màn hình đầu nhấn Enter vào làng, nhấn E mở hội thoại lão hái thuốc và Esc để đóng. Không xác nhận toàn bộ tuyến nhiệm vụ bằng bài này.

## Lịch sử 0.8.0

Phát hành chung một bản Windows x64 ở `build/v0.8.0/Windows/KiemVan.exe`. Các gói Windows và mã nguồn ở `build/v0.8.0/`. Đã giữ tệp nền `build/v0.7.0/TrucKhe-070-before-cultivation.zip`. Xem [hướng dẫn](../HUONG-DAN.txt) và [hồ sơ sprite](ART.md).

- `inner_path.gd` quản lý dữ liệu theo lượt chơi. Tách tu vi để đột phá, chân khí để mở huyệt, ngộ tính để học chiêu và linh lực để chiến đấu. Thất bại hoặc rút khỏi trận giữ tiến độ. Chưa lưu qua phiên. Giữ nguyên phím B của Tàng Kinh Các.
- `inner_ui.gd` vẽ sổ V, HUD, sơ đồ và nhịp thở. Mở sổ dừng nhịp chơi. N bắt đầu thổ nạp trên nền bằng ngoài chiến đấu. Chuyển động, đỡ, ra đòn hoặc rời chỗ ngồi sẽ ngắt thiền. Không đổi Space và E khi đang đi đường.
- Nhịp thường 3,6 giây. Mức cơ bản 10 tu vi, cộng 3 khi thông Khí Hải, 5 ở linh địa và 5 nếu hòa nhịp. Thanh Tâm Quyết nhân 1,4 và Tụ Khí Đan nhân 2. Tu vi chặn ở ngưỡng từng cảnh giới. Nhịp khi đầy vẫn cho chân khí và nguyên liệu, giữ lượt tăng tốc chưa dùng.
- Luyện Khí, Trúc Cơ, Kim Đan yêu cầu lần lượt 60 / 130 / 220 tu vi và 1 / 3 / 5 huyệt. Độ kiếp Kim Đan có ba lần bấm E đúng nhịp, mỗi chu kỳ 2,8 giây. Vùng nhận từ 61,5% tới 82,5%. Trượt được thử tiếp. Hủy nghi thức đặt lại số nhịp và giữ tài nguyên. Chỉ tiêu đan lúc thành công.
- Sáu điểm hái linh thảo hồi lại sau 45 giây chơi, kiểm tra khoảng cách 3D. Tâm pháp và huyệt điều chỉnh hồi phục, sát thương và giảm sát thương. Chỉ thưởng nguyên liệu chiến đấu lần đầu với mỗi đối thủ chính. Hồi Nguyên Đan dùng chung thời gian hồi 12 giây giữa H và Đan phòng.
- Hiệu ứng nằm trong `sword_fx.gd`, gộp các bụi linh thảo gần vào một bề mặt. Dùng lại nguồn sáng động, tùy chọn giảm chớp và rung. Âm thanh mới tổng hợp trong `sound.gd`. Chưa chạy game, kiểm thử hồi quy, chụp ảnh hoặc đo FPS theo yêu cầu. Các thông số cân bằng là giá trị thiết kế ban đầu.

## Lịch sử 0.7.0 · Combat & Cultivation Arts

Một bản cập nhật tích hợp trên nền 0.6.0. Mở `build/v0.7.0/Windows/KiemVan.exe` hoặc giải nén `build/v0.7.0/KiemVan-Windows-x64.zip`. Mã nguồn đóng gói tại `build/v0.7.0/KiemVan-Source.zip`. Bản nền được giữ tại `build/v0.6.0/TrucKhe-060-before-arts.zip`. Xem [phím chơi](../HUONG-DAN.txt).

- Giữ tuyến nhiệm vụ, địa hình, thang, bốn góc nhìn và hiển thị HD-2D. Bổ sung thế tay không, phòng thủ, khinh công, bảy công pháp, ba ô trang bị và thử thách tự chọn sau khi trừ yêu.
- `main.gd` giữ nhịp vật lý và xử lý đòn. `engagement.gd` truy vấn hình trụ, khối quét và hình cầu với capsule của từng bên. Lớp 32 cho mục tiêu chính, lớp 64 dùng chung lần lượt cho hai ảnh lang. Giữ kiểm tra vật cản và chênh cao. Tab ưu tiên duy nhất mục tiêu chính.
- `cultivation.gd` quản lý thế thủ, điểm, tầng và hồi chiêu. Đỡ thường tốn 16 thể lực và giảm 78% sát thương trước khi làm tròn. Thiếu thể lực gây vỡ thế 0,82 giây. Thanh phá thế của yêu lang và Huyền Lân có ngưỡng 100 và 130. Sau 2 giây không trúng đòn thanh giảm 14 điểm mỗi giây. Đầy thanh ngắt đòn trong 1,32 giây.
- `qilin_trial.gd` dùng lại vị trí đối thủ chính khi nhiệm vụ đã đạt bước 2. Huyền Lân có 920 máu, né trọng kiếm, vồ, chấn địa và thiên lôi. Khi còn 50% máu gọi hai ảnh lang 65 máu, luân phiên cảnh báo 0,84 giây. Các ấn cùng đợt chỉ gây một lần sát thương. Rút lui giữ kết quả trừ yêu. Thắng lần đầu cho 4 ngộ tính. Enter khi thua boss khởi động lại thử thách. Chỉ lưu tiến trình trong lượt chơi hiện tại.
- `sword_fx.gd` dùng bảng hướng vòng tròn tính sẵn, giảm số đỉnh theo bán kính, dùng chung nguồn sáng động. Âm thanh mới tổng hợp tại chỗ. Chưa chạy game, kiểm thử hồi quy, chụp ảnh hay đo hiệu năng bản này theo yêu cầu. Cân bằng và FPS cần được xác nhận khi mở lại bước kiểm thử.

## Lịch sử 0.6.0

Mở `build/v0.6.0/Windows/KiemVan.exe` hoặc giải nén `build/v0.6.0/KiemVan-Windows-x64.zip`. Giữ PCK cạnh EXE. Bản 0.5.3.1 ở thư mục riêng, có thêm tệp sao lưu `build/v0.5.3.1/TrucKhe-0531-before-rendering.zip`.

- Phạm vi [0.6.0](ROADMAP-0.6.md) gồm ánh sáng, bóng đổ và chiều sâu HD-2D. Xem [ART.md](ART.md) để biết quy trình dựng. Giữ nguyên tuyến di chuyển và logic chiến đấu, kể cả Tab khóa địch, E chọn thang, W/S điều khiển và Space né.
- F6 đổi trạng thái hiệu ứng chiều sâu trong phiên chơi. Nên so sánh ở gầm cầu, trên cầu thang, trước thác và khi khóa yêu lang. Vật liệu riêng của Lâm Vân vẫn ưu tiên hiển thị trên cảnh vật như bản vá trước. Việc xử lý từng vật che khuất thuộc mốc 0.6.2.
- Chưa chạy thử, chụp hình hoặc đo FPS trên bản này theo yêu cầu. Các số đo ở phần lịch sử chỉ áp dụng cho phiên bản tương ứng.

## Lịch sử 0.5.3.1

Bản vá đặt riêng tại `build/v0.5.3.1/Windows/KiemVan.exe`. Giữ bản 0.5.3 để đối chiếu.

- E chọn thang. Giữ W để leo lên, S để xuống. Thả phím giữ nguyên vị trí và khung hình. Đổi chiều bằng phím ngược lại. E hủy khi chưa bắt đầu leo. Tại khe suối E vẫn nhảy theo ngữ cảnh.
- Lâm Vân có vật liệu riêng ưu tiên hiển thị trước cảnh vật ở cả bốn góc máy. NPC và yêu lang giữ kiểm tra chiều sâu. Dùng chung phần tô màu và ánh sáng trong silk_common.gdshaderinc. Camera bám giữa hai đầu thang khi đang leo.
- Chưa chạy thử hoặc chụp lại theo yêu cầu. Các mốc tiếp theo ở [lộ trình 0.6](ROADMAP-0.6.md).

## Mốc 0.5.3 ngày 27/12/2026

Bản Windows ở `build/v0.5.3/Windows/KiemVan.exe`. Tệp EXE và PCK cần đặt cạnh nhau. Bản sao trước thay đổi ở `build/v0.5.2/TrucKhe-052-backup.zip`. Giữ nguyên các bản cũ.

- Tab khóa hoặc bỏ khóa một đối thủ. Tầm khóa 8, tự ngắt khi vượt 9,5 đơn vị, mất đường nhìn, đổi tầng, leo, nhảy hoặc mục tiêu bị hạ. Khi khóa, hướng di chuyển độc lập hướng tấn công. Camera kéo rộng khung theo khoảng cách. Space vẫn là né.
- `game/engagement.gd` truy vấn hình trụ cho kiếm, hộp quét cho Vân Trảm và cầu cho vồ. Hai Area3D dùng capsule riêng. Kiểm tra đường nhìn qua lớp sàn, vật cản và cổng chuyển địa hình. Tương tác NPC cũng dùng đường nhìn. Yêu lang truy đuổi qua cửa rừng trúc theo tuyến định sẵn trên bờ đông, quay về khi Lâm Vân leo khỏi bãi đấu. Chưa có điều hướng tự do khắp bản đồ.
- `game/ridge.gd` và `game/crossing.gd` nối sân Thủy Đình qua thác tới bậc đá phía đông. E chỉ có hiệu lực quanh bốn đầu mút. Nhảy hai chiều 1,05 giây, lên hoặc xuống thang 1,65 giây. Tạm bỏ va chạm lớp 5 trong lúc đi qua, vẫn quét capsule với sàn và tường. Không có nhảy tự do. Mô tả ART-01 đến ART-10 và nguồn sprite ở ART.md.
- Trước khi dừng các lượt kiểm tra theo yêu cầu, các bài smoke, engagement và ridge đã lần lượt đạt 49, 19 và 38 kiểm tra trong quá trình phát triển. Lượt nhiệm vụ đã hoàn tất ở khung 862. Không có kết quả hồi quy đầy đủ cho bản đóng gói cuối. Từ đây bỏ các bước chạy kiểm tra và chụp lại theo yêu cầu của chủ dự án.

## Mốc 0.5.2 ngày 27/12/2026

Mở `build/v0.5.2/Windows/KiemVan.exe` hoặc giải nén `build/v0.5.2/KiemVan-Windows-x64.zip`. Sao lưu trước thay đổi tại `build/v0.5.1/TrucKhe-051-backup.zip`. Xem hướng dẫn đi vòng ở HUONG-DAN.txt và lệnh kiểm thử trong README.md.

- `game/river_walk.gd` dựng bến −2,16, hai cầu thang 13 và 11 bậc, dốc ven suối khoảng 27° và sân Thủy Đình +1,80. Đường làng ở 0. Mặt nước ở −2,49. Hai dãy bậc có mặt va chạm nghiêng liền, dùng chung kích thước với lưới hiển thị. Các mặt sàn StaticBody3D ở bến và cầu độc lập. Trưởng làng dịch sang bên cạnh chân thang để chừa lối. Giữ đường sang bãi đấu.
- `game/character_motor.gd` điều chỉnh độ bám sàn theo chiều dài cú lao khi đang đứng trên nền. `game/world.gd` điều khiển hiệu ứng làm mờ cục bộ phần cầu trước nhân vật. Các góc máy, phím né và luật chiến đấu giữ nguyên. Tái sử dụng vật liệu, cây cỏ và sprite trong dự án.
- Kiểm thử smoke 49/49, physics 41/41, river_walk 24/24. Cả vòng xuôi và ngược dùng sự kiện bàn phím. Không mất bám sàn khi đi, chênh cao lớn nhất mỗi nhịp 0,03372. Nhiệm vụ thường và đổi góc hoàn tất khung 862. Thư mục bản dựng có `views.jpg` gồm 12 vị trí × 4 góc, `route.jpg`, `gameplay.jpg` và video `KiemVan-052.mp4` ghi bằng Godot Movie Maker khi chạy tests/river_walk.gd ở 30 FPS.
- RX 5600 XT, 1920×1080 GL Compatibility, tắt VSync, bench readback tuyến làng – cầu – bãi đấu. Góc 4 đạt 129,47 / 133,33 / 133,51 FPS, p95 9,44 / 8,97 / 9,06 ms. Góc 3 đạt 135,34 / 128,13 / 133,37 FPS, p95 8,99 / 9,38 / 9,09 ms. Chưa có kết quả FPS riêng đủ vòng bến.
- Mốc tiếp theo 0.5.3 tập trung vào combat, AI và NPC theo tầng. Yêu lang vẫn ở bãi phía đông. Leo và nhảy theo ngữ cảnh để sau khi xác minh chiến đấu không xuyên sàn.

## Lịch sử bàn giao

## Mốc 0.5.1 ngày 27/12/2026

Mở `build/v0.5.1/Windows/KiemVan.exe` hoặc giải nén `build/v0.5.1/KiemVan-Windows-x64.zip`. Giữ PCK cạnh EXE. Mã mới nằm tại gốc dự án. Các lệnh kiểm thử và đóng gói ở README.md. Phiên bản cũ vẫn ở `build/Windows`. Bản sao trước thay đổi nằm tại `build/v0.4/TrucKhe-04-f71b59a.zip`, gồm mã, tài sản, tài liệu, bài kiểm thử và bản Windows lúc tiếp nhận. Khi cần đối chiếu, giải nén vào thư mục riêng.

### Vật lý và điều khiển

- `game/character_motor.gd` quản lý CharacterBody3D cao 1,68, bán kính 0,30. Gốc ở chân. Tốc độ 4,32 đơn vị/giây, gia tốc rơi 22, vận tốc rơi tối đa 35, bám sàn 0,18, giới hạn dốc 42°. Đây là thông số thử nghiệm. Kiểm tra tiếp đất bằng is_on_floor và hướng bóng bằng get_floor_normal.
- `game/main.gd` chạy mô phỏng 60 Hz, nội suy vị trí hiển thị của Lâm Vân cho sprite và camera. Biến hero đọc vị trí thân vật lý. Chỉ gán trực tiếp khi đặt lại vị trí, chụp cảnh hoặc chạy đo tự động. XZ là hướng chạy, Y là độ cao. Tư thế chạy và tiếng bước chân dựa trên dịch chuyển thực. Mở hội thoại dừng chạy.
- `game/world.gd` lấy lưới hai bờ làm mặt va chạm và tạo mặt cầu liền theo 28 ván. Tách lớp sàn, vật chắn, người chơi, NPC. Các khối va chạm bao mép bản đồ, bờ suối, lan can, dãy quầy và cột đèn. Cây cỏ và đá nhỏ vẫn là cảnh trang trí. Bản đồ chưa có lối dưới cầu. Hai sàn chồng nhau và dốc 60° là mẫu riêng của tests/physics.gd.
- Đánh thường, Vân Trảm và cú vồ có kiểm tra chênh cao 0,85 cùng tia kiểm tra vật chắn ở độ cao 0,8. Hội thoại kiểm tra khoảng cách 3D và độ chênh cao. Yêu lang vẫn dùng giới hạn bãi đấu. Chưa có hitbox/hurtbox và điều hướng nhiều tầng hoàn chỉnh.

### Kiểm chứng

Smoke 49/49, vật lý 30/30. Hai lượt chơi tự động ở 30 FPS cố định hoàn tất khung 854, gồm cả lượt đổi góc. EXE chạy kiểm tra khởi động 180 khung. Xem 20 góc máy trong `build/v0.5.1/views.jpg`, ảnh khi chạy nhiệm vụ trong `gameplay.jpg` và `play-dialogue.png` cùng thư mục.

Godot 4.8 stable, GL Compatibility, RX 5600 XT, 1920×1080 cửa sổ, tắt VSync, bench readback, bật log chi tiết. Bỏ 50 khung đầu, tính 300 khung mỗi lượt. Chỉ số Gameplay step đo riêng thời gian CPU của step, không gồm dựng hình hay toàn bộ xử lý của engine.

| Góc | FPS trung bình từng lượt | p95 mỗi khung (ms) | p95 Gameplay step (µs) |
|---|---|---|---|
| 4 | 126,4 / 120,1 / 124,0 | 9,97 / 10,36 / 10,07 | 284 / 244 / 272 |
| 3 | 129,4 / 123,4 / 126,7 | 9,58 / 9,88 / 9,62 | 266 / 260 / 259 |

### Thứ tự tiếp theo

1. **0.5.2 P0** — Ba tầng, cầu thang có dốc va chạm ẩn, đường dốc, chỉnh cao độ quanh cầu để đi bên dưới. Giữ bãi đấu trên một tầng trong lúc dựng thử.
2. **0.5.3 P0** — Hitbox/hurtbox 3D, đồng bộ AI, NPC, vùng báo đòn và vật chắn theo tầng. Kiểm tra không gây sát thương hoặc tương tác xuyên sàn.
3. **0.5.4 P1** — Sau khi đạt kiểm tra combat, bổ sung leo thang và nhảy theo ngữ cảnh, tư thế và camera chống che khuất. Giữ Space để né. Không thêm nhảy tự do.
4. **0.5.5 P1** — Hoàn thiện mỹ thuật HD-2D, ánh sáng, nước và hiệu năng.

---

# Hồ sơ lịch sử 0.4

## Bắt đầu

Mở thư mục chứa `project.godot` trong Codex. Trên máy ban đầu thư mục là `C:\KiemHiep`. Trao đổi với chủ dự án bằng tiếng Việt. Đọc `README.md`, `HUONG-DAN.txt` và `source/ART.md`, rồi đối chiếu với mã hiện tại. Bản 0.4 là mốc tham chiếu lịch sử. Ưu tiên yêu cầu mới nhất của chủ dự án.

Ở thời điểm bàn giao, kho Git trên máy ban đầu chưa có commit. Tệp chưa được Git theo dõi vẫn là sản phẩm đang làm. Giữ bản sao trước khi thay đổi lớn. Gói bàn giao chứa mã nguồn và ảnh mẫu, không kèm lịch sử Git, trình sửa Godot hay bộ mẫu xuất Windows.

## Trải nghiệm cần giữ

- Bản chơi thử hình ảnh và chiến đấu hướng tới phát hành thương mại. Một bản đồ liên tục gồm làng Trúc Khê, cầu Vọng Nguyệt và rừng Thanh Trúc. Lâm Vân gặp trưởng làng, qua cầu đánh Xích Diệm Lang rồi quay về báo tin. A Liên có thể hồi phục cho người chơi.
- Game hành động thời gian thực. Giữ chuỗi ba đòn nhẹ, đòn nặng, né hoàn hảo, phản kích, Vân Trảm, vùng báo vồ, máu, linh lực, thể lực và khả năng chơi lại. Xem phím trong `HUONG-DAN.txt`.
- Phong cách Cinematic HD-2D Xianxia. Tham khảo Wandering Sword về bố cục võ hiệp và The Adventures of Elliot về độ rõ khi giao đấu. Dùng thiết kế và tài sản nguyên bản. Đánh giá bằng ảnh chụp trong game ở cùng vị trí, kể cả khi nhân vật di chuyển.
- Giữ chất liệu gợi pixel, kiến trúc gỗ ngói có chi tiết, chuyển tiếp đất, cỏ, đá và nước tự nhiên. Nắng ấm, vùng tối xanh ngọc, bóng tiếp xúc, sương xa và bố cục nhiều lớp. Giữ đường viền nhân vật sắc nét và vùng báo đòn dễ đọc. Tránh quay lại các khối 3D màu phẳng.
- Bốn góc máy đổi bằng phím 1–4 và lăn chuột. Góc 4 mặc định nhìn xuống 32°, xoay ngang −8°. Kiểm tra che khuất khi đi sát mép tây, qua cầu và khi đánh ở bờ đông.

## Cấu trúc dự án

Godot 4.8 stable, GDScript, GL Compatibility, mục tiêu Windows x64 1920×1080 ở 60 FPS. Cảnh `game/village.tscn` dựng thế giới khi chạy. Nhấn F5 để xem. Editor 3D ban đầu có thể trống.

| Tệp | Vai trò |
|---|---|
| `game/main.gd` | Trạng thái, điều khiển, nhiệm vụ, chiến đấu, tư thế sprite |
| `game/world.gd`, `game/geometry.gd` | Địa hình, lưới, công trình, cây cối, giới hạn đi bộ |
| `game/village_camera.gd` | Góc máy, chuyển góc, bám mục tiêu và sương |
| `game/*.gdshader` | Vật liệu, nước, bóng, cây, nhân vật, xử lý màu |
| `game/hud.gd`, `game/sword_fx.gd`, `game/sound.gd` | UI, kiếm chiêu, âm thanh |
| `art/` | Hình ảnh game đang dùng |
| `source/` | Ảnh nguồn, quy trình Agent Sprite Forge, hồ sơ hình ảnh và đóng gói |

Đã có sprite để chạy offline. Khi cần tạo thêm, kiểm tra Agent Sprite Forge ở máy hiện tại và đọc quy trình trong `source/ART.md`. Đường dẫn cũ tới các script là `C:\Kiemlai\.agents\skills\generate2dsprite\scripts`. Không giả định tài khoản mới có cùng công cụ. Giữ ảnh gốc và kết quả đã được chọn.

## Cách kiểm tra

1. Xem hình trong `build/reference-0.4/` nếu giải nén gói bàn giao. Trên máy gốc cũng có `build/TrucKhe-compare.jpg` và video `build/KiemVan-04.mp4`. Chụp mốc riêng trước khi chạy lại `tests/camera_views.gd` vì script ghi đè ảnh cùng tên trong `build/`.
2. Dùng các lệnh trong README. Nếu máy chưa có thư mục build, tạo `build/Windows` và `build/.gdignore` trước khi nhập tài nguyên. Chạy `tests/smoke.gd`, `tests/playthrough.gd` và biến thể `-- angles`. Kiểm tra ảnh 5 vị trí × 4 góc. Với góc mặc định dùng `-- bench readback`, với góc cao thêm `high`.
3. Mốc cũ đạt 49/49 kiểm tra, hoàn thành nhiệm vụ và trung bình 152 FPS ở góc 4 trên RX 5600 XT qua 300 khung hình. Đo lại cho bản mới. Nêu rõ mọi phần chưa kiểm chứng.
4. Khi bàn giao bản chơi, xuất Windows với export templates 4.8.stable và chạy thử EXE. Giữ EXE và PCK cạnh nhau. Script `source/bundle.py` dùng Git để liệt kê nguồn nên cần chạy trong kho Git đúng thư mục gốc. Lưu bản cũ trước khi ghi đè ZIP.

## Gợi ý cho vòng 0.5

Nếu chủ dự án chưa chỉ định ưu tiên khác, có thể bắt đầu bằng chuyển động kiếm khách. Bản 0.4 có tư thế chạy bốn hướng nhưng đòn đánh chủ yếu dùng góc nghiêng lật trái/phải. Thử cải thiện một đòn nhẹ trước, kiểm tra hướng chém, vị trí chân, nhịp trúng đòn và vệt kiếm ở bốn góc. Giữ nguyên thông số chiến đấu khi chỉ sửa hình ảnh. Các hướng tiếp theo có thể là chuyển động NPC, ánh sáng động trên sprite và phản chiếu mặt suối. Đây là gợi ý, chưa phải yêu cầu đã chốt.
