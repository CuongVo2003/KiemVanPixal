# Kiến trúc Campaign V0.9.6 · Bản thử

## Phiên chơi và bản đồ

`game/campaign/launch.tscn` chọn Campaign mới, tải tay, tải tự động hoặc Sandbox. Cảnh `campaign.tscn` kế thừa vòng chơi của `game/main.gd`. Phiên chơi giữ nhân vật, motor vật lý, camera, âm thanh, võ học, tu luyện và HUD. Sandbox dùng `game/village.tscn` và `game/world.gd` cũ.

`region_host.gd` giữ trạng thái vùng theo ID trong phiên. `regions/region.gd` dùng lại hàm dựng hình và vật liệu từ World. Mỗi PackedScene xác định điểm xuất hiện, cửa, vùng đi được, điểm quan sát, vị trí NPC và cây thuốc. Hình học và va chạm được dựng khi chạy. Sáu scene đã đăng ký gồm Trúc Khê, nhà lão, hai khu [Rừng Thanh Trúc](THANH_TRUC_HAI_KHU.md), [Hang động cổ](HANG_DONG_CO.md) và [ngoại môn Thanh Vân](NGOAI_MON.md).

| Nguồn | Cửa | Đích | Điểm xuất hiện |
|---|---|---|---|
| truc_khe | home | herbalist_home | from_lane |
| herbalist_home | lane | truc_khe | from_home |
| truc_khe | forest | outer_grove | west |
| outer_grove | village | truc_khe | gate |
| outer_grove | inner | thanh_truc | west |
| thanh_truc | outer_exit | outer_grove | east |
| thanh_truc | enter_cave | ancient_cave | mouth |
| ancient_cave | leave_cave | thanh_truc | from_cave |
| truc_khe | to_court | outer_court | landing |
| outer_court | to_village | truc_khe | from_court |

Khi bấm E, hệ thống kiểm tra khoảng cách, nhân vật đứng vững và tình trạng chiến đấu. Dựng scene đích, kiểm tra ID và vị trí trước khi tháo scene cũ. Ghi thời hạn mọc lại theo ID cây, khôi phục dữ liệu của vùng đích rồi cập nhật nhân vật, va chạm, camera, ánh sáng, NPC và HUD. Chặn chuyển liên tiếp đến khi chạm sàn. Tự lưu vào lần an toàn tiếp theo theo nhịp của JourneySave.

## Nội dung tách khỏi scene

Các tài nguyên trong `game/campaign/content/` dùng `catalog.gd`. Tệp dữ liệu gốc không bị ghi khi chơi.

| Tệp | Nội dung |
|---|---|
| quests.tres | ID, tiêu đề, điều kiện mở và hoàn thành, ưu tiên mục tiêu, nhánh và tham chiếu hành động |
| dialogue.tres | Tên, lời thoại theo điều kiện, lựa chọn, chi phí, tác động, phần thưởng và mô tả điểm quan sát |
| forage.tres | Nhiệm vụ ẩn, địa điểm cần thu thập, manh mối và thông số sói xám |
| trails.tres | Hình dáng sơ đồ, lối mòn, địa danh và tên dấu mốc của vùng đã đến |
| river.tres | Sáu chặng, điều kiện và vị trí tương tác, thoại, lựa chọn, bàn đẩy ngọc, bài chia linh lộ và đường gợi ý |
| court.tres | Danh sách việc ngoại môn và chỉ dẫn theo khu vực, điều kiện nhận và trả việc nằm trong dialogue.tres |
| flags.tres | Giá trị mặc định cho các cờ trong một phiên mới |
| cinematics.tres | Mở đầu và phát hiện hang cổ có phụ đề và cho bỏ qua. Cảnh kết chưa phát trong Campaign |

`narrative.gd` chọn dòng đầu tiên thỏa các điều kiện, kiểm tra lại khi chọn, trừ chi phí rồi ghi biên nhận cho hành động một lần. Nhật ký, lịch sử thoại, giao dịch và trang bị kế thừa Chronicle. Giữ ID nhiệm vụ và quy ước tiến độ tương thích với gameplay đang có. Các chương sau mới có dữ liệu định hướng, chưa có vùng để chơi.

## Dữ liệu bền vững

`campaign_save.gd` dùng lại ghi tệp tạm, đọc kiểm tra, xoay bản dự phòng và khôi phục từ JourneySave. V2 yêu cầu đúng chế độ, phiên bản, ID vùng, điểm vào và cấu trúc dữ liệu. Tọa độ không an toàn được thay bằng điểm vào. Nếu bản chính hỏng, thử .bak. Nếu cả hai lỗi, thông báo tại menu. Không nhập ngầm ô của Sandbox.

| Phạm vi | Dữ liệu |
|---|---|
| Phiên | HP, linh lực, thể lực, tu vi, võ học, vật phẩm, trang bị, tiền, tiến độ, lịch sử, lựa chọn, phần thưởng đã nhận |
| Thế giới | Đồng hồ chơi, vùng đã thăm, nơi NPC cư trú, đã gặp hay chưa, mốc mở đầu |
| Mỗi vùng | Hạn mọc lại của cây theo ID và các điểm đã xem |
| Vị trí | ID scene, ID điểm vào, tọa độ và góc nhìn |

Các ô mới là `user://campaign-v2-court-auto.json` và `user://campaign-v2-court-hand.json`. Khi chưa có cả tệp và .bak, tìm ô cùng loại của 0.9.5 (cave), 0.9.4 (trail), 0.9.3 (grove), 0.9.2 (forest), rồi tới 0.9.1. Giữ ID thanh_truc cho nội vi để đọc được điểm lưu cũ. Giữ định dạng v2, không ghi ngược vào ô cũ. Sandbox mở qua menu dùng `sandbox-auto.json` và `sandbox-hand.json`. Bản 0.9.0 và scene demo chạy trực tiếp vẫn dùng `truc-khe-*.json`.

## Chạm trán trong rừng

Scene vùng khai báo `encounter`, hình chữ nhật `arena` và vị trí sói, điểm thử lại. Nội vi chỉ đặt Xích Diệm Lang khi đang nhận việc. Sói xám ở ngoại vi có phạm vi phát hiện riêng, dùng chung AI, khóa mục tiêu và va chạm. Khi thoát khỏi phạm vi truy đuổi, khóa mục tiêu được gỡ. Hạ sói xám được ghi trong vùng ngoại vi, không cập nhật nhiệm vụ chính. Vòng chiến đấu dùng lại bộ điều khiển chính và Engagement. Các giới hạn đuổi và rút lui dùng ngưỡng hiện có trên trục X. Bản đồ sau cần đối chiếu hai ngưỡng này nếu có hướng tiếp cận khác. Demo vẫn dùng ranh giới riêng khi arena trống.

Tiến độ trừ sói nằm trong `journey.quest`. Kiểm tra cửa hang cần tiến độ 2 và được ghi vào `areas.thanh_truc.inspected.cave` cùng `seen.cave`. Chỉ sau đó mới có lựa chọn báo tin. Biên nhận `report` khóa thưởng lặp. Khi nạp, phục hồi dữ liệu nhân vật trước khi quyết định có tái tạo sói. Ô lưu sai quan hệ giữa các mốc bị từ chối.

## Nhiệm vụ ẩn

Dùng dữ liệu riêng từng vùng trong `world.areas.outer_grove.inspected` để nhớ các điểm thu thập, kể cả khi đọc đơn thuốc sau khi hái. Nhật ký chỉ thêm mục khi tìm thấy vật khởi đầu. Các hành động `soup` và `remedies` được ghi biên nhận sau khi đủ điều kiện, có thể hoàn thành độc lập. Linh thảo vẫn có thời gian mọc lại, nấm là vật phẩm nhiệm vụ chỉ hái một lần.

[Đường rừng](DUONG_RUNG.md) thêm nhiệm vụ Quai gùi đứt. Trạng thái nằm ở cả hai vùng. Hàm all_samples đọc dữ liệu liên vùng cho nhật ký, kiểm tra ô lưu và hiển thị vật phẩm. Mỗi lần lấy vật chỉ ghi vào vùng đang đứng. Biên nhận basket_home điều khiển chiếc gùi đã sửa ở hiên nhà. Bản đồ F2 đọc tọa độ từ SceneState và chỉ mở các vùng đã ghé trong phiên Campaign.

## Chương 1 và ngưỡng khảo hạch

Nội vi mở cửa enter_cave sau báo tin. Cửa leave_cave đưa về from_cave trên bờ đông. Cùng quy tắc mở được áp dụng cho nhãn, đánh dấu bản đồ và lệnh chuyển vùng. Mốc report đã duyệt được dùng lại khi tải từ 0.9.4.

Ba ấn dùng chapter.sequence, chapter.flags.relic và các điểm đã chạm ở ancient_cave. Sự kiện awakening mở tuyến sông. Dữ liệu world.river lưu kết quả từng bước theo ID. world.strokes giữ thao tác đang dở, được kiểm tra bằng cách chạy lại các bước trên bàn. world.river_seconds đo thời gian mô phỏng từ khi thức tỉnh đến khi đồng ý ghi danh. Trạng thái đi theo phiên chơi và được lưu trong ô Campaign v2. Không lưu con trỏ UI.

Tuyến sông có hai phần. Ba mươi bước đầu rèn khả năng dẫn khí và giải quyết biến cố ở Trúc Khê. Đủ điều kiện mới dùng hệ thống đột phá có sẵn. Sự kiện first_breath đánh dấu kết thúc Chương 1. Ba bước sau dẫn tới lúc ghi danh. Khi world.seen.exam được bật, nhiệm vụ vol1.exam chuyển sang active, chưa trao tư cách đệ tử.

## Ngoại môn

Khi kết thúc hay bỏ qua cảnh ghi danh, to_court đưa người chơi tới sân tiếp dẫn. Ở ô cũ đã ghi danh tại bến nhưng chưa từng tới ngoại môn, lần tải đầu mở sân tiếp dẫn. Từ lần sau, tải đúng vị trí đã lưu. NPC của sân được khởi tạo khi tới vùng lần đầu. Cờ lamp yêu cầu đã nhận khảo hạch và ngồi đủ một nhịp tại đèn. Biên nhận join đi kèm cờ member, mở sổ việc và trao điểm cống hiến một lần.

Mỗi việc có cặp biên nhận nhận việc và trả việc. Đèn được ghi ở outer_court.inspected. Việc vận chuyển yêu cầu thêm biên nhận hand_parcel của A Liên. Chỉ có một việc đang làm. Kiểm tra liên kết giữa các trạng thái nằm trong campaign_save.gd. Dữ liệu Chương 3 vẫn khóa.

## Giới hạn mở rộng

Hiện chuyển đồng bộ. Cần đo thời gian dựng trước khi dùng cho vùng lớn. NPC mới cần đăng ký hình đại diện và ánh xạ người nói trong host. Logic chương và giao dịch vẫn dựa vào Chronicle, quy tắc điều kiện mới cần thêm vào bộ xử lý. Khi đổi ID đã phát hành cần chuyển đổi dữ liệu và kiểm tra save cũ. [Trúc Khê](TRUC_KHE.md) đã được duyệt. Rừng Thanh Trúc đã được duyệt. Ngoại môn đã có bản thử. Nội môn chưa được dựng.
