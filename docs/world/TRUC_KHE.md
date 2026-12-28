# Trúc Khê thôn · Map Design Document

**V0.9.1 · Golden Reference · Đã được chủ dự án duyệt**

[Chương 1](../narrative/volumes/VOL_01_PHAM_TRAN_VAN_DAO/CHAPTER_01.md) mở đầu bằng việc lão hái thuốc cứu thiếu niên. Phần làng cho người chơi làm quen với dân thôn, nhận việc, hái thuốc và tìm đường đến cổng rừng. Thôn chưa có giao chiến và chưa trao cơ duyên dẫn khí. Tình tiết chi tiết, phần thưởng và hình ảnh dưới đây là đề xuất cho bản duyệt.

![Hiên nhà lão](../../build/v0.9.1/Campaign/01-Truc-Khe.png)

## Địa hình và hướng nhìn

Trục đông tây chạy dọc dòng nước. Từ đường lát đá luôn có thể trở về phía nhà lão bằng cách đi sang trái. Đèn đỏ dẫn qua các quầy hàng. Hàng rào ngăn xuống sông, chừa lối ra cầu gỗ ở giữa. Người chơi tự đi về đông để thấy mái cổng và cây lá vàng.

| Mốc | Tọa độ x, z | Mục đích và tương tác |
|---|---|---|
| Điểm đầu | −6,35 / 0,48 | Đứng trong tầm nói chuyện với lão. |
| Nhà lão | −8 / −2,42 | E ở hiên để vào nhà. Cửa phía dưới trong nhà đưa về −8 / −0,4. |
| Lão hái thuốc | −5,66 / −1,04 | Xác nhận được cứu, mở lời nhờ của trưởng làng. |
| A Liên | 0,8 / −1,65 | Hồi sức, mua bán, nhận và trả việc phụ. |
| Bến nước | 0 / 6,1 | Quan sát bến và kiểm tra linh địa. Chưa đi thuyền. |
| Trưởng làng | 7,32 / −1,54 | Nhận việc trừ yêu sau khi gặp lão. |
| Cổng rừng | 12,28 / 0 | Ở bản thử 0.9.3, nhấn E để tới [ngoại vi Rừng Thanh Trúc](THANH_TRUC_HAI_KHU.md). |

## Nhịp chơi và phần thưởng

- **vol1.mortal** bắt đầu ở hiên nhà. Nói chuyện với lão, nhận việc ở trưởng làng để nhận 2 ngộ tính một lần. Từ 0.9.2, có thể đi qua cổng rừng và quay về báo tin. Chương 1 chỉ hoàn tất khi mở Luyện Khí theo Story Bible.
- **side.medicine** cho phép nhận việc ở A Liên trước hoặc sau khi gặp trưởng làng. Giao 3 linh thảo nhận 20 bạc, 2 Hồi Nguyên Đan và 4 cống hiến một lần. Người chơi có sẵn 2 nhánh. Có thể mua thêm hoặc đến gần cây thuốc có hoa vàng.
- Bốn điểm hái có ID riêng gồm `mint`, `bank`, `peony` và `grove`. Thời gian mọc lại là 45 giây chơi, kể cả khi ở trong nhà. Thời gian không chạy khi đóng game.
- Nhà lão có kệ dược liệu, bàn giã thuốc, chỗ nghỉ và cửa sổ nhìn ra ngoài. Đây là nội thất của thôn dùng kiểm chứng lưu và quay lại. Chưa có thêm NPC hay nhiệm vụ trong nhà.

## Hướng mỹ thuật đã duyệt

Giữ camera HD-2D của dự án. Mái ngói xanh và gỗ cũ lùi sau hàng đèn, đào hồng đánh dấu nhà lão, lá vàng đánh dấu cổng rừng. Tránh đặt vật cản cao ở giữa đường để nhân vật và dấu tương tác dễ đọc. Bến mở góc nhìn ra sông. Nội thất cắt mái, dùng ánh đèn vàng trên nền xanh sẫm. HUD Celestial Jade cập nhật địa danh theo scene.

[Hiệu thuốc](../../build/v0.9.1/Campaign/02-Hieu-thuoc.png) · [Bến nước](../../build/v0.9.1/Campaign/03-Ben-nuoc.png) · [Cổng rừng](../../build/v0.9.1/Campaign/04-Cong-thon.png) · [Nhà lão](../../build/v0.9.1/Campaign/05-Nha-lao.png)

Bản dựng 0.9.1 được giữ nguyên để đối chiếu. Cổng rừng trong ảnh 0.9.1 chỉ là mốc quan sát.
