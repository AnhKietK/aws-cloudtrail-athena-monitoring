# Sao lưu và dọn tài nguyên AWS ngày 01/01/2027

**Hoàng Anh Kiệt – 24110264 · Nguyễn Đặng Khánh Sơn – 24110318**

Sau khi quay [video demo](demo-script.md), nhóm đã xóa trail, hai bảng và cơ sở dữ liệu trong Glue Data Catalog cùng hai bucket S3 của đồ án. Lúc kiểm tra lần cuối, S3 hiển thị **0 bucket loại general purpose** trên tất cả các vùng. Nhóm đã lưu [số liệu chi phí](cost-analysis.md#4-đối-chiếu-sau-khi-dọn-tài-nguyên) trước khi kết thúc phiên Learner Lab.

## 1. Kiểm tra bản sao trước khi xóa

Nhóm xác nhận [trail đã ngừng ghi log](../../evidence/week-04/cleanup/01-cloudtrail-before-cleanup.png), kiểm tra [hai bucket](../../evidence/week-04/cleanup/02-s3-buckets-before-cleanup.png) và phân biệt [nhật ký gốc với dữ liệu đăng nhập](../../evidence/week-04/cleanup/03-s3-logs-before-cleanup.png). Sau khi đồng bộ về CloudShell, nhóm [đếm tệp](../../evidence/week-04/cleanup/04-cloudshell-backup-count.png) rồi [đối chiếu tên và kích thước](../../evidence/week-04/cleanup/05-s3-backup-verification.png) với S3. Cả hai bucket đều khớp và không có phiên bản cũ hoặc dấu xóa tại thời điểm kiểm tra.

| Bucket | Đối tượng khi sao lưu | Tệp trong ZIP | Đối tượng đã xóa | Xóa thất bại |
| --- | ---: | ---: | ---: | ---: |
| `ct-logs-24110264-24110318` | 330 | 327 | 330 | 0 |
| `ct-results-24110264-24110318` | 76 | 76 | 79 | 0 |

- **Nhật ký.** Ba đối tượng 0 byte có tên kết thúc bằng `/` là dấu thư mục. Bản sao chứa 207 tệp nhật ký CloudTrail, 119 tệp digest và một tệp JSONL đăng nhập.
- **Kết quả Athena.** Khi làm rỗng bucket, S3 ghi nhận nhiều hơn lúc sao lưu 3 đối tượng. Bản ZIP chỉ chứa 76 tệp tại thời điểm sao lưu. Nhóm chưa xác định nội dung của ba đối tượng phát sinh sau đó.

Nhóm đã [tải bản ZIP về máy](../../evidence/week-04/cleanup/06-local-backup.png), kiểm tra CRC của cả **403 tệp** và đọc được 326 tệp JSON nén. Cả hai sự kiện trong [CSV Q22](../../evidence/week-04/testing/q22-sg-lifecycle.csv) đều khớp với tên thao tác, Event ID và đường dẫn tệp trong bản sao. Phép kiểm tra CRC chỉ kiểm tra khả năng đọc lại dữ liệu trong ZIP. Nhóm chưa xác minh chữ ký của các tệp digest.

## 2. Trình tự và kết quả

| Thao tác | Kết quả quan sát | Minh chứng |
| --- | --- | --- |
| Xóa trail `ct-trail-24110264-24110318` | CloudTrail báo xóa thành công và danh sách Trails trống. | [Xác nhận](../../evidence/week-04/cleanup/07-cloudtrail-delete-confirmation.png) · [Kết quả](../../evidence/week-04/cleanup/08-cloudtrail-deleted.png) |
| Làm rỗng rồi xóa bucket nhật ký | S3 xóa 330 đối tượng, còn lại bucket kết quả. | [Làm rỗng](../../evidence/week-04/cleanup/09-s3-logs-empty-confirmation.png) · [Số lượng](../../evidence/week-04/cleanup/10-s3-logs-emptied.png) · [Xác nhận xóa](../../evidence/week-04/cleanup/11-s3-logs-delete-confirmation.png) · [Kết quả](../../evidence/week-04/cleanup/12-s3-logs-deleted.png) |
| Xóa hai bảng qua Athena | Nhóm xóa `cloudtrail_logs` và `login_history_w03`. | [Trước khi xóa](../../evidence/week-04/cleanup/13-athena-before-cleanup.png) · [Sau khi xóa](../../evidence/week-04/cleanup/14-athena-tables-deleted.png) |
| Xóa cơ sở dữ liệu | Lệnh `DROP DATABASE cloudtrail_db RESTRICT` hoàn tất. Danh sách chỉ còn `default`. | [Kết quả Athena](../../evidence/week-04/cleanup/15-athena-database-deleted.png) |
| Làm rỗng rồi xóa bucket kết quả | S3 xóa 79 đối tượng và xác nhận xóa bucket cuối cùng. | [Làm rỗng](../../evidence/week-04/cleanup/16-s3-results-empty-confirmation.png) · [Số lượng](../../evidence/week-04/cleanup/17-s3-results-emptied.png) · [Xác nhận xóa](../../evidence/week-04/cleanup/18-s3-results-delete-confirmation.png) · [Kết quả](../../evidence/week-04/cleanup/19-s3-results-deleted.png) |

**Vai trò của AI.** ChatGPT và OpenAI Codex hỗ trợ kiểm tra bản sao. Sau khi Hoàng Anh Kiệt xác nhận từng thao tác, OpenAI Codex đã làm rỗng rồi xóa bucket nhật ký trên S3. Các ảnh 09–12 ghi lại quá trình này.

## 3. Đối chiếu sau khi kết thúc Lab

Người đọc có thể dùng [bảng kiểm thử Q18–Q22](system-testing.md), [ảnh và CSV](../../evidence/week-04/testing/) cùng [báo cáo sự cố mô phỏng](../week-03/simulated-incident-report.md) để đối chiếu kết quả. Các truy vấn cần dữ liệu S3 và bảng tương ứng nếu muốn chạy lại. Nhóm giữ bản ZIP chứa nhật ký gốc ngoài kho mã nguồn.
