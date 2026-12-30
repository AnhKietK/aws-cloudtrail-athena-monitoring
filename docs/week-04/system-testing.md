# Kết quả kiểm thử hệ thống tuần 4

**Hoàng Anh Kiệt – 24110264 · Nguyễn Đặng Khánh Sơn – 24110318**

Ngày 30/12/2026, nhóm kiểm thử trên AWS Academy Learner Lab tại `us-east-1`. Cả năm truy vấn Q18–Q22 cho kết quả khớp với dữ liệu đối chiếu. Athena đọc được sự kiện tạo và xóa cùng một Security Group qua hai tệp CloudTrail trên S3.

## 1. Cấu hình và phạm vi

Hai [bucket S3](../../evidence/week-04/testing/01-s3-buckets.png) tách nhật ký và kết quả truy vấn. Nhóm kiểm tra trail `ct-trail-24110264-24110318` [trước khi bật](../../evidence/week-04/testing/02-cloudtrail-before-start.png) và [sau khi bật](../../evidence/week-04/testing/03-cloudtrail-logging-enabled.png). Trail ghi các sự kiện quản lý đọc và ghi, bật Log file validation và không cấu hình CloudWatch Logs. Ảnh cấu hình xác nhận tính năng xác thực đã bật. Nhóm chưa kiểm chứng chữ ký của từng tệp digest trong lần kiểm thử này.

[AWS Glue Data Catalog](../../evidence/week-04/testing/11-glue-tables.png) lưu thông tin hai bảng của `cloudtrail_db`. Athena đọc nhật ký của trail qua `cloudtrail_logs`. Riêng Q19 dùng `login_history_w03`, bản xuất bốn sự kiện đăng nhập từ Event History đã thay danh tính và IP bằng nhãn. Kết quả Q19 chỉ áp dụng cho bản xuất ngày 11–23/12.

## 2. Kết quả và minh chứng

| Truy vấn | Tiêu chí đối chiếu | Kết quả quan sát | Minh chứng |
| --- | --- | --- | --- |
| Q18 | Event ID và Group ID khi tạo nhóm khớp giữa Event History, JSON gốc và Athena | Đạt. Một dòng cho `ct-week04-e2e-test`. Đường dẫn S3 trỏ tới đúng tệp chứa sự kiện. | [Ảnh](../../evidence/week-04/testing/08-athena-q18-e2e.png) · [CSV](../../evidence/week-04/testing/q18-e2e.csv) |
| Q19 | Khớp số lượt, danh tính, IP và kết quả đăng nhập của tuần 3 | Đạt. 4 lượt, 1 danh tính, 3 nhãn IP, 4 thành công, 0 thất bại. | [Ảnh](../../evidence/week-04/testing/12-athena-q19-logins.png) · [CSV](../../evidence/week-04/testing/q19-logins.csv) |
| Q20 | Khớp thống kê API ngày 17/12 của [tuần 3](../week-03/monitoring-summary.csv) | Đạt. 565 lượt gọi, 213 lượt có lỗi thuộc 6 mã. AccessDenied chiếm 194/213 lỗi (91,08%). | [Ảnh](../../evidence/week-04/testing/13-athena-q20-api-errors.png) · [CSV](../../evidence/week-04/testing/q20-api-errors.csv) |
| Q21 | Tính lại thời lượng từ bốn Event ID trong [báo cáo sự cố](../week-03/simulated-incident-report.md) | Đạt. Quy tắc TCP 8080 tồn tại 204 giây. Nhóm thử nghiệm ngày 17/12 tồn tại 839 giây. | [Ảnh](../../evidence/week-04/testing/14-athena-q21-incident.png) · [CSV](../../evidence/week-04/testing/q21-incident.csv) |
| Q22 | Có đủ hai Event ID tạo và xóa, trùng Group ID và không có mã lỗi | Đạt. Hai dòng SUCCESS, cùng `sg-0f7e6cbd6b6ebbdde`, hai đường dẫn S3 khác nhau. | [Ảnh](../../evidence/week-04/testing/19-athena-q22-sg-lifecycle.png) · [CSV](../../evidence/week-04/testing/q22-sg-lifecycle.csv) |

## 3. Đối chiếu vòng đời nhóm thử nghiệm ngày 30/12

Nhóm tạo `ct-week04-e2e-test` với [hai tag Project và Owner](../../evidence/week-04/testing/04-sg-create-config.png), [không có quy tắc inbound](../../evidence/week-04/testing/05-sg-created.png). Trước khi xóa, nhóm [kiểm tra tài nguyên liên quan](../../evidence/week-04/testing/15-sg-before-delete.png). [EC2 xác nhận xóa thành công](../../evidence/week-04/testing/16-sg-deleted.png).

| Thao tác | UTC | Giờ Việt Nam | Event ID | CloudTrail |
| --- | --- | --- | --- | --- |
| CreateSecurityGroup | 04:21:29 | 11:21:29 | `a3fb5571-a256-4abe-a664-c5f4489e731d` | [Lịch sử](../../evidence/week-04/testing/06-cloudtrail-event-history.png) · [Chi tiết](../../evidence/week-04/testing/07-cloudtrail-event-detail.png) |
| DeleteSecurityGroup | 09:24:26 | 16:24:26 | `e479f94b-0d26-4525-9f90-529d625a4252` | [Lịch sử](../../evidence/week-04/testing/17-cloudtrail-delete-history.png) · [Chi tiết](../../evidence/week-04/testing/18-cloudtrail-delete-detail.png) |

Hai sự kiện cách nhau **18.177 giây (5 giờ 02 phút 57 giây)**, tính từ hai mốc UTC trong CSV Q22. Khoảng này bao gồm thời gian nghỉ giữa hai phiên Lab. Trail đã tạm dừng trong giờ nghỉ, nên hai mốc không chứng minh việc ghi log liên tục hay số giờ làm việc của thành viên.

Với sự kiện tạo nhóm, cột `s3_object` ở Q18 và Q22 trùng nhau. Nhóm đã tìm Event ID trong [tệp trên S3](../../evidence/week-04/testing/09-s3-cloudtrail-logs.png) và đối chiếu [JSON gốc](../../evidence/week-04/testing/10-s3-raw-event.png). Với sự kiện xóa, nhóm đối chiếu thông báo EC2, Event History và kết quả Athena có đường dẫn S3. Cột `SUCCESS` ở Q22 biểu thị `errorcode` rỗng theo điều kiện `IS NULL`.

Q21 dùng nhóm khác, `sg-0fd6d2a5f3f49ad9e`, trong kịch bản ngày 17/12. Thời gian 204 giây đo khoảng cách từ lúc thêm đến lúc thu hồi quy tắc. Nhật ký quản lý không cho biết có lưu lượng thực tế qua cổng 8080 hay không.

## 4. Cách kiểm tra lại

1. Khi bảng và dữ liệu S3 còn tồn tại, chọn Athena engine v3, `AwsDataCatalog` và `cloudtrail_db`. Chạy từng câu trong [week-04-testing.sql](../../sql/week-04-testing.sql). Giữ nguyên các Event ID để đối chiếu đúng lần thực hành này.
2. So sánh lần lượt 1, 1, 1, 1 và 2 dòng kết quả với năm CSV ở mục 2. Sau khi dọn tài nguyên, vẫn có thể đối chiếu các bản xuất và ảnh trong Git.
3. Từ thư mục gốc, chạy `python scripts/week03_summary.py` để kiểm tra bộ số liệu tham chiếu. Kết quả kiểm tra lại là `OK: 9 CSV / Q11-Q14, Q14b-Q16b, Q17`. Script này kiểm tra chín CSV của tuần 3. Nhóm đối chiếu riêng năm CSV tuần 4 với các tiêu chí trong bảng.

## 5. Công cụ AI hỗ trợ

ChatGPT và OpenAI Codex hỗ trợ soạn SQL, đọc kết quả truy vấn, đối chiếu các tệp CSV và lập bảng kiểm thử. Các ảnh AWS và CSV liên kết ở trên ghi lại kết quả chạy trên Learner Lab.
