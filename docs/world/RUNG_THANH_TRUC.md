# Rừng Thanh Trúc · Thiết kế bản đồ 0.9.2

Bản một khu chưa được duyệt. Xem [bản thử hai khu](THANH_TRUC_HAI_KHU.md).

**Vùng thanh_truc thuộc [Chương 1](../narrative/volumes/VOL_01_PHAM_TRAN_VAN_DAO/CHAPTER_01.md), nối phía đông [Trúc Khê thôn](TRUC_KHE.md).** Linh thú dị biến dẫn người chơi tới hang động cổ. Chưa vào hang, chưa thức tỉnh Thiên Thư, chưa mở Luyện Khí. Tên linh thú, vật chứng, lời thoại và phần thưởng chi tiết là đề xuất kế thừa demo.

![Cầu trúc](../../build/v0.9.2/Forest/03-Cau-truc.png)

## Mục tiêu và luồng chơi

Cổng làng cho phép đi lại trước khi nhận việc. Khách đến sớm có thể xem dấu chân, tìm gùi và hái thuốc. Nhật ký hướng dẫn trở về thôn cảm tạ lão rồi nhận việc từ trưởng làng. Hai NPC vẫn ở thôn. Người chơi không bị tự động nhận nhiệm vụ khi qua cổng.

| Mốc | Tọa độ X / Z | Chức năng |
|---|---|---|
| Cổng thôn | 12,28 / 0 | E sang rừng tại điểm west. Khi về thôn đứng ở gate, bên trong cổng. |
| Đèn đỏ phía tây | −13,19 / 0 | E về thôn khi ngoài giao chiến. |
| Dấu chân | −7 / −0,92 | Dẫn về phía cầu trúc. |
| Nhánh phía bắc | −5,18 / −5,68 | Gùi bỏ lại và điểm hái thuốc. Trở về đường cũ. |
| Cầu trúc | 0 / 0 | Hai lan can ngăn ngã xuống nước. Qua cầu bằng đường bộ. |
| Vết cào | 3,44 / −1,77 | Gợi ý né và phản kích trước khi giáp mặt sói. |
| Bãi trống | 11,3 / −0,3 | Sói xuất hiện sau khi nhận việc. Có thể lui về cầu, hoặc thử lại từ bờ đông nếu thua. |
| Vách đá | 13,26 / −2,6 | Sau khi thắng, E xem khe đá. Trở về báo tin cho trưởng làng. |

Kích thước đường đi dựa trên bán kính nhân vật 0,30 và tốc độ 4,32 đơn vị mỗi giây. Không yêu cầu nhảy. Vùng giao chiến cách cầu một khoảng đủ để người chơi lùi, đổi hướng và sử dụng vật phẩm.

## Tiến độ và tài nguyên

- Nhiệm vụ chính dùng ID `vol1.mortal`. Mốc nhận việc, thắng sói, phát hiện hang và báo tin được kiểm tra riêng. Người chơi có thể trở lại rừng sau khi hoàn thành đoạn này.
- Giữ hệ chiến đấu, hồi phục khi sói rút về và thưởng hạ sói của demo. Sau khi thắng, sói không xuất hiện lại khi chuyển vùng hay tải lại. Báo tin nhận 36 bạc và 1 Tụ Khí Đan một lần.
- Linh thảo xuất hiện ở lối vào, nhánh phía bắc và bờ đông. Ba ID `orchid`, `fern`, `reed` lưu riêng thời gian mọc lại theo đồng hồ thế giới.
- Cảnh phát hiện có ba đoạn phụ đề trong game, được bỏ qua bằng Esc. Dấu mốc vẫn giữ khi bỏ qua.

## Hướng mỹ thuật

Tán trúc xanh che bớt nắng, đường đất nhận các mảng sáng ấm và lá rụng. Đèn đỏ đánh dấu đường về và hai đầu cầu. Tiếng nước lớn nhất khi đi ngang thác. Bãi trống giảm mật độ cây ở tiền cảnh để đọc được đòn vồ, vùng cảnh báo và thanh kỹ năng. Dây rủ, đá rêu và khe tối báo hiệu cửa hang.

[Xem kiến trúc](CAMPAIGN.md) · [Xem ảnh và kiểm thử](../../build/v0.9.2/Forest/BAO-CAO.md)
