# Tuần 3 — Phân tích hoạt động tài khoản trên AWS Learner Lab

Hoàng Anh Kiệt - 24110264  
Nguyễn Đặng Khánh Sơn - 24110318

**Mục tiêu.** Xác định danh tính nào gọi API, yêu cầu nào gặp lỗi, IP đăng nhập nào xuất hiện lần đầu và khi nào cần báo cho người trực. Nhóm dùng dữ liệu từ trail và bản xuất Event history trong cùng tài khoản ở `us-east-1`. [Bảng kết quả](week-03-query-results.md) liên kết từng câu SQL với ảnh và CSV.

## 1. Kiểm tra nguồn log

Ngày 23/12/2026, nhóm mở [hai bucket của dự án](../../evidence/week-03/01-s3-buckets.png). Tại `ct-logs-24110264-24110318`, nhánh `AWSLogs/.../CloudTrail/us-east-1/2026/12/17/` có [21 tệp nhật ký](../../evidence/week-03/02-s3-cloudtrail-logs.png). Trail đã dừng ghi sau buổi thực hành trước. Athena vẫn có thể đọc các tệp đã lưu.

Nhóm chọn `AwsDataCatalog`, database `cloudtrail_db`, workgroup `primary` và Athena engine 3. [Bảng cloudtrail_logs](../../evidence/week-03/03-athena-cloudtrail-table.png) dùng [định nghĩa của tuần 2](../../sql/create-cloudtrail-table.sql). Thư mục kết quả là `s3://ct-results-24110264-24110318/results/`. Nhóm giữ riêng hai loại dữ liệu.

| Bảng | Nguồn | Khoảng quan sát | Mục đích |
| --- | --- | --- | --- |
| `cloudtrail_logs` | Tệp gốc trong nhánh CloudTrail của bucket log | 17/12, 09:54:46–11:01:29 UTC | API theo giờ, dịch vụ, lỗi và kiểm tra đăng nhập |
| `login_history_w03` | Bản xuất Event history được gắn nhãn tại `week03-logins/` | Các ngày 11, 17, 18 và 23/12 | Đăng nhập theo IP và lịch sử từng danh tính |

## 2. Phân tích API và tìm nguyên nhân Q14 trống

Chạy riêng các câu trong [week-03-monitoring.sql](../../sql/week-03-monitoring.sql). Q11 kiểm tra nguồn bằng số sự kiện duy nhất. Q12 phân theo giờ và danh tính, Q13 phân theo dịch vụ và tên thao tác. Dùng `COUNT(DISTINCT eventid)` để một mã sự kiện không lặp trong cùng nhóm. Tổng theo hai cách đều là 565.

Q14 lọc `ConsoleLogin`. Tất cả 565 sự kiện trong mẫu đều có loại `AwsApiCall`. Khi Q14 trả về 0 dòng, nhóm so thời gian của Q11 với thời gian đăng nhập trên Console. Bốn lần đăng nhập đều nằm ngoài khoảng quan sát. Vì thế, nhóm giữ cả CSV rỗng và ảnh Completed để mô tả giới hạn nguồn.

## 3. Bổ sung bốn sự kiện đăng nhập

1. Tại [CloudTrail Event history](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/view-cloudtrail-events-console.html), chọn `Event name`, nhập `ConsoleLogin` và kiểm tra Region. [Danh sách](../../evidence/week-03/cloudtrail/04-console-login-history.png) có bốn bản ghi. Nhóm tải bản JSON đã lọc.
2. Sắp xếp theo giờ UTC. Thay cùng một ARN bằng cùng nhãn `ROLE-01` và mỗi địa chỉ IP bằng một nhãn nhất quán theo thứ tự xuất hiện. Chỉ giữ `eventid`, `eventtime`, `awsregion`, `actor`, `ip_label` và `outcome`. Kết quả đăng nhập lấy từ `responseElements.ConsoleLogin`. Bản JSON gốc và bảng ánh xạ IP không đưa vào repo.
3. Lưu mỗi bản ghi trên một dòng UTF-8 theo [định dạng Hive JSON SerDe](https://docs.aws.amazon.com/athena/latest/ug/hive-json-serde.html). [Tệp 668 byte trên S3](../../evidence/week-03/cloudtrail/05-login-history-s3.png) có đường dẫn `s3://ct-logs-24110264-24110318/week03-logins/week03-logins.jsonl`. Thư mục này nằm ngoài nhánh log gốc.
4. Chạy lệnh tạo bảng rồi câu `SELECT` trong [week-03-login-history.sql](../../sql/week-03-login-history.sql). Lệnh DDL có mã thực thi `db20f306-88dd-4a54-ab3d-22a733f0b7a6`. [Kết quả kiểm tra](../../evidence/week-03/athena/06-login-history-table.png) có đủ bốn Event ID, đúng thời gian, thứ tự IP và kết quả.
5. Chạy riêng Q14b, Q15b và Q16b trên bảng bổ sung. Lưu kết quả từng câu bằng **Download results CSV**. Hậu tố b phân biệt nguồn bổ sung với bảng trail. Không cộng bốn lần đăng nhập vào tổng API hoặc suy rộng ra toàn bộ lịch sử tài khoản.

Để dựng lại tệp JSONL đã thay nhãn từ [CSV đối chiếu](../../evidence/week-03/query-results/login-history.csv), có thể chạy `python scripts/week03_summary.py --jsonl` tại thư mục gốc. Lệnh chỉ in dữ liệu ra màn hình. Kết quả được đối chiếu từng dòng với tệp đã tải lên Lab. Tệp dựng lại không chứa IP gốc.

## 4. Điều tra mã lỗi và đối chiếu

[Q17](../../sql/week-03-q17-api-errors.sql) dùng cùng bộ lọc API như Q12 và thêm điều kiện `errorcode IS NOT NULL`. Nhóm đếm riêng từng tổ hợp mã lỗi, dịch vụ và thao tác, rồi tính tổng theo mã. Tổng 213 khớp Q12. [Phân tích chi tiết](week-03-query-results.md) giải thích 194 lượt AccessDenied và giới hạn của kết luận.

Nhóm cũng liên hệ [sự cố mô phỏng về TCP 8080](simulated-incident-report.md) với log tuần 2. Các lần thêm, thu hồi và xóa được kiểm tra qua Event ID. Không phát sinh thay đổi Security Group mới trong bước phân tích này.

## 5. Cảnh báo và phạm vi triển khai

[Phương án EventBridge và CloudWatch](alerting-design.md) mô tả cách xử lý thay đổi Security Group, IP mới và nhiều lần đăng nhập thất bại. Nhóm chỉ dùng Athena để phân tích trên Lab. Ở tuần 4, nhóm sẽ kiểm thử lại, xem chi phí, quay demo tối đa 10 phút rồi dọn tài nguyên sau khi lưu minh chứng.

## 6. Phân công và công cụ hỗ trợ

Kiệt phụ trách phiên Lab, minh chứng, hướng dẫn triển khai và thiết kế cảnh báo. Sơn phụ trách rà soát SQL, đối chiếu CSV, phân tích sự cố và tổng hợp báo cáo. [Nhật ký công việc](../../worklogs/week-03.md) ghi thời gian của từng thành viên.

Nhóm sử dụng ChatGPT và OpenAI Codex để soạn hướng dẫn và SQL, xây dựng sơ đồ và biên soạn tài liệu. Nhóm lưu ảnh và CSV của phiên Learner Lab làm căn cứ đối chiếu.
