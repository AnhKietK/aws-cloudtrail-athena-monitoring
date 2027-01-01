# Tuần 4 – Kiểm tra luồng dữ liệu từ CloudTrail đến Athena

**Hoàng Anh Kiệt – 24110264 · Nguyễn Đặng Khánh Sơn – 24110318**

Ngày 30/12/2026, nhóm tạo rồi xóa Security Group `ct-week04-e2e-test` trong AWS Academy Learner Lab tại `us-east-1`. [Kết quả Q22](../../evidence/week-04/testing/q22-sg-lifecycle.csv) cho thấy hai thao tác có cùng Group ID, hai Event ID riêng và hai đường dẫn tệp trên S3. Nhờ đó, nhóm có thể truy lại từng thao tác sau khi tài nguyên thử nghiệm đã bị xóa.

![Luồng dữ liệu từ CloudTrail và Event history qua S3, Glue và Athena](../../architecture/architecture-final.png)

[Sơ đồ có thể chỉnh sửa bằng draw.io](../../architecture/architecture-final.drawio)

## 1. Chuẩn bị phiên kiểm thử

Nhóm sử dụng lại các tài nguyên đã [cấu hình ở tuần 2](../week-02/week-02-implementation.md). Trước khi tạo sự kiện mới, nhóm kiểm tra [hai bucket S3](../../evidence/week-04/testing/01-s3-buckets.png), mở [trail hiện có](../../evidence/week-04/testing/02-cloudtrail-before-start.png) và xác nhận [trạng thái Logging](../../evidence/week-04/testing/03-cloudtrail-logging-enabled.png).

| Thành phần | Cấu hình dùng trong lần kiểm thử |
| --- | --- |
| CloudTrail | Trail đa vùng `ct-trail-24110264-24110318` ghi sự kiện quản lý đọc và ghi. Log file validation đã bật. Tích hợp CloudWatch Logs đã tắt. |
| S3 lưu dữ liệu nguồn | Bucket `ct-logs-24110264-24110318` chứa nhật ký gốc dưới `AWSLogs/` và tệp đăng nhập đã thay nhãn dưới `week03-logins/`. |
| [Glue Data Catalog](../../evidence/week-04/testing/11-glue-tables.png) | Cơ sở dữ liệu `cloudtrail_db` có hai bảng `cloudtrail_logs` và `login_history_w03`. |
| [Athena](../../evidence/week-02/athena-glue/01-athena-settings.png) | Nhóm dùng `AwsDataCatalog`, workgroup `primary` và ghi kết quả vào `s3://ct-results-24110264-24110318/results/`. |

[Bảng nhật ký gốc](../../sql/create-cloudtrail-table.sql) đọc nhánh `CloudTrail/us-east-1/` của trail đa vùng. [Bảng đăng nhập](../../sql/week-03-login-history.sql) đọc riêng bốn sự kiện `ConsoleLogin` xuất từ Event history trong khoảng 11–23/12. Nhóm thay ARN và IP bằng nhãn trước khi tải tệp JSONL lên S3. Chỉ Q19 dùng bảng này.

## 2. Theo dõi một Security Group từ khi tạo đến khi xóa

1. **Tạo nhóm thử nghiệm.** Nhóm [đặt tên và gắn hai tag](../../evidence/week-04/testing/04-sg-create-config.png) `Project=CloudTrailAthena` và `Owner=24110264-24110318`. [EC2 xác nhận](../../evidence/week-04/testing/05-sg-created.png) Group ID là `sg-0f7e6cbd6b6ebbdde` và nhóm không có quy tắc inbound khi tạo.
2. **Tìm sự kiện tạo.** Nhóm lọc [Event history](../../evidence/week-04/testing/06-cloudtrail-event-history.png) theo `CreateSecurityGroup` và chọn bản ghi ngày 30/12. Trong [chi tiết sự kiện](../../evidence/week-04/testing/07-cloudtrail-event-detail.png), nhóm lấy Event ID, tên nhóm từ `requestParameters.groupName` và Group ID từ `responseElements.groupId`.
3. **Đối chiếu tệp gốc.** [Q18](../../evidence/week-04/testing/08-athena-q18-e2e.png) lọc theo Event ID, nguồn EC2 và vùng. Cột `"$path"` trong Athena cho biết [tệp trên S3](../../evidence/week-04/testing/09-s3-cloudtrail-logs.png). Nhóm mở [JSON đã giải nén](../../evidence/week-04/testing/10-s3-raw-event.png) và tìm thấy Event ID khớp với [CSV Q18](../../evidence/week-04/testing/q18-e2e.csv).
4. **Xóa đúng nhóm thử nghiệm.** Sau khi [kiểm tra tài nguyên liên quan](../../evidence/week-04/testing/15-sg-before-delete.png), nhóm xóa `ct-week04-e2e-test` và lưu [xác nhận của EC2](../../evidence/week-04/testing/16-sg-deleted.png). Nhóm tìm [sự kiện xóa](../../evidence/week-04/testing/17-cloudtrail-delete-history.png) và kiểm tra Group ID cùng giá trị `_return = true` trong [bản ghi CloudTrail](../../evidence/week-04/testing/18-cloudtrail-delete-detail.png).
5. **Ghép hai sự kiện.** [Q22](../../evidence/week-04/testing/19-athena-q22-sg-lifecycle.png) lọc theo hai Event ID và sắp xếp theo thời gian. Cả hai dòng có cùng Group ID và cùng loại danh tính `AssumedRole`. Giá trị `SUCCESS` trong truy vấn tương ứng với `errorcode IS NULL`. Đường dẫn S3 của sự kiện tạo trùng với Q18.

| Thao tác ngày 30/12/2026 | UTC | Giờ Việt Nam | Event ID |
| --- | --- | --- | --- |
| `CreateSecurityGroup` | 04:21:29 | 11:21:29 | `a3fb5571-a256-4abe-a664-c5f4489e731d` |
| `DeleteSecurityGroup` | 09:24:26 | 16:24:26 | `e479f94b-0d26-4525-9f90-529d625a4252` |

Security Group tồn tại **5 giờ 02 phút 57 giây**, bao gồm thời gian nghỉ giữa hai phiên Lab. Giá trị `AssumedRole` trong cột `identity_type` cho biết loại danh tính. Để xác định phiên thao tác, cần đối chiếu trường `userIdentity` của từng sự kiện trong CloudTrail.

## 3. Kiểm tra lại kết quả lịch sử

Nhóm đối chiếu Q19–Q21 với [số liệu tuần 3](../week-03/monitoring-summary.csv) và [báo cáo sự cố mô phỏng](../week-03/simulated-incident-report.md). Cả ba truy vấn đều khớp với dữ liệu tham chiếu.

| Truy vấn | Phạm vi và kết quả | Minh chứng |
| --- | --- | --- |
| Q19 | Trong mẫu đăng nhập ngày 11–23/12, cả 4 lượt đều thành công, với 1 nhãn danh tính và 3 nhãn IP. | [Ảnh Athena](../../evidence/week-04/testing/12-athena-q19-logins.png) · [CSV](../../evidence/week-04/testing/q19-logins.csv) |
| Q20 | Ngày 17/12 có 565 lượt gọi API, 213 lượt có lỗi thuộc 6 mã. `AccessDenied` chiếm 194/213 lượt lỗi (91,08%). | [Ảnh Athena](../../evidence/week-04/testing/13-athena-q20-api-errors.png) · [CSV](../../evidence/week-04/testing/q20-api-errors.csv) |
| Q21 | Bốn sự kiện ngày 17/12 cho thấy quy tắc TCP 8080 tồn tại 204 giây và Security Group của lần thử đó tồn tại 839 giây. | [Ảnh Athena](../../evidence/week-04/testing/14-athena-q21-incident.png) · [CSV](../../evidence/week-04/testing/q21-incident.csv) |

Quy tắc TCP 8080 thuộc nhóm thử nghiệm ngày 17/12. Với nhóm ngày 30/12, Q22 chỉ kiểm tra hai thao tác tạo và xóa. [Thiết kế cảnh báo](../week-03/alerting-design.md) vẫn ở mức đề xuất.

## 4. Chi phí và phạm vi hoàn thành

Hai bản xuất Cost Explorer cho kỳ 10–30/12 khớp theo từng ngày, với tổng tạm tính **0,0036741874 USD** cho toàn tài khoản Lab. Chi tiết theo dịch vụ ngày 30/12 còn trống tại thời điểm xuất. [Phân tích chi phí](cost-analysis.md) trình bày các khoản đã ghi nhận và cách giảm số lần chạy lại truy vấn khi lập báo cáo.

Nhóm đã xóa Security Group thử nghiệm. Hoàng Anh Kiệt đã quay và thuyết minh [video demo](https://drive.google.com/file/d/1SjEGNf7MaZKL3toRZYfWwdITgwwBkDeM/view?usp=sharing) thay mặt nhóm. [Các mốc trong video](demo-script.md) liên kết từng nội dung với minh chứng tương ứng.

Ngày 01/01/2027, nhóm [sao lưu 403 tệp và dọn tài nguyên](cleanup.md), sau đó kiểm tra lại chi phí trước khi kết thúc phiên Lab. [Báo cáo theo tháng](cost-analysis.md#4-đối-chiếu-sau-khi-dọn-tài-nguyên) ghi nhận 0,0059666988 USD phí sử dụng cho toàn tài khoản. Sau khi tính tín dụng, chi phí ròng xấp xỉ 0,00 USD. Chi tiết ngày 01/01 còn trống.

## 5. Phân công và công cụ hỗ trợ

Kiệt thực hành trên Lab, lưu minh chứng, phân tích chi phí, vẽ sơ đồ, quay demo, sao lưu, dọn tài nguyên và hoàn thiện tài liệu. Sơn rà soát SQL Q18–Q22, đối chiếu số liệu, lập báo cáo kiểm thử, soạn bản đầu của báo cáo tuần 4 và nhật ký, cập nhật README và ghi nhận giờ làm việc của hai thành viên. [Nhật ký tuần 4](../../worklogs/week-04.md#đối-chiếu-đóng-góp-trên-git) ghi rõ đóng góp của từng người trước và sau khi gộp commit.

Tuần 4, ChatGPT và OpenAI Codex hỗ trợ soạn và rà soát SQL, đối chiếu CSV, tính chi phí, vẽ sơ đồ, kiểm tra bản sao và biên soạn nhật ký, báo cáo. Sau khi Hoàng Anh Kiệt xác nhận từng thao tác, OpenAI Codex đã làm rỗng rồi xóa bucket nhật ký trên S3. Nhóm chịu trách nhiệm kiểm tra kết quả trên Learner Lab và giải thích các cấu hình, truy vấn.

[Ảnh và CSV kiểm thử](../../evidence/week-04/testing/) cùng [minh chứng chi phí](../../evidence/week-04/cost/) là căn cứ đối chiếu các số liệu trên.
