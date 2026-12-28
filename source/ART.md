# Hồ sơ hình ảnh

Dự án dùng công cụ [Agent Sprite Forge](https://github.com/0x0funky/agent-sprite-forge) từ bộ cài tại máy. Tệp kê khai ghi commit `dfdb45086a2a660443215f5780d73c1b0bae401a`. Forge Doctor xác minh 231 tệp. Kho Git gốc bị chặn tải qua mạng. Các script của Forge chỉ chạy trong giai đoạn sản xuất.

## Nguồn

- `art_source = host_image` cho cast, poses, wolf, trees và vista. Ảnh do công cụ ImageGen tạo theo `prompts.json`. Công cụ không trả tên phiên bản mô hình hoặc chi phí. Hình gốc nằm trong thư mục này và `art/vista.png`.
- Mẫu nhân vật được duyệt từ cast. Ảnh thứ nhất là mẫu cho poses, ảnh thứ tư là mẫu cho wolf. Các tư thế riêng được chọn và phát bằng GDScript. Phiên làm việc không có đường tạo video cho video2dsprite.
- Mô hình kiến trúc, cầu, địa hình, trúc tiền cảnh, đá, cỏ, nước, ánh sáng, hiệu ứng kiếm và HUD được dựng bằng mã. Phông chữ lấy từ hệ điều hành. Không kèm tệp phông riêng.
- Tiếng nước, bước chân và hiệu ứng giao đấu tổng hợp trong `game/sound.gd`. Nhạc tạo qua Sound không tải được về máy và không có trong bản phát hành.

## Quy trình

1. Chạy `source/pack.ps1` trong thư mục gốc để đặt các vùng sprite vào ô riêng. Bản cắt thử đầu tiên của cast có cảnh báo `source_edge_touch_frames`, value `[[1,1]]`, threshold `[]`, file `source/cast/pipeline-meta.json`. Đã chuyển đường cắt bên trái đuôi sói và thêm lề. Không dùng lần cắt thử cho runtime.
2. Chạy `generate2dsprite.py process` cho castGrid, posesGrid, treesGrid, wolf. Bản Windows dùng `source/forge_win.py` để thư mục tạm kế thừa quyền của thư mục dự án. Các thông số và kết quả kiểm tra nằm trong bốn tệp `pipeline-meta.json`. Cả bốn bộ cuối đều đạt kiểm tra hình học. Các cảnh báo môi trường ban đầu liên quan đến Python thứ hai trong PATH và FFmpeg bản phát triển. Dùng Python 3.14 với Pillow, NumPy, SciPy. Không dùng FFmpeg để cắt sprite.
3. Chạy Godot với `--headless -s source/pixels.gd` để đóng gói pixel của nhân vật. Sao chép các ảnh idle từ treesGrid vào art. Dùng lọc nearest cho nhân vật, neo giữa cạnh chân, giữ nguyên hướng phải rồi lật ngang trong game. Kiếm khách cao 100 pixel ở tư thế đứng, tương ứng 1,68 đơn vị thế giới. Không đo tầm đánh bằng viền ảnh.
4. `p0` là Lâm Vân. `p1`, `p2` là trưởng làng và A Liên. `p3` là yêu lang đứng. `p4–6` chạy, `p7–10` ra đòn, `p11` né, `p12` xuất chiêu. `p13–16` là các pha chạy, hạ đầu và vồ của yêu lang. Hai NPC dùng tư thế tĩnh.
5. Trước khi phát hành thương mại, kiểm tra lại quyền sử dụng và quy định công bố nội dung tạo bằng AI của kênh phát hành dự kiến. Bản Windows chưa được ký mã.


## Bổ sung 0.3

Tám tư thế nhìn trước và sau lấy mẫu từ ảnh gốc Lâm Vân và được ImageGen tạo qua host_image. Quầy thuốc, vò rượu, xe hàng, cụm hoa đá được tạo riêng. Lưu yêu cầu ở `art-v3.json`. Chạy pack.ps1 để căn lưới cho marketsGrid, rồi chạy Forge cho vertical theo lưới 2×4 và marketsGrid theo lưới 2×2 trước bước pixels.gd. Hai báo cáo hình học của Forge đều đạt. Các ảnh p17–p20 là tư thế quay lưng, p21–p24 là tư thế nhìn về trước. Tệp market1–market4 là vật trang trí gắn vào vị trí trong không gian 3D.


## Bổ sung 0.4

Các ảnh gốc do ImageGen tạo qua host_image. Xem yêu cầu trong `art-v4.json`. Ba ảnh `ground.png`, `surfaces.png`, `joinery.png` cung cấp 12 mẫu vật liệu. Ảnh `understory.png` được tách bằng Agent Sprite Forge theo lưới 2×2. Bản kiểm tra trong `understory/pipeline-meta.json` đạt yêu cầu. Bốn hình cây thấp được giữ riêng để tạo cụm đan xen ở ven suối và rìa rừng.

Để tạo lại thư mục `art/tiles`, chạy Godot với `--headless -s source/materials.gd` rồi `--headless --import` từ thư mục gốc. Giữ các tệp `.import` đi kèm để bật mipmap. Phần vân vật liệu lấy mẫu nearest với mipmap. Cảnh dùng bóng nắng thật, bản đồ bóng tiếp xúc tĩnh cho mặt đất, bóng mềm ở chân nhân vật và hiệu ứng chỉnh màu chung. Phản sáng trên suối được mô phỏng bằng shader. Rừng xa và một phần cây cỏ vẫn là ảnh phẳng đặt trong không gian 3D.


## Bổ sung 0.5.3

- Dùng ImageGen với p0, p17, p4 làm mẫu. Prompt và tham số ở `art-v53.json`. Ảnh RGBA gốc `traversal.png` gồm 6 ô 512×512. Chạy Godot với `--headless -s source/traversal_pixels.gd` rồi `--headless --import` để dựng lại riêng p25–30. Tách ô theo lưới, cắt theo alpha, lọc Lanczos rồi lượng tử hóa như pixels.gd. p25–27 là chu kỳ bám thang, đảo chiều ngang một nửa chu kỳ để đổi tay. p28–30 là lấy đà, bay và tiếp đất. Game dùng nearest, 0,0168 đơn vị mỗi pixel.
- ART-01/03 dùng các cụm đá tạo từ mã, vân đá chiếu theo ba trục, các dải địa tầng, vệt ẩm trên tường và rêu theo pháp tuyến. ART-02/04 dùng bóng nắng và đèn thật trên sprite qua silk.gdshader, giữ màu nền và viền sáng. Ở thang, kéo điểm hiển thị theo tia nhìn để bậc gỗ không cắt thân mà vẫn giữ tọa độ chân.
- ART-05/06/07 dùng chuyển động trúc, cụm lá MultiMesh ở sườn đá, lớp nước chảy, bọt, hơi nước và sương theo chiều sâu. Nước phản sáng mô phỏng. ART-08 chỉnh vùng mờ ở mép dưới, cân bằng màu và bám cao độ. ART-09 tổng hợp tiếng gỗ và thay đổi âm lượng, cao độ tiếng suối theo khoảng cách tới thác. ART-10 gom quầng đèn vào một MultiMesh, giới hạn đèn động và số cụm đá bờ xa.


## Bổ sung 0.6.0

- Giữ pipeline GL Compatibility, ảnh gốc và tỷ lệ sprite. Không phát sinh ảnh AI. Mọi thay đổi ở mốc này dùng GDScript và shader. Ánh sáng chính vàng nhạt, ánh sáng môi trường xanh ngọc. `sunlight.gdshaderinc` chiếu các vùng nắng qua tán theo hướng mặt trời trong không gian làng. Dùng cùng phép tính cho mặt đường, công trình, cây và áo nhân vật. Nếu xoay nắng ở hd_render.gd, điều chỉnh cả hướng chiếu trong hàm filtered_sun.
- `world.gd` ghi cường độ bóng tĩnh ở bến, đường làng và sân cao vào ba kênh RGB của một ảnh 704×512. `ground_light.gdshaderinc` pha theo độ cao và tính bóng dưới chân Lâm Vân theo khoảng cách ba chiều, tránh chiếu lên đường khác cùng XZ. Bóng đổ theo nắng vẫn dùng lưới đứng và bản đồ bóng của Godot.
- `depth_field.gdshader` sử dụng màu và độ sâu của cảnh đặc. Tái dựng vị trí bằng ma trận chiếu nghịch đảo theo hệ tọa độ của renderer. Dùng sáu mẫu phụ ở ngoài vùng nét. Màn sương thấp và tia nắng là hiệu ứng mô phỏng. F6 bật hoặc tắt lượt vẽ này. Sprite trong suốt và kiếm khí được vẽ sau lớp chiều sâu. `vignette.gdshader` chỉnh màu ở độ phân giải gốc trước HUD.
- Quầng đèn hướng về camera. Bụi nắng gồm 172 điểm trong một MultiMesh dùng seed riêng. Vệt sáng, phản quang dưới gấu áo và sương được mô phỏng, không dùng dò tia.

## Combat & Cultivation Arts · 0.7.0

Ảnh nguồn [combat70.png](combat70.png) gồm 4 cột, 3 hàng. [art-v70.json](art-v70.json) lưu prompt và thông tin tạo ảnh. Dùng lại sprite dự án làm tham chiếu cho Lâm Vân. Huyền Lân mang sừng ngọc và thân thú bốn chân.

Từ thư mục gốc chạy `godot --headless -s source/combat_pixels.gd` khi cần tạo lại p31–p42. Script tách ô theo vị trí, cắt vùng trong suốt, đưa về chiều cao riêng của từng thế và lượng tử màu. Sau đó nhập tài sản bằng `godot --headless --import`. Thao tác tạo lại sẽ ghi đè 12 PNG đầu ra.

- p31–p34 dùng cho thế tay không, quyền, cước và chưởng. p35–p38 dùng cho đỡ, kết ấn, triệu hồi và phản ứng trúng đòn.
- p39–p42 là các thế đứng, chạy, lấy đà và chồm của Huyền Lân. Ảnh lang dùng lại p13–p15 với sắc xanh ngọc, pháp tướng dùng p37 phóng lớn. Các thế tấn công dùng góc nghiêng và lật ngang.
- Dấu ấn, quỹ đạo phi kiếm và vòng báo chiêu được dựng tại thời điểm chơi. Màu công pháp lấy từ `TONES` của `game/cultivation.gd` cho cả hiệu ứng lẫn giao diện.

## Tu luyện · 0.8.0

[meditation80.png](meditation80.png) là bảng bốn tư thế Lâm Vân do ImageGen tạo từ p21, p0 và p36. [art-v80.json](art-v80.json) giữ prompt và nguồn tham chiếu. [meditation_pixels.gd](meditation_pixels.gd) tách bốn ô, neo trục qua khuôn mặt để giữ thân ổn định khi tóc và tay áo di chuyển. Để tạo lại p43–p46 chạy `godot --headless -s source/meditation_pixels.gd` rồi `godot --headless --import`. Thao tác này ghi đè bốn ảnh đầu ra.

p43 hạ gối, p44 ngồi xếp bằng, p45 kết ấn và p46 mở tay. Hạt linh khí, quầng dưới chân, cột sét và vòng đột phá được dựng trong không gian 3D theo pha thở. Sổ Tu luyện dùng lại sprite ngồi và bảng màu ngọc, vàng của HUD.

## Quyển I · 0.9.0

[art-v90.json](art-v90.json) lưu prompt và nguồn. ImageGen dùng p1 và p2 làm tham chiếu cho bảng chân dung [portraits90.png](../art/portraits90.png). Hai cột đổi trạng thái lo âu và nhẹ nhõm. Lão hái thuốc dùng tạm p1 đổi sắc. Hang cổ và các bệ ấn dùng lại hình học, vật liệu và ánh sáng của làng.

Nhạc không lời do Sound tạo, bản gốc [TrucKhe90.wav](TrucKhe90.wav) dài 64 giây. Bản Ogg dùng trong game có đoạn chuyển tiếp 2 giây để lặp. Dùng F10 tắt riêng nhạc. Không tạo phim mở đầu hoặc phim kết thúc trong mốc này.
