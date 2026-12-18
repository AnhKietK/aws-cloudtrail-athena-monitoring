# Tuần 2 · Triển khai CloudTrail và lưu nhật ký trên Amazon S3

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

**Đề tài** · Monitoring Account Activity with CloudTrail and Athena

**Nhóm** · Security & Compliance

**Phiên thử nghiệm** · 17/12/2026, AWS Academy Learner Lab, tài khoản `325403416451`, vùng `us-east-1` (N. Virginia).

**Phân công** · Hoàng Anh Kiệt phụ trách CloudTrail, S3 và tạo sự kiện mẫu. Nguyễn Đặng Khánh Sơn phụ trách Glue và Athena.

## 1. Kết quả triển khai

CloudTrail đã ghi nhật ký vào S3. Nhóm tìm thấy sự kiện tạo Security Group `ct-week02-test` trong cả Event history và tệp JSON tải từ S3. Tệp digest cũng đã xuất hiện. Phần đối chiếu bằng truy vấn Athena đang chờ kết quả.

Trong [tuần 1](week-01-implementation.md), nhóm đã tạo hai bucket và thử chạy SQL trên Athena. Tuần 2 kiểm tra xem một thao tác trên EC2 có được lưu thành bản ghi để điều tra hay không.

## 2. Kiểm tra hai bucket có sẵn

Từ [AWS Console](../evidence/week-02/01-aws-console.png), nhóm mở [S3 → Buckets](../evidence/week-02/02-s3-buckets.png), đối chiếu tên và vùng của cả hai bucket, sau đó kiểm tra **Properties** và **Permissions**.

| Bucket | Mục đích | Cấu hình đã đối chiếu |
| --- | --- | --- |
| `ct-logs-24110264-24110318` | Nhận tệp log và digest từ CloudTrail | [Versioning bật, mã hóa SSE-S3](../evidence/week-02/03-logs-properties.png), [Block all public access bật](../evidence/week-02/04-logs-permissions.png), [hai tag của nhóm](../evidence/week-02/05-logs-tags.png). |
| `ct-results-24110264-24110318` | Dành cho kết quả truy vấn Athena | [Thuộc tính bucket](../evidence/week-02/06-results-properties.png), [hai tag và mã hóa SSE-S3](../evidence/week-02/07-results-tags.png). Cần kiểm tra vị trí lưu kết quả trong lần chạy Athena. |

Cả hai bucket và trail đều mang tag `Project=CloudTrailAthena` và `Owner=24110264-24110318`.

## 3. Cho phép CloudTrail ghi vào bucket log

Trước khi chỉnh sửa, trang Permissions hiển thị `No policy to display`. Nhóm mở **Bucket policy → Edit**, thêm hai quyền cho dịch vụ `cloudtrail.amazonaws.com` và lưu. S3 báo cập nhật thành công, Block all public access vẫn bật.

| Quyền | Phạm vi | Điều kiện |
| --- | --- | --- |
| `s3:GetBucketAcl` | `arn:aws:s3:::ct-logs-24110264-24110318` | ARN nguồn khớp với trail của nhóm. |
| `s3:PutObject` | `arn:aws:s3:::ct-logs-24110264-24110318/AWSLogs/325403416451/*` | Cùng ARN nguồn và `s3:x-amz-acl = bucket-owner-full-control`. |

Giá trị `aws:SourceArn` ở cả hai điều kiện là `arn:aws:cloudtrail:us-east-1:325403416451:trail/ct-trail-24110264-24110318`. [Ảnh policy sau khi lưu](../evidence/week-02/08-cloudtrail-bucket-policy.png) cho phép đối chiếu từng quyền với [mẫu policy của AWS](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/create-s3-bucket-policy-for-cloudtrail.html).

## 4. Tạo trail và chọn sự kiện

1. Trong **CloudTrail → Trails → Create trail**, nhóm đặt tên `ct-trail-24110264-24110318`, chọn **Use existing S3 bucket**, trỏ tới bucket log và để trống prefix tùy chỉnh. Nhóm bật **Log file validation**, thêm hai tag, để CloudWatch Logs và SSE-KMS ở trạng thái tắt. [Ảnh cấu hình trail](../evidence/week-02/09-create-trail.png).
2. Trong **Choose log events**, nhóm chọn **Management events** với cả **Read** và **Write** để ghi thao tác quản trị tài nguyên. Data events, Insights và Network activity events không được chọn. [Ảnh lựa chọn sự kiện](../evidence/week-02/10-management-events.png).
3. Sau khi tạo, nhóm mở [trang chi tiết trail](../evidence/week-02/11-trail-created.png). Trạng thái là `Logging`, Multi-region trail là `Yes`, Log file validation là `Enabled` và API activity là `All`. Các thao tác thử nghiệm bên dưới diễn ra tại `us-east-1`.

## 5. Kiểm tra dữ liệu CloudTrail ghi vào S3

Nhóm tạo rồi xóa một Security Group thử nghiệm. Sau đó nhóm kiểm tra các đối tượng S3 ngày 17/12/2026 trong bucket `ct-logs-24110264-24110318`.

| Đường dẫn trong bucket | Quan sát tại thời điểm chụp |
| --- | --- |
| `AWSLogs/325403416451/CloudTrail/us-east-1/2026/12/17/` | [9 tệp log nén](../evidence/week-02/17-s3-cloudtrail-logs.png). [Tệp được chọn](../evidence/week-02/19-s3-log-object-details.png) có dung lượng 6,1 KB, mã hóa SSE-S3, thời điểm sửa cuối 17:02:44 (UTC+07:00). |
| `AWSLogs/325403416451/CloudTrail-Digest/us-east-1/2026/12/17/` | [Một tệp digest](../evidence/week-02/20-cloudtrail-digest.png) có dung lượng 346 B. |

Ở thời điểm vừa tạo trail, trường `Last log file delivered` còn trống. Các đối tượng xuất hiện sau đó trên S3 xác nhận việc chuyển log. Tệp digest chứa thông tin phục vụ kiểm tra tính toàn vẹn. Nhóm đã xác nhận có digest, chưa có kết quả chạy kiểm tra chữ ký và hàm băm bằng `validate-logs`. [Cách AWS xác thực tệp CloudTrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-log-file-validation-intro.html).

## 6. Kiểm thử vòng đời Security Group

Ngày 17/12/2026, Hoàng Anh Kiệt tạo Security Group `ct-week02-test` trong EC2 tại `us-east-1`. Nhóm dùng mã `sg-0fd6d2a5f3f49ad9e` làm bộ lọc **Resource name** trong CloudTrail. [Event history](../evidence/week-02/16-cloudtrail-event-history.png) hiển thị bốn sự kiện từ `ec2.amazonaws.com` cho cùng tài nguyên.

| Giờ Việt Nam (UTC+07:00) | Giờ UTC | Sự kiện CloudTrail | Kết quả trên EC2 |
| --- | --- | --- | --- |
| 17:00:05 | 10:00:05 | `CreateSecurityGroup` | [Tạo nhóm](../evidence/week-02/12-create-security-group.png), ban đầu không có quy tắc inbound. |
| 17:06:06 | 10:06:06 | `AuthorizeSecurityGroupIngress` | [Thêm quy tắc](../evidence/week-02/13-add-inbound-rule.png) TCP cổng 8080 từ `10.0.0.1/32`. |
| 17:09:30 | 10:09:30 | `RevokeSecurityGroupIngress` | [Thu hồi quy tắc](../evidence/week-02/14-remove-inbound-rule.png). Danh sách inbound trở lại trống. |
| 17:14:04 | 10:14:04 | `DeleteSecurityGroup` | [Xóa nhóm thử nghiệm](../evidence/week-02/15-delete-security-group.png). EC2 báo xóa thành công. |

Quy tắc tồn tại 3 phút 24 giây và chỉ định một địa chỉ nguồn. Kịch bản kiểm tra khả năng truy vết thay đổi cấu hình. Các sự kiện này không chứng minh đã có kết nối mạng đến cổng 8080.

### Đối chiếu sự kiện tạo nhóm với tệp log

Nhóm đối chiếu [chi tiết CreateSecurityGroup](../evidence/week-02/18-cloudtrail-event-details.png) với bản JSON giải nén từ [đối tượng S3](../evidence/week-02/19-s3-log-object-details.png) có tên `325403416451_CloudTrail_us-east-1_20261217T1005Z_XnToXwN8OZMzUZIf.json.gz`. Tệp chứa 41 bản ghi trong mảng `Records`, trong đó có một sự kiện `CreateSecurityGroup`.

| Trường trong bản ghi | Giá trị dùng để đối chiếu |
| --- | --- |
| `eventID` | `2c163e20-b659-40a5-a942-09e73986302e` |
| `eventTime` | `2026-12-17T10:00:05Z`, tương ứng 17:00:05 trên Console |
| `eventSource` và `awsRegion` | `ec2.amazonaws.com`, `us-east-1` |
| `requestParameters.groupName` | `ct-week02-test` |
| `responseElements.groupId` | `sg-0fd6d2a5f3f49ad9e` |
| `userIdentity.type`, `managementEvent`, `readOnly` | `AssumedRole`, `true`, `false` |

Bản ghi này khớp với ảnh Event history về mã sự kiện, thời điểm, vùng và tài nguyên. Ba thao tác tiếp theo xảy ra sau khi tệp mẫu đã được ghi lên S3. Để tìm cả bốn, cần đọc thêm các tệp cùng ngày.

## 7. Bàn giao dữ liệu cho Glue và Athena

**Người tiếp nhận theo phân công** · Nguyễn Đặng Khánh Sơn - 24110318

| Thành phần | Giá trị |
| --- | --- |
| Database trong Glue | `cloudtrail_db` |
| Thư mục gốc chứa log | `s3://ct-logs-24110264-24110318/AWSLogs/325403416451/CloudTrail/` |
| Thư mục chứa dữ liệu thử nghiệm | `s3://ct-logs-24110264-24110318/AWSLogs/325403416451/CloudTrail/us-east-1/2026/12/17/` |
| Bucket dự kiến cho kết quả Athena | `s3://ct-results-24110264-24110318/` |

Truy vấn dưới đây **chưa chạy trên Athena**. Ví dụ dùng tên bảng `cloudtrail_logs` và kiểu cột theo [mẫu bảng CloudTrail của AWS](https://docs.aws.amazon.com/athena/latest/ug/create-cloudtrail-table.html). Dùng tên bảng thực tế trong Glue. Nếu bảng có phân vùng, hãy bảo đảm ngày 17/12/2026 và vùng `us-east-1` đã có trong phạm vi truy vấn.

```sql
SELECT eventtime, eventname, awsregion, eventid,
       json_extract_scalar(responseelements, '$.groupId') AS group_id
FROM cloudtrail_db.cloudtrail_logs
WHERE eventid = '2c163e20-b659-40a5-a942-09e73986302e'
  AND awsregion = 'us-east-1'
  AND eventname = 'CreateSecurityGroup';
```

Để hoàn tất đối chiếu, Sơn cần lưu SQL, chụp kết quả có mã sự kiện, giờ UTC, vùng và mã Security Group khớp mục 6, rồi kiểm tra vị trí lưu kết quả. Nếu truy vấn trả về 0 dòng, kiểm tra đường dẫn bảng và phân vùng trước khi kết luận. Trạng thái `Completed` chỉ xác nhận truy vấn đã chạy xong.

## 8. Phạm vi và hỗ trợ AI

Nhóm dùng AWS Console để triển khai và chụp minh chứng. ChatGPT/Codex hỗ trợ soạn tài liệu, đối chiếu bản ghi JSON với ảnh, chuyển đổi múi giờ và kiểm tra đường dẫn. Các trạng thái trong tài liệu phản ánh phiên lab ngày 17/12/2026.
