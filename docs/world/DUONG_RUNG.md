# Đường rừng · 0.9.4

Bản thử để duyệt cùng [hai khu Thanh Trúc](THANH_TRUC_HAI_KHU.md). Tình tiết và phần thưởng dưới đây là đề xuất phụ, chưa đưa vào Story Bible. Chương 1 dừng ở bước báo tin về khe đá.

## Trải nghiệm

Người chơi có thể khám phá bờ tây nội vi trước trận đánh. Nhánh men theo suối dẫn tới một chiếc gùi còn lá thuốc. Khi nhặt gùi bằng E, nhật ký thêm **Quai gùi đứt**. Người chơi có thể lấy hai vật còn lại theo bất kỳ thứ tự nào. Chúng xuất hiện sau khi nhặt gùi. Không cần giết sói, nhận việc của trưởng làng hay tiêu hao linh thảo.

| Vùng | Dấu hiệu | Tương tác và thay đổi |
|---|---|---|
| Nội vi | Hốc cạnh thác, bờ tây | Nhặt gùi. Gùi rời khỏi mặt đất, hai manh mối hiện trong nhật ký. |
| Nội vi | Mé nam đầu cầu phía tây | Nhặt quai đỏ có khóa vàng. |
| Ngoại vi | Chân cột phía đông chòi trúc | Nhặt cuộn mây có đai đỏ. |
| Trúc Khê | Lão hái thuốc ở hiên tây | Chọn câu trả gùi. Nhận 8 bạc và 1 Hồi Nguyên Đan một lần. Gùi đã nối quai nằm cạnh lão khi quay lại. |

Nhật ký đếm ba vật và chỉ liệt kê những thứ còn thiếu. Khi đủ, nhân vật tự buộc quai. Không thêm hệ thống chế tạo. Lựa chọn giao gùi độc lập với nấm, tờ đơn, lời cảm tạ và báo tin.

## Bản đồ hành trình

Mở bằng F2 hoặc bấm Bản đồ khi an toàn. A và D chọn khu, W và S chọn mốc. Có thể bấm trực tiếp tên khu hoặc dấu trên sơ đồ. L mở nhật ký. Esc, F2 hoặc chuột phải đóng bản đồ. Không chuyển vùng khi xem sơ đồ. Đồng hồ thế giới ngừng chạy trong lúc xem.

Đường bờ và lối mòn vẽ cách đi ở mức khái quát. Bản đồ có thể hiện địa danh và lối ra ngay khi đến khu. Chỉ hiện những người đã gặp, vật đã tìm được và dấu vết đã xem. Các dấu mốc quá gần nhau được tách ra kèm đường chỉ. Chấm đỏ ứng với vị trí nhân vật. Khi xem vùng khác, hình thoi trên thẻ khu vực cho biết đang đứng ở đâu.

## Trạng thái

- ID nhiệm vụ là `hidden.basket`. ID kích hoạt `basket` tách khỏi `shelter` mà bản cũ dùng khi xem chiếc gùi.
- `world.areas.thanh_truc.inspected` chứa basket và strap. `world.areas.outer_grove.inspected` chứa cord. Không tạo bản sao của các vật này trong túi đồ.
- `receipts.basket_home` khóa phần thưởng. Từ chối ô có quai hay dây khi chưa nhặt gùi hoặc có biên nhận mà thiếu vật.
- Khôi phục vị trí, vật đã nhặt và NPC khi tải. Không lưu trang bản đồ đang xem. Chính sách ô lưu nằm tại [Kiến trúc Campaign](CAMPAIGN.md).
- Vị trí cửa, NPC, điểm quan sát và cây thuốc lấy từ scene. Nét vẽ sơ đồ và địa danh trong `content/trails.tres` cần được rà lại khi đổi địa hình.
