# Thiết kế cảnh báo từ CloudTrail với EventBridge và CloudWatch

**Phạm vi tuần 3.** Nhóm đã phân tích dữ liệu trên S3 bằng Athena. Phần cảnh báo dưới đây là phương án thiết kế. Learner Lab không cho bật CloudWatch Logs cho trail. Nhóm chưa triển khai rule, hàm Lambda, kho trạng thái, alarm hay topic SNS và chưa gửi email thử nghiệm.

![Hai luồng xử lý trong Lab và phương án cảnh báo](../../architecture/week-03-monitoring.png)

[Bản sơ đồ có thể chỉnh sửa bằng draw.io](../../architecture/week-03-monitoring.drawio)

## 1. Sự kiện nào cần xử lý ngay?

Với môi trường cho phép triển khai, bật ghi log cho trail và tạo rule trên default event bus của EventBridge ở Region cần theo dõi. [AWS mô tả các loại sự kiện CloudTrail](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-service-event-cloudtrail.html) gồm API và đăng nhập Console. Rule nhận sự kiện mới. Việc tải tệp đăng nhập cũ lên S3 chỉ phục vụ phân tích lịch sử.

Một thay đổi Security Group thành công đã đủ để mở yêu cầu rà soát. Mẫu rule minh họa dưới đây khớp sự kiện thêm inbound trên EC2 tại `us-east-1`, loại các yêu cầu có mã lỗi.

```json
{
  "source": ["aws.ec2"],
  "detail-type": ["AWS API Call via CloudTrail"],
  "region": ["us-east-1"],
  "detail": {
    "eventSource": ["ec2.amazonaws.com"],
    "eventName": ["AuthorizeSecurityGroupIngress"],
    "errorCode": [{"exists": false}]
  }
}
```

Rule chuyển thông tin cần thiết qua Amazon SNS đến người trực. Email chỉ nên gồm Region, giờ UTC, tên API, mã nhóm, nhãn danh tính và Event ID. Người trực kiểm tra chủ sở hữu, cổng, nguồn, phạm vi tài nguyên gắn nhóm và phê duyệt thay đổi. Đối chiếu thao tác thu hồi bằng Athena trước khi đóng vụ việc.

## 2. Điều kiện nào cần dữ liệu lịch sử?

Đối với đăng nhập, lọc `AWS Console Signin via CloudTrail`, `detail.eventSource = signin.amazonaws.com` và `detail.eventName = ConsoleLogin`. [Kết quả đăng nhập](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-event-reference-aws-console-sign-in-events.html) nằm ở `responseElements.ConsoleLogin`. [EventBridge có thể chuyển sự kiện đến Lambda hoặc SNS](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-targets.html). Với các điều kiện cần đếm hoặc so sánh, Lambda xử lý trước khi gửi chỉ số đến CloudWatch.

| Tín hiệu | Điều kiện đề xuất của nhóm | Hướng xử lý |
| --- | --- | --- |
| Đăng nhập thất bại nhiều lần | Cùng IP có ít nhất 5 Event ID thất bại trong một khoảng 10 phút cố định theo UTC | Đánh dấu khi đạt ngưỡng lần đầu, kiểm tra danh tính liên quan và lần thành công sau đó. |
| Đăng nhập thành công từ IP mới | Danh tính đã có lịch sử từ ngày trước, nhưng cặp danh tính và IP chưa từng có trước ngày hiện tại | Xác minh người dùng, thiết bị và mạng. Ngày đầu chỉ tạo mốc so sánh. |
| API bị từ chối | Ví dụ từ 10 mã AccessDenied của cùng danh tính và dịch vụ trong 10 phút | Kiểm tra API, quyền cần thiết và tác nhân gọi. Chỉnh ngưỡng sau khi có thêm dữ liệu. |

### Cách đếm và tránh gửi trùng

1. Lambda tra kho trạng thái dùng chung, chẳng hạn DynamoDB, để loại bản ghi lặp theo `eventID`. Dùng thời gian phát sinh thay vì thời điểm nhận thông báo. Lưu bộ đếm theo IP và đầu khoảng UTC. Lưu ngày đầu quan sát theo danh tính và từng cặp danh tính–IP.
2. Với 5 lần thất bại, chỉ phát tín hiệu một lần cho cùng IP và khoảng thời gian. Với IP mới, mỗi cặp phát tối đa một tín hiệu mỗi ngày. Không gộp các danh tính thiếu thông tin thành cùng một người dùng. Giữ thông tin chi tiết trong kho có kiểm soát truy cập, tránh dùng IP hay ARN gốc làm nhãn chỉ số.
3. Lambda có thể phát chỉ số `FailedLoginThresholdHit` hoặc `NewLoginIp` có giá trị 1. Đề xuất [CloudWatch Alarm](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch_Alarms.html) dùng tổng trong 1 phút, ngưỡng từ 1, đánh giá 1/1, dữ liệu thiếu coi là không vượt ngưỡng. Gửi SNS khi alarm chuyển sang ALARM. Giữ danh sách chi tiết riêng vì nhiều trường hợp trong cùng trạng thái ALARM có thể chỉ tạo một thông báo.
4. Với rule theo dõi cả API quản trị chỉ đọc, cần xem xét trạng thái `ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS` theo tài liệu [EventBridge](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-service-event-cloudtrail.html). Nếu dùng thêm Region, kiểm tra từng bus. CloudWatch Metrics và Alarm là các thành phần đề xuất, không yêu cầu chuyển log của trail vào CloudWatch Logs trong bài thực hành.

## 3. Tiêu chí kiểm thử cho phương án

| Trường hợp | Kỳ vọng | Căn cứ |
| --- | --- | --- |
| Thêm rồi thu hồi TCP 8080 | Ghi nhận một lần thêm và dùng sự kiện thu hồi để đóng vụ việc | [Kịch bản Security Group](simulated-incident-report.md) |
| Đăng nhập ngày 11, 17, 18 và 23/12 | Lần lượt NO_HISTORY, NEW_IP, KNOWN_IP, NEW_IP | [Q16b](../../evidence/week-03/query-results/q16b-new-ip.csv) |
| Bốn lượt đều thành công | Không có nhóm thất bại | [Q15b](../../evidence/week-03/query-results/q15b-failed-logins.csv) |
| 4 và 5 lỗi trong cùng khoảng, hoặc lặp Event ID | Bốn lỗi chưa đạt ngưỡng, lỗi thứ năm tạo tín hiệu, sự kiện lặp không làm tăng số đếm | Ca kiểm thử đề xuất |
| Ba lỗi lúc 10:09 và hai lỗi lúc 10:10 | Hai khoảng khác nhau nên không vượt ngưỡng. Nếu cần phát hiện chuỗi qua ranh giới, dùng cửa sổ trượt | Ca kiểm thử đề xuất |

Các ngưỡng trên là giả định thiết kế, chưa hiệu chỉnh từ nhiều ngày. Báo cáo tuần 3 chỉ có kết quả truy vấn lịch sử. Việc xác nhận độ trễ, gửi thư và tỷ lệ cảnh báo sai cần một môi trường cho phép triển khai.
