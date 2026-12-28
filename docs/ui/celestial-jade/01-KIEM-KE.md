# Kiểm kê UI, UX và HUD · 0.9.0

**Phạm vi** · Bản Windows sau vá khởi động, gốc 1920 × 1080. Đọc tĩnh mã nguồn, cấu hình, danh mục tài sản và ảnh tham chiếu cũ. Không chạy bản mới hay chụp lại. Những lỗi có điều kiện được ghi là rủi ro dựa trên luồng mã. Chưa có số đo tốc độ vẽ, thử nghiệm người chơi hoặc kết quả đọc chữ trên GPU thực tế.

## Những phát hiện ảnh hưởng trực tiếp tới người chơi

| Ưu tiên | Bằng chứng trong mã | Hệ quả và đề xuất |
|---|---|---|
| P0 | [arts_ui.gd](../../../game/arts_ui.gd) dòng 102–108 chỉ hiện trạng thái khi thời gian gợi ý camera đã hết. [hud.gd](../../../game/hud.gd) dòng 133–136 vẽ tên góc máy cùng vùng giữa trên | Khi đổi góc trong lúc boss tích ấn, chỉ dẫn chữ “Không thể đỡ” bị ẩn. Vòng cảnh báo thế giới vẫn còn. Giữ chỉ dẫn né dưới thanh địch, chuyển tên góc ra mép phải hoặc trì hoãn. |
| P0 | [main.gd](../../../game/main.gd) dòng 343–404 xử lý sự kiện, [cultivation.gd](../../../game/cultivation.gd) dòng 122 đọc F đang giữ, [inner_path.gd](../../../game/inner_path.gd) dòng 205 cũng đọc F | Tạm dừng khi đang thiền rồi bật giảm chớp bằng F và tiếp tục khi F chưa nhả có thể khiến nhân vật đứng lên. Trong chiến đấu có thể vào thế thủ ngay. Tách thao tác đổi cài đặt, yêu cầu nhả phím đã dùng trong menu. |
| P0 | [journey_save.gd](../../../game/journey_save.gd) và [main.gd](../../../game/main.gd) dòng 354–364 | F5 thay lưu tay khi đủ điều kiện. Từ tạm dừng, nhấn lại F8/F9 tải ngay. Thiếu ngữ cảnh ô nào, ở đâu, tới chương nào. Mở xác nhận có tên ô, mặc định Hủy khi ghi đè hoặc mất tiến độ. Phân biệt tệp rỗng, hỏng, phiên bản mới và khôi phục dự phòng. |
| P1 | [hud.gd](../../../game/hud.gd) dòng 62–146, [chapter_ui.gd](../../../game/chapter_ui.gd) dòng 107–126 và [arts_ui.gd](../../../game/arts_ui.gd) dòng 51–108 | Các vùng nhập vai E ở y=805–858, thang ở 817–875, phản kích ở 830–884, thông báo tại 899, chiêu ở 914–972. Các khối có phần giao nhau về tọa độ và tự quyết định hiển thị. Từng điều kiện có thể loại trừ nhau. Dùng một nơi phân xử, không kết luận mọi trạng thái cùng xuất hiện. |
| P1 | [inner_ui.gd](../../../game/inner_ui.gd) dòng 124–134 và [chapter_ui.gd](../../../game/chapter_ui.gd) dòng 124–126 | Khối đan dược tại góc trái và phím nhật ký ở mép phải không trực tiếp chồng nhau. Vấn đề là nhiều phím dàn trên bốn vùng. N được gợi ý cả khi chưa giải ấn. L/I có thể bị từ chối im lặng. Dùng chung điều kiện khả dụng để hiện lời nhắc và lý do khóa. |
| P1 | [arts_ui.gd](../../../game/arts_ui.gd) dòng 72–86 | Khi hồi chiêu, tên chiêu bị thay bằng số. Thiếu linh lực chỉ thể hiện bằng màu. Q lặp lại dữ liệu tiêu hao và thời gian. Giữ biểu tượng, phủ vòng hồi và số, thêm ký hiệu giọt rỗng, lấy số từ mô hình. |
| P1 | [chapter_ui.gd](../../../game/chapter_ui.gd) dòng 46–106 so với [chronicle.gd](../../../game/chronicle.gd) | Số dòng theo tab, giá và chuỗi hàng có chỗ lặp với giao dịch. Thuộc tính hiển thị dễ lệch khi cập nhật. Dùng chung danh mục có ID và trạng thái mua được. |
| P1 | [hud.gd](../../../game/hud.gd) dòng 14–54, [project.godot](../../../project.godot) | Vẽ theo pixel cố định với viewport giữ tỉ lệ. 18 px ở 1080p tương đương 12 px ở cửa sổ 720p. Độ dài chữ Việt, dấu, fallback và số tiền lớn có thể tràn. Thiếu focus thật, điều hướng chuột và trạng thái vô hiệu hóa. |
| P2 | [main.gd](../../../game/main.gd) dòng 175–185 và [hud.gd](../../../game/hud.gd) dòng 255 trở đi | Gọi vẽ lại toàn bộ HUD mỗi khung, đo chữ từng lần. Hiệu ứng sát thương vẽ trước menu. Chia phần tĩnh và động, cập nhật theo tín hiệu. Chưa đo mức ảnh hưởng FPS. |

## 1. Cấu trúc hiện hành

- [village.tscn](../../../game/village.tscn) là scene duy nhất trong game. Gốc Node3D gọi [main.gd](../../../game/main.gd). Không có scene menu, tệp Theme, Button, Label hay hệ focus riêng. Phần chơi nạp Control HUD khi chạy. Giao diện nhận trạng thái thông qua đối tượng game.
- Nền TextureRect của cảnh ở lớp −2. [hd_render.gd](../../../game/hd_render.gd) đặt chỉnh màu ở lớp 1. HUD ở CanvasLayer 3. Nên giữ thứ tự này để độ sâu và màu cảnh không làm giảm nét chữ. Vòng vồ, ấn địch và hiệu ứng kiếm trong [sword_fx.gd](../../../game/sword_fx.gd) cùng [warning.gdshader](../../../game/warning.gdshader) thuộc thế giới 3D.
- [hud.gd](../../../game/hud.gd) là Control tùy biến với MOUSE_FILTER_IGNORE. Hàm vẽ chữ, hình thoi, thanh, viền, panel và ornament dùng chung. Các lớp [arts_ui.gd](../../../game/arts_ui.gd), [inner_ui.gd](../../../game/inner_ui.gd), [chapter_ui.gd](../../../game/chapter_ui.gd) là RefCounted mượn bề mặt vẽ của HUD. Các hàm vẽ gọi trực tiếp logic khả dụng, tên, định vị. Việc nhấn chuột trong thế giới xử lý tại main.
- Màu hiện có gồm nền #0B1D24, chữ #FFF5DF, vàng #FFDB95, ngọc #8AFAE9 cùng các biến thể từng tệp. Phông hệ thống tiêu đề Cambria → Times New Roman → Noto Serif. Nội dung Segoe UI → Arial → Noto Sans, trọng lượng 600. Không tìm thấy phông TTF/OTF đóng gói trong game hoặc art. Dùng nearest cho hình pixel. Chữ đo qua get_string_size, vẽ viền thủ công. Giao diện chủ yếu dùng chuỗi tiếng Việt trực tiếp.
- [art](../../../art) có p0…p46, ảnh chân dung 2 × 2 portraits90.png, vista.png, idle-1…4, market1…4, vật liệu tiles và nhạc. HUD cắt chân dung từ p21, tu luyện dùng p44/p45, hội thoại dùng atlas Trưởng làng/A Liên và sprite tạm cho lão. Chưa có thư viện biểu tượng chiêu, trang bị, phím, nhiệm vụ, tiền tệ hoặc bộ khung co giãn. Lấy lại chân dung và ảnh pixel đúng vai trò, tách nguồn gốc khỏi bản phác.
- [project.godot](../../../project.godot) không có mục input tùy chỉnh. Không thấy InputMap.add_action hay bộ gán phím động trong game. Godot vẫn có hành động UI mặc định của engine. Dự án đang đọc mã phím và nút chuột trực tiếp. Không có điều hướng gamepad do dự án định nghĩa.

## 2. Toàn bộ màn hình và lớp phụ

Có 10 giá trị mode. Nhiều trang dùng chung một mode, không phải mỗi dòng sau là một scene.

| Mode | Nội dung đang có | Nguồn |
|---|---|---|
| title | Tựa game, vào làng, tải tự lưu hoặc lưu tay, báo tệp lỗi, thoát | hud.title_screen, main |
| play | Khám phá, chân dung, ba tài nguyên, địa điểm, mục tiêu, tu vi, đan, stance, phím nhanh | hud.status, inner_ui.overlay, arts_ui.strip |
| play | Đánh sói, boss hai pha, ảnh lang, khóa địch, phá thế, hiệu ứng, combo, phản kích, đỡ, trạng thái bất lợi, sát thương, cảnh báo | hud.draw_effects, arts_ui, sword_fx |
| play | Gợi ý NPC, chuyển góc, thang, nhảy, bến, cửa hang, ba ấn, trận văn, đèn, gọi boss, thông báo và tự lưu | hud, chapter_ui.hint, crossing |
| play | Thiền, hòa nhịp và đột phá. Dừng thiền khi đi, né hoặc đỡ theo luật sẵn có | inner_ui.overlay, inner_path |
| pause | Bảng hướng dẫn, tiếp tục, rung, chớp, tắt tiếng, chế độ cửa sổ, thoát, tải và xác nhận bằng phím | hud.modal, main |
| book | Tàng Kinh Các, bảy chiêu, ngộ tính, học/nâng tầng, ba ô R/T/Y | arts_ui.book, cultivation |
| practice | Cảnh giới, Kinh mạch, Tâm pháp, Đan phòng. Điều kiện đột phá, nút huyệt, công thức và hiệu lực | inner_ui.panel, inner_path |
| journal | Nhật ký bốn dòng, túi đồ tám mục gồm sáu trang bị và hai đan. Đang chọn và đang mặc là hai thuộc tính riêng | chapter_ui.panel, chronicle |
| trade | Hiệu thuốc sáu giao dịch và ngoại môn hai giao dịch | chapter_ui.panel, chronicle |
| talk | Lời thoại, lựa chọn, phản hồi, lịch sử, độc thoại, khảo hạch, vấn tâm | chapter_ui.talk, chronicle |
| defeat | Thua yêu lang hoặc Huyền Lân, lời khuyên và thử lại | hud.modal, main.retry |
| victory | Tinh đồ, đạo tâm, tình trạng lưu, trở về tựa game hoặc thoát tại Trúc Cơ | hud.modal, journey_save |

**Khoảng trống** · Chưa có trang Nhân vật độc lập, trang Cài đặt đầy đủ hoặc màn chọn ô Lưu/Tải riêng. Trang bị và thiền đã có logic, cần nâng chất lượng trình bày. Không cần viết lại mô hình nhân vật, tài nguyên, chiến đấu, nhiệm vụ hay định dạng lưu chỉ để làm UI.

## 3. Bản đồ phím và xung đột

| Ngữ cảnh | Phím hiện hành |
|---|---|
| Tựa | Enter, Enter bàn phím số, Space hoặc chuột trái vào làng. Esc thoát. F8/F9 tải hai ô |
| Toàn cục | M tắt toàn bộ âm thanh, F10 nhạc, F6 chiều sâu, F11 toàn màn hình. Một số phím trên hoạt động cả khi đang mở sổ |
| Di chuyển | WASD hoặc mũi tên. 1–4 gồm bàn phím số hoặc con lăn đổi góc. E tương tác, nhảy và bám thang. W/S điều khiển trên thang. Enter dùng được cho truyện và NPC, không thay E ở thang và nhảy |
| Giao đấu | J/chuột trái nhẹ, K/chuột phải nặng hoặc phản, C đổi thế, giữ F đỡ, Shift khinh công, Space né, Q Vân Trảm, R/T/Y thi triển, Tab khóa, G thử thách, H dùng đan |
| Khám phá | L nhật ký, I túi đồ, V tu luyện, N thiền, B công pháp, F5 lưu tay có điều kiện, Esc hoặc F1 tạm dừng |
| Thiền | E hòa nhịp khi không đột phá. N đứng dậy, V mở sổ. Di chuyển và F có thể ngắt thiền. Space giữ chức năng né |
| Sổ công pháp | W/S hoặc ↑/↓ chọn, Enter học/nâng, R/T/Y gán hoặc đổi ô, B/Esc đóng |
| Tu luyện | A/D hoặc ←/→ chuyển tab, W/S hoặc ↑/↓ chọn, Enter thao tác theo trang, U dùng đan, N thiền, V/Esc đóng |
| Nhật ký, túi đồ, giao dịch | W/S hoặc ↑/↓ chọn, A/D hoặc ←/→ đổi giữa túi và nhật ký, Enter/E xác nhận, I/L/Esc đóng. Hai trang giao dịch do hội thoại mở |
| Hội thoại | W/S hoặc ↑/↓ chọn, E/Enter xác nhận, P mở lịch sử khi có nội dung. Trong lịch sử W/S duyệt, P hoặc phím khác trở về. Esc đóng lớp trên |
| Tạm dừng | R rung, F chớp, X thoát, F8/F9 hai lần để tải, Enter/Esc/F1 tiếp tục. F5 chỉ lưu trong play |
| Kết quả | Enter hoặc R thử lại khi thua, cùng hai phím trở về tựa khi thắng. Esc thoát |

**R** · Bốn nhóm hành vi gồm thi triển, gán ô, bật rung và xử lý kết quả. Nhánh mode hiện có return nên một lần nhấn R không đồng thời vừa thi triển vừa gán. R dễ gây nhầm nhất ở pause, defeat và victory khi thay đổi ngữ nghĩa hoặc bỏ màn. Giữ R/T/Y trong chiến đấu và Tàng Kinh Các. Đề xuất chuyển rung vào Cài đặt, nút kết quả dùng Enter với nhãn riêng. Giữ các phím tắt cũ qua tùy chọn tương thích nếu được duyệt.

**F** · Đỡ là trạng thái giữ phím, giảm chớp là nhấn một lần trong pause. Đề xuất giữ F cho thế thủ, điều chỉnh chớp bằng mục được chọn và Enter hoặc chuột. Dù dùng sơ đồ nào, sau khi đóng menu chỉ khôi phục hành động giữ nếu phím đã được nhả và bấm lại. Cùng quy tắc với W/S nếu dùng để chọn hay leo. Không đổi cửa sổ đỡ, tốc độ hoặc chi phí.

**Các rủi ro khác** · Trên tựa game, chuột trái ở bất kỳ đâu cũng bắt đầu. Khi thêm nút Tải cần bỏ bắt toàn màn hình. Esc đang vừa quay lại vừa thoát tại tựa/kết quả. I/L trong sổ đều đóng. Chuyển sang điều hướng theo nhãn cần duyệt. E đồng thời có mặt trong nhiều lời nhắc. Thứ tự xử lý hiện tại là hòa nhịp khi ngồi, tương tác truyện, vượt địa hình, trò chuyện. Chỉ hiển thị đúng hành động thực thi. B có thể mở trong giao đấu khi rảnh tay, V/I/L có điều kiện khác. Không đồng nhất chúng bằng cách tự khóa thêm.

## 4. Công cụ nội bộ và phần có thể dùng lại

- Chỉ dành cho nhóm phát triển · Các đối số editor như bench, readback, shot, combat, arena, bridge, high, các vị trí xuất phát dựng sẵn, force_sync, ghi ảnh và đo thời gian ở main.gd. Dữ liệu kiểm thử nằm ở tests, công cụ dựng ở source. [export_presets.cfg](../../../export_presets.cfg) loại tests, source, build. Cờ demo là tên tính năng của bản dựng. Biến demo trong main đọc đối số khi có đặc tính editor. Chưa thấy bảng debug bật trên HUD bản phát hành.
- Dành cho người chơi · Tên khu vực, số sát thương, cảnh báo, thanh phá thế, gợi ý tương tác, F6, F10, F11, phím lưu/tải và các tùy chọn giảm rung, giảm chớp. Không xóa vì giống chức năng kỹ thuật.
- Dùng lại · Quy tắc hiện có từ main, engagement, crossing, cultivation, inner_path, chronicle, qilin_trial và journey_save. Giữ kiểu đồng bộ góc máy bằng project/unproject, sổ lịch sử, ID nhiệm vụ và dữ liệu ô lưu. Chỉ chuyển dữ liệu cần hiển thị sang từng trang.
- Thay sau duyệt · Vị trí tuyệt đối lặp lại, chuỗi phím nhập cứng, màu cục bộ, đo chữ mỗi khung, xử lý pause vừa hướng dẫn vừa cài đặt, công cụ chụp/đo trong vòng lặp chính.
