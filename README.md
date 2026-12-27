# Kiếm Vân · Trúc Khê

Bản chơi thử hình ảnh và chiến đấu 0.4, dành cho Windows x64. Trong một lần chơi, Lâm Vân nhận lời thỉnh cầu ở Trúc Khê, truy tìm Xích Diệm Lang rồi trở về báo tin. Có thể đi thẳng đến bờ đông để thử chiến đấu. Thời lượng ngắn, một khu vực liên tục và một trận giao đấu có thể chơi lại.

## Khởi động

- Bản đã xuất nằm ở `build/Windows/KiemVan.exe`. Giữ tệp PCK cạnh tệp EXE. Xem [hướng dẫn](HUONG-DAN.txt) để biết phím và luật chơi.
- Mở [project.godot](project.godot) trong Godot 4.8 stable rồi nhấn F5. Cảnh được dựng khi chạy. Editor 3D sẽ trống trước khi chạy.
- Màn hình mặc định toàn màn hình, viewport cố định 1920×1080. Dùng F11 để chuyển cửa sổ. Giao diện tiếng Việt ưu tiên Cambria và Segoe UI của Windows.

## Góc máy

Góc mặc định **4** nhìn chéo xuống 32°, xoay ngang −8° và lấy cả người chơi lẫn đối thủ vào khung khi giao đấu. Bấm **1** để hạ máy xuống 9°, **2** để trở về góc gốc 17,7° hoặc **3** để nhìn từ trên xuống 45°. Lăn chuột lên để nâng góc nhìn, lăn xuống để hạ. Chuyển cảnh kéo dài 0,55 giây. Có thể đổi ý giữa chừng và đổi góc ngay trong trận. Cách điều khiển, tầm kiếm và thời gian né giữ nguyên.

## Hình ảnh 0.4

Ở góc 4, máy đặt cách điểm ngắm 28 đơn vị, góc nhìn dọc khoảng 20,5°. Tiêu cự dài giúp đọc mặt tiền và độ cong cầu trong cùng khung hình. Sương di chuyển theo khoảng cách máy. Các dải mờ trên và dưới khung hình mô phỏng hiệu ứng thu nhỏ. Chiều sâu của sương lấy từ cảnh 3D.

Vân gỗ, ngói, đá, vôi, cửa và gạch sử dụng ảnh điểm nhỏ có mipmap. Đường làng pha đất, cỏ, rêu và phiến lát theo địa hình. Bóng tiếp xúc của công trình và bụi cây được tính vào một bản đồ khi dựng làng. Bóng chân nhân vật di chuyển riêng theo mặt cầu. Viền hứng nắng và màu phản chiếu trên áo được mô phỏng trong shader của sprite. Cánh hoa rơi và cụm cây thấp dùng MultiMesh. HUD được vẽ sau bước chỉnh màu.

## Thiết kế

Bản đồ gồm lữ quán, hiệu thuốc, thủy đình, miếu, cầu đỏ qua suối và rặng trúc. Camera phối cảnh theo chân nhân vật. Mái ngói, gỗ, trúc, bờ suối, đá và thảm cỏ được tạo thành cụm lưới 3D. Tán cây dùng các mặt phẳng có alpha, núi xa dùng tranh nền. Nhân vật là Sprite3D với khung pixel vẽ sẵn. Xem [hồ sơ hình ảnh](source/ART.md) về Agent Sprite Forge, nguồn ảnh và giới hạn của bản thử.

| Tệp | Chức năng |
|---|---|
| game/village_camera.gd | Bốn góc máy, chuyển góc, phối cảnh và sương |
| game/main.gd | Điều khiển, hội thoại, yêu lang, sát thương, tiêu hao và nhiệm vụ |
| game/geometry.gd và game/world.gd | Lưới, bố cục, vùng đi bộ, độ cao cầu |
| game/hud.gd | Màn hình đầu, ba thanh tài nguyên, liên kích, cửa sổ phản kích và kết quả |
| game/sword_fx.gd | Vệt kiếm, vòng tụ lực, đèn chiếu và vùng cảnh báo trên địa hình |
| game/sound.gd | Âm thanh môi trường và hiệu ứng tổng hợp |
| game/*.gdshader | Mặt nước, đất, cỏ, bóng tiếp xúc và xử lý màu |

## Kết hợp HD-2D với chiến đấu thời gian thực

Hai tham chiếu định hướng là [Wandering Sword](https://store.steampowered.com/app/1876890/) cho bối cảnh võ hiệp 3D kết hợp nhân vật pixel và [The Adventures of Elliot](https://store.steampowered.com/app/3483510/) cho giao đấu thời gian thực. Các tài sản đồ họa, bản đồ và hệ thống kiếm của Trúc Khê được làm riêng cho dự án.

- Mô phỏng diễn ra trên mặt XZ. Độ cao cầu lấy từ `Village.deck`. Mỗi nhân vật có một Sprite3D hướng về camera, một mặt phẳng đứng chỉ đổ bóng theo nắng và một bóng tiếp xúc tại chân. Lọc nearest giữ viền pixel. Nhân vật chính có tư thế đứng và chạy trước, sau, trái và phải. Các tư thế ra đòn vẫn dùng góc nghiêng, lật ngang theo hướng trái hoặc phải.
- Ánh sáng đèn lồng gần cầu và kiếm chiêu tác động lên lưới 3D. Vùng cảnh báo vồ là mặt phẳng có shader, cùng dùng điểm đích giới hạn của yêu lang. Quầng kiếm, dải chém và vòng tụ lực dùng ImmediateMesh trong không gian 3D. Chỉ số sát thương và lời nhắc được chiếu về giao diện 2D.
- Nhấn J liên tiếp để tạo chuỗi 25, 30, 43 sát thương. Cho phép đệm lệnh 0,24 giây với J. Mỗi lượt nối có thời hạn 0,81 giây tính từ lúc bắt đầu đòn trước. Đòn thứ ba trúng đích đẩy lùi và làm yêu lang khựng lại.
- Khi cú vồ chạm nhân vật trong thời gian bất tử của né, người chơi có 1,14 giây để nhấn K phản kích. Đòn này tốn 0 thể lực, gây 79 sát thương và có thể trượt nếu ngoài tầm. Vân Trảm tốn 40 linh lực. Kiếm khí quét đoạn di chuyển giữa hai khung hình trong 0,19 giây để không bỏ sót mục tiêu. Mỗi làn chỉ gây sát thương một lần.
- Bản 0.4 dùng một đối thủ. Các lệnh né, phản kích và thời gian hồi chạy độc lập với hoạt ảnh. Khi tạm dừng, R đổi rung camera, F giảm chớp sáng khi trúng đòn.

## Kiểm tra và xuất

Các lệnh PowerShell dưới đây dùng bản Godot 4.8 stable có trong PATH. Để xuất game, cần bộ export templates 4.8.stable cho Windows x64. Các ảnh đã đóng gói nằm trong `art/`, có thể chạy dự án mà không cần Python hay dịch vụ tạo ảnh.

```powershell
$godot = "Godot_v4.8-stable_win64_console"
New-Item -ItemType Directory -Force -Path build/Windows
New-Item -ItemType File -Force -Path build/.gdignore
& $godot --headless --import
& $godot --headless -s tests/smoke.gd
& $godot --headless --fixed-fps 30 -s tests/playthrough.gd
& $godot --headless --fixed-fps 30 -s tests/playthrough.gd -- angles
& $godot --windowed --resolution 1920x1080 -s tests/camera_views.gd
& $godot --windowed --disable-vsync -- bench readback high
& $godot --headless --export-release "Windows Desktop"
& $godot --headless -s source/licenses.gd
Copy-Item HUONG-DAN.txt build/Windows/
```

`tests/playthrough.gd` gửi sự kiện phím qua Input, không chỉnh máu, vị trí hay trạng thái nhiệm vụ. Khi chạy với Movie Maker, thêm `--windowed --write-movie build/final.avi` trước `--fixed-fps 30` và bỏ `--headless`. Thêm `-- angles` sau tên script để ghi lượt chơi có đổi góc máy. Tốc độ ghi video được cố định ở 30 khung hình mỗi giây.

Chế độ đo hiệu năng riêng chạy qua làng, cầu và bãi đấu, bỏ qua 50 khung đầu và thống kê 300 khung tiếp theo. Tùy chọn readback đọc lại khung hình từ GPU vào bộ nhớ CPU. Phép đo chỉ đại diện cho cấu hình thử nghiệm. Bản phát hành không nhận các tham số chụp và đo này.

## Phạm vi

Bản này hướng tới đánh giá hình ảnh, góc nhìn và nhịp giao đấu. Chưa có hệ thống lưu, phát triển cảnh giới, trang bị, nhạc nền, chữ ký số hoặc kiểm thử trên nhiều dòng GPU. Nguồn gốc hình ảnh và thông tin giấy phép được ghi để phục vụ bước rà soát trước phát hành."# KiemVanPixal" 
