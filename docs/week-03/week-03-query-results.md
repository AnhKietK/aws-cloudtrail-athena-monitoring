# Kết quả phân tích hoạt động tài khoản tuần 3

Hoàng Anh Kiệt - 24110264  
Nguyễn Đặng Khánh Sơn - 24110318

Ngày 23/12/2026, nhóm chạy Athena ở `us-east-1`. Từ log ngày 17/12, nhóm đếm được **565 lượt gọi API**, trong đó **213 lượt có mã lỗi**. Nguồn bổ sung từ Event history ghi nhận **4 lần đăng nhập thành công qua 3 IP**. Không có bản ghi đăng nhập thất bại trong bốn sự kiện này.

[Bảng tổng hợp CSV](monitoring-summary.csv) dùng số liệu từ [9 bản xuất Athena](../../evidence/week-03/query-results/). Các hàng thuộc nhiều cách nhóm khác nhau nên chỉ cộng trong cùng một chỉ số.

## 1. Tần suất theo danh tính

Q12 đếm các `eventID` khác nhau cho từng danh tính và giờ UTC. Với `AssumedRole`, nhóm đọc ARN của phiên. Dịch vụ CloudTrail được tính riêng. Ba danh tính dưới đây không đồng nghĩa với ba người dùng.

| Danh tính | 09h UTC | 10h UTC | 11h UTC | Tổng API | Có mã lỗi | Tỷ lệ lỗi |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Phiên voclabs | 30 | 483 | 20 | 533 | 213 | 39,96% |
| Phiên vocareum | 3 | 9 | 0 | 12 | 0 | 0% |
| Dịch vụ CloudTrail | 4 | 16 | 0 | 20 | 0 | 0% |
| **Cộng** | **37** | **508** | **20** | **565** | **213** | **37,70%** |

Khoảng quan sát từ 09:54:46 đến 11:01:29 UTC chỉ bao phủ trọn khung 10h. Trong khung giờ này, phiên voclabs có 483 lượt gọi, trung bình **8,05 lượt/phút**. Hai khung giờ còn lại chỉ có một phần dữ liệu. Để đánh giá tăng đột biến, cần so cùng độ dài và cùng khung giờ trên nhiều ngày.

Q13 trả về **192 tổ hợp danh tính, dịch vụ và thao tác** thuộc 77 giá trị `eventsource`. Tổng lượt gọi của từng danh tính khớp Q12. EC2 có 109 lượt, S3 có 47, SageMaker có 38 và CloudTrail có 36. Trong 533 lượt của phiên voclabs, hai thao tác EC2 phổ biến nhất là `DescribeSecurityGroupRules` (28) và `DescribeSecurityGroups` (14). Các thao tác xem cấu hình này khác với việc thêm hoặc thu hồi quy tắc.

## 2. Vì sao Q14 không có dòng nào?

Bảng `cloudtrail_logs` đọc các tệp S3 chứa sự kiện từ 16:54:46 đến 18:01:29 ngày 17/12 theo giờ Việt Nam. Lần đăng nhập cùng ngày diễn ra lúc **16:17:16**, sớm hơn sự kiện đầu tiên **37 phút 30 giây**. Ba lần khác thuộc các ngày 11, 18 và 23/12. Vì thế, nhóm giữ nguyên Q14 và dùng bảng riêng `login_history_w03` cho bốn sự kiện xuất từ [Event history](../../evidence/week-03/cloudtrail/04-console-login-history.png).

| Ngày tháng 12/2026 | Giờ Việt Nam | IP đã gắn nhãn | Kết quả | So với các ngày UTC trước của ROLE-01 |
| --- | --- | --- | --- | --- |
| 11/12 | 13:09:04 | IP-01 | Success | NO_HISTORY, ngày đầu tiên của mẫu |
| 17/12 | 16:17:16 | IP-02 | Success | NEW_IP, lần đầu có IP-02 |
| 18/12 | 11:41:50 | IP-02 | Success | KNOWN_IP, đã gặp ngày 17/12 |
| 23/12 | 13:48:09 | IP-03 | Success | NEW_IP, lần đầu có IP-03 |

- **Q14b** ghi nhận 1, 2 và 1 lượt tương ứng IP-01, IP-02 và IP-03. Cả bốn lượt đều thành công.
- **Q15b** chỉ lọc `Failure`, rồi đếm theo IP trong các khoảng 10 phút cố định. Không có lần thất bại nên kết quả trống, kể cả trước khi áp dụng ngưỡng 5. Dữ liệu này chưa kiểm chứng trường hợp vượt ngưỡng trên AWS.
- **Q16b** dùng ngày sớm nhất của từng danh tính và từng cặp danh tính–IP. Ngày đầu của danh tính luôn nhận `NO_HISTORY`. IP mới vào ngày sau là tín hiệu cần đối chiếu với người dùng và lịch sử mạng. Bốn lượt đăng nhập chưa đủ để kết luận tài khoản bị xâm nhập hay thiết lập thói quen dài hạn.

## 3. Phân tích 213 lượt API có mã lỗi

| Mã lỗi | Lượt | Một API gặp mã này nhiều nhất | Lượt của API đó |
| --- | ---: | --- | ---: |
| AccessDenied | 194 | DataSync / ListLocations | 12 |
| ResourceNotFoundException | 9 | Free Tier / GetAccountPlanState | 9 |
| Client.UnauthorizedOperation | 6 | EC2 / DescribeSpotFleetRequests | 4 |
| InsightNotEnabledException | 2 | CloudTrail / GetInsightSelectors | 2 |
| InvalidAccessException | 1 | Security Hub / DescribeHub | 1 |
| NoSuchWebsiteConfiguration | 1 | S3 / GetBucketWebsite | 1 |

`AccessDenied` chiếm **194/213 = 91,08%** số lỗi. Riêng `ListLocations` góp 12 lượt trong 194 lượt đó. Khi các API đồng hạng, Q17 lấy một API theo thứ tự tên dịch vụ rồi tên thao tác. Tổng sáu giá trị `error_count` bằng 213. Cột `total_errors` lặp lại số tổng ở mỗi dòng nên chỉ đọc một lần.

Nhóm sẽ ưu tiên đối chiếu `errorMessage`, `userAgent`, thời điểm và quyền của phiên khi xem xét yêu cầu bị từ chối. Giới hạn của Lab là một giả thuyết. Kết quả tổng hợp chưa xác định được chính sách nào chặn từng yêu cầu. Số lỗi API không được dùng để đếm lần đăng nhập thất bại.

## 4. Đối chiếu từng lần chạy trên Athena

| Truy vấn và ảnh | CSV | Số dòng | Mã thực thi Athena |
| --- | --- | ---: | --- |
| [Q11](../../evidence/week-03/athena/q11-overview.png) | [Tổng quan](../../evidence/week-03/query-results/q11-overview.csv) | 1 | `92492012-9925-44ef-b16e-0ec204624d66` |
| [Q12](../../evidence/week-03/athena/q12-api-frequency.png) | [Tần suất](../../evidence/week-03/query-results/q12-api-frequency.csv) | 7 | `2536817a-37ec-4e5d-a367-727faefe2cbf` |
| [Q13](../../evidence/week-03/athena/q13-api-ranking.png) | [Xếp hạng](../../evidence/week-03/query-results/q13-api-ranking.csv) | 192 | Xem CSV đầy đủ và ảnh cuộn bên dưới |
| [Q14](../../evidence/week-03/athena/q14-login-by-ip.png) | [Bảng gốc](../../evidence/week-03/query-results/q14-login-by-ip.csv) | 0 | `49d3d833-4143-4fea-821e-636a094b9a93` |
| [Kiểm tra bảng](../../evidence/week-03/athena/06-login-history-table.png) | [Bốn sự kiện](../../evidence/week-03/query-results/login-history.csv) | 4 | `a465976a-8872-497f-8a38-7c7e214732f7` |
| [Q14b](../../evidence/week-03/athena/q14b-login-by-ip.png) | [Theo IP](../../evidence/week-03/query-results/q14b-login-by-ip.csv) | 3 | `ca15b31d-dfed-47f4-883b-bf11615bc747` |
| [Q15b](../../evidence/week-03/athena/q15b-failed-logins.png) | [Thất bại](../../evidence/week-03/query-results/q15b-failed-logins.csv) | 0 | `9fe387c9-fd30-4135-862e-2b5e54874ac1` |
| [Q16b](../../evidence/week-03/athena/q16b-new-ip.png) | [IP mới](../../evidence/week-03/query-results/q16b-new-ip.csv) | 4 | `9bbac50f-ad53-4196-8cf4-6470f4380ee7` |
| [Q17](../../evidence/week-03/athena/q17-api-errors.png) | [Mã lỗi](../../evidence/week-03/query-results/q17-api-errors.csv) | 6 | `3de1e66e-2199-4a55-8352-286ba0193744` |

Q13 có thêm [ảnh 2](../../evidence/week-03/athena/q13-api-ranking-2.png), [ảnh 3](../../evidence/week-03/athena/q13-api-ranking-3.png) và [ảnh 4](../../evidence/week-03/athena/q13-api-ranking-4.png). Ảnh chỉ minh họa một phần danh sách. Hai CSV có 0 dòng dữ liệu vẫn giữ tiêu đề cột.

## 5. Tái tạo bảng tổng hợp

Tại thư mục gốc của repo, chạy `python scripts/week03_summary.py` với Python 3.10 trở lên. [Chương trình](../../scripts/week03_summary.py) so sánh tổng theo danh tính, các mã sự kiện, các nhóm IP và tổng lỗi. Thêm `--write` để tạo lại bản CSV từ chín tệp gốc. Chế độ mặc định chỉ kiểm tra, không ghi đè dữ liệu.

[SQL trên trail](../../sql/week-03-monitoring.sql) · [SQL đăng nhập](../../sql/week-03-login-history.sql) · [SQL phân tích lỗi](../../sql/week-03-q17-api-errors.sql) · [Điều tra Security Group](simulated-incident-report.md)
