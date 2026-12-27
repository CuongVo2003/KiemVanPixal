# Kiếm Vân · Trúc Khê | Bàn giao bản 0.4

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
