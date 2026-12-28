# Thanh Vân Tiên Tông · Ngoại môn · 0.9.6

Phần cốt lõi của Chương 2 theo Story Bible gồm khảo hạch, kết quả tư chất bình thường, gia nhập ngoại môn và được phép nhận việc. Lời thoại, bố cục sân và ba công việc dưới đây là đề xuất trong bản thử. Nội môn và Chương 3 chưa mở.

## Tuyến đi

Kết thúc hoặc bỏ qua cảnh gọi tên tại bến Trúc Khê sẽ đưa Lâm Vân tới cổng tây. Với ô 0.9.5 đã ghi danh ở bến nhưng chưa đến ngoại môn, lần tải đầu cũng đi thẳng tới đây. Nếu đã rời bến trước khi lưu, người chơi có thể quay lại bến bất cứ lúc nào và nhấn E. Cổng tây của ngoại môn luôn cho phép trở về. Mỗi lần đến thôn, người chơi đứng cách điểm lên đò để tránh chuyển vùng liên tiếp.

## Sân ngoại môn

| Khu | Mốc nhận biết | Chức năng |
|---|---|---|
| Cổng tây | Cầu gỗ, đèn đỏ, cờ xanh | Tiếp dẫn và về bến. Một khóm linh thảo gần hàng trúc. |
| Chính điện | Hai tầng mái, vòng đồng dưới chân đèn | Gặp trưởng lão, nhận khảo hạch, thử đèn rồi xác nhận nhập môn. |
| Sân đông | Bảng gỗ treo thẻ, chấp sự | Chọn việc, báo công, góp thảo dược và đổi cống hiến. |
| Lan can phía nam | Hai đèn đá, biển mây bên dưới | Hai điểm châm đèn có thể làm theo thứ tự bất kỳ. |
| Dược viên | Luống cây ở mép đông | Hai điểm linh thảo dùng chu kỳ mọc lại hiện có. |

Sân dùng kiến trúc mái ngói cong, cột đỏ, cờ ngọc, nền đá và lan can sáng màu. Màu lửa xanh phân biệt đèn khảo hạch với hai đèn dẫn đường màu vàng. Hai NPC dùng lại sprite nhân vật hiện có với sắc phục điều chỉnh và huy hiệu Thanh Vân trong hội thoại. Bản này chưa có chân dung mới riêng cho hai NPC.

## Khảo hạch

Nói chuyện với trưởng lão và chọn thử đèn. Vào vòng đồng bên phải, nhấn N và giữ yên hết một nhịp. Hệ thống thổ nạp hiện hữu ghi nhận nhịp thở. Nếu di chuyển sớm, có thể ngồi lại. Trở về gặp trưởng lão để nhận thẻ và 6 điểm cống hiến một lần. Mốc gia nhập hoàn thành vol1.exam và cho phép nhận việc. Ghi danh riêng chưa cấp tư cách đệ tử.

## Sổ việc

Có thể chọn bất kỳ việc nào trước. Mỗi lần nhận một việc, báo công cho chấp sự xong mới nhận việc khác. L mở nhật ký. Chọn Sổ việc ngoại môn để xem tình trạng từng việc. F2 hiển thị đường về và vị trí hai NPC.

| ID | Yêu cầu | Thưởng một lần |
|---|---|---|
| court.watch | Nhấn E châm sáng cả hai đèn dọc lan can phía nam | 4 cống hiến, 10 bạc |
| court.garden | Nộp hai linh thảo. Dùng được thảo dược mang theo. | 5 cống hiến, 1 Hồi Nguyên Đan |
| court.parcel | Đưa thuốc cho A Liên tại hiệu thuốc Trúc Khê rồi trở về | 8 cống hiến, 1 Tụ Khí Đan |

Chấp sự vẫn muốn chia dược liệu cho người dưới chân núi dù có ý kiến muốn giữ lại. Việc đưa thuốc tiếp nối chuyện ở Trúc Khê. Sau ba việc, có thể góp hai linh thảo lấy ba cống hiến nhiều lần hoặc đổi 12 cống hiến lấy Bùa Bình An một lần theo cơ chế cũ. Không có lối vào nội môn.

## Dữ liệu

Vùng outer_court nằm trong registry Campaign. Hình học ở regions/outer_court.gd. Mục tiêu và danh sách việc ở content/court.tres. Lựa chọn và thưởng ở content/dialogue.tres. Biên nhận nhận việc, giao hàng và trả việc được kiểm tra cùng trạng thái đèn trong campaign_save.gd. Không thay đổi bản đồ Sandbox hoặc Story Bible.
