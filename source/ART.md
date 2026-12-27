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
