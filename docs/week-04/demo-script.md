# Demo giám sát hoạt động tài khoản AWS bằng CloudTrail và Athena

[Xem video trên Google Drive](https://drive.google.com/file/d/1SjEGNf7MaZKL3toRZYfWwdITgwwBkDeM/view?usp=sharing)

Hoàng Anh Kiệt trình bày thay mặt nhóm. Video minh họa cách xác định phiên đã thay đổi quy tắc mạng, thời gian quy tắc có hiệu lực và tệp nhật ký chứa sự kiện.

## Các mốc trong video

Các mốc dưới đây là thời gian phát gần đúng theo bản xuất CapCut. Thời điểm của sự kiện AWS trong bảng kết quả dùng giờ UTC.

| Mốc | Nội dung | Minh chứng |
| --- | --- | --- |
| 00:00 | Giới thiệu tình huống. Trail đã tạm dừng ghi khi quay. Nhóm dùng các tệp đã lưu để phân tích. | [Cấu hình và phạm vi kiểm thử](system-testing.md) |
| 01:04 | Tìm tệp log trên S3 và phân biệt nội dung của log với tệp digest dùng để kiểm tra tính toàn vẹn. | [Tệp log trên S3](../../evidence/week-04/testing/09-s3-cloudtrail-logs.png) |
| 02:04 | Xem hai bảng trong AWS Glue và các trường giúp xác định danh tính, thao tác, thời điểm và vùng. | [Hai bảng trong Glue](../../evidence/week-04/testing/11-glue-tables.png) |
| 03:07 | Giới thiệu 10 truy vấn về đăng nhập, xóa tài nguyên và thay đổi Security Group. | [SQL điều tra](../../sql/week-02-investigation.sql) |
| 04:40 | Kiểm tra mẫu đăng nhập xuất riêng từ Event history. Cả 4 lượt đều thành công, với 1 nhãn danh tính và 3 nhãn IP. | [Kết quả Q19](../../evidence/week-04/testing/q19-logins.csv) |
| 05:22 | Phân biệt hai lần xóa Security Group ngày 17/12 và 30/12 bằng Group ID. | [Nhật ký kiểm thử](week-04-implementation.md) |
| 06:00 | Xác định phiên `voclabs` đã cho phép kết nối TCP tới cổng 8080 từ `10.0.0.1/32`. | [Báo cáo sự cố mô phỏng](../week-03/simulated-incident-report.md) |
| 06:46 | Dựng lại bốn thao tác ngày 17/12. Quy tắc có hiệu lực 204 giây. Security Group tồn tại 839 giây. | [Kết quả Q21](../../evidence/week-04/testing/q21-incident.csv) |
| 07:46 | Đối chiếu hai sự kiện tạo và xóa ngày 30/12. Hai dòng có cùng Group ID và trỏ tới hai tệp S3 khác nhau. | [Kết quả Q22](../../evidence/week-04/testing/q22-sg-lifecycle.csv) |
| 08:41 | Xem chi phí toàn tài khoản Lab. Giao diện làm tròn thành 0,00 USD. Tổng tạm tính trong CSV là 0,0036741874 USD. | [Phân tích chi phí](cost-analysis.md) |
| 09:08 | Kết luận về sự cố mô phỏng. Nhật ký xác nhận cấu hình đã thay đổi. Dữ liệu chưa đủ để kết luận có xâm nhập. | [Dòng thời gian sự cố](../week-03/simulated-incident-report.md) |

## Đối chiếu hai lần thử

Ngày 17/12/2026, nhóm thêm quy tắc lúc 10:06:06 UTC và thu hồi lúc 10:09:30 UTC. Khoảng thời gian này là 3 phút 24 giây. Từ lúc tạo đến lúc xóa nhóm bảo mật là 13 phút 59 giây.

Ngày 30/12/2026, nhóm dùng một Security Group khác để kiểm tra đường đi của dữ liệu qua CloudTrail, S3 và Athena. Có thể so sánh Event ID và đường dẫn S3 của sự kiện tạo trong [Q18](../../evidence/week-04/testing/q18-e2e.csv) với dòng đầu của [Q22](../../evidence/week-04/testing/q22-sg-lifecycle.csv). [Tệp SQL tuần 4](../../sql/week-04-testing.sql) chứa hai truy vấn này.
