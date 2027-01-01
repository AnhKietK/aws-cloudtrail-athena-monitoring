# Tuần 2 · Theo dõi hoạt động tài khoản bằng CloudTrail, S3 và Athena

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

**Đề tài** · Monitoring Account Activity with CloudTrail and Athena

**Nhóm** · Security & Compliance

**Môi trường** · AWS Academy Learner Lab, tài khoản `325403416451`, vùng `us-east-1` (N. Virginia).

**Phân công** · Hoàng Anh Kiệt phụ trách CloudTrail, S3 và phần thực hành trên Learner Lab. Kiệt chụp và lưu 35 ảnh minh chứng. Nguyễn Đặng Khánh Sơn phụ trách rà soát SQL, phân tích kết quả và tổng hợp báo cáo.

## 1. Kết quả triển khai

Ngày 17/12/2026, nhóm tạo Security Group `ct-week02-test`, thêm quy tắc cho cổng TCP 8080, thu hồi quy tắc rồi xóa nhóm. CloudTrail ghi lại đủ bốn thao tác và lưu log vào bucket S3 đã tạo từ [tuần 1](../week-01/week-01-implementation.md).

Ngày 18/12/2026, cả 10 truy vấn Athena đều chạy thành công. Nhóm tìm lại được bốn sự kiện theo đúng thứ tự và thời gian trong Event history. Khi lọc theo mã sự kiện tạo nhóm, Athena trả về đúng một dòng và chỉ ra [tệp S3 chứa bản ghi đó](../../evidence/week-02/athena-glue/05-event-match.png).

## 2. Kiểm tra hai bucket có sẵn

Từ [AWS Console](../../evidence/week-02/01-aws-console.png), nhóm mở [S3 → Buckets](../../evidence/week-02/02-s3-buckets.png), đối chiếu tên và vùng của cả hai bucket, sau đó kiểm tra **Properties** và **Permissions**.

| Bucket | Mục đích | Cấu hình đã đối chiếu |
| --- | --- | --- |
| `ct-logs-24110264-24110318` | Nhận tệp log và digest từ CloudTrail | [Versioning bật, mã hóa SSE-S3](../../evidence/week-02/03-logs-properties.png), [Block all public access bật](../../evidence/week-02/04-logs-permissions.png), [hai tag của nhóm](../../evidence/week-02/05-logs-tags.png). |
| `ct-results-24110264-24110318` | Dành cho kết quả truy vấn Athena | [Thuộc tính bucket](../../evidence/week-02/06-results-properties.png), [hai tag và mã hóa SSE-S3](../../evidence/week-02/07-results-tags.png). Athena dùng thư mục [results/](../../evidence/week-02/athena-glue/01-athena-settings.png). |

Cả hai bucket và trail đều mang tag `Project=CloudTrailAthena` và `Owner=24110264-24110318`.

## 3. Cho phép CloudTrail ghi vào bucket log

Trước khi chỉnh sửa, trang Permissions hiển thị `No policy to display`. Nhóm mở **Bucket policy → Edit**, thêm hai quyền cho dịch vụ `cloudtrail.amazonaws.com` và lưu. S3 báo cập nhật thành công, Block all public access vẫn bật.

| Quyền | Phạm vi | Điều kiện |
| --- | --- | --- |
| `s3:GetBucketAcl` | `arn:aws:s3:::ct-logs-24110264-24110318` | ARN nguồn khớp với trail của nhóm. |
| `s3:PutObject` | `arn:aws:s3:::ct-logs-24110264-24110318/AWSLogs/325403416451/*` | Cùng ARN nguồn và `s3:x-amz-acl = bucket-owner-full-control`. |

Giá trị `aws:SourceArn` ở cả hai điều kiện là `arn:aws:cloudtrail:us-east-1:325403416451:trail/ct-trail-24110264-24110318`. [Ảnh policy sau khi lưu](../../evidence/week-02/08-cloudtrail-bucket-policy.png) cho phép đối chiếu từng quyền với [mẫu policy của AWS](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/create-s3-bucket-policy-for-cloudtrail.html).

## 4. Tạo trail và chọn sự kiện

1. Trong **CloudTrail → Trails → Create trail**, nhóm đặt tên `ct-trail-24110264-24110318`, chọn **Use existing S3 bucket**, trỏ tới bucket log và để trống prefix tùy chỉnh. Nhóm bật **Log file validation**, thêm hai tag, để CloudWatch Logs và SSE-KMS ở trạng thái tắt. [Ảnh cấu hình trail](../../evidence/week-02/09-create-trail.png).
2. Trong **Choose log events**, nhóm chọn **Management events** với cả **Read** và **Write** để ghi thao tác quản trị tài nguyên. Data events, Insights và Network activity events không được chọn. [Ảnh lựa chọn sự kiện](../../evidence/week-02/10-management-events.png).
3. Sau khi tạo, nhóm mở [trang chi tiết trail](../../evidence/week-02/11-trail-created.png). Trạng thái là `Logging`, Multi-region trail là `Yes`, Log file validation là `Enabled` và API activity là `All`. Các thao tác thử nghiệm bên dưới diễn ra tại `us-east-1`.

## 5. Kiểm tra dữ liệu CloudTrail ghi vào S3

Nhóm tạo rồi xóa một Security Group thử nghiệm. Sau đó nhóm kiểm tra các đối tượng S3 ngày 17/12/2026 trong bucket `ct-logs-24110264-24110318`.

| Đường dẫn trong bucket | Quan sát tại thời điểm chụp |
| --- | --- |
| `AWSLogs/325403416451/CloudTrail/us-east-1/2026/12/17/` | [9 tệp log nén](../../evidence/week-02/17-s3-cloudtrail-logs.png). [Tệp được chọn](../../evidence/week-02/19-s3-log-object-details.png) có dung lượng 6,1 KB, mã hóa SSE-S3, thời điểm sửa cuối 17:02:44 (UTC+07:00). |
| `AWSLogs/325403416451/CloudTrail-Digest/us-east-1/2026/12/17/` | [Một tệp digest](../../evidence/week-02/20-cloudtrail-digest.png) có dung lượng 346 B. |

Ở thời điểm vừa tạo trail, trường `Last log file delivered` còn trống. Các đối tượng xuất hiện sau đó trên S3 xác nhận việc chuyển log. Tệp digest chứa thông tin phục vụ kiểm tra tính toàn vẹn. Nhóm đã xác nhận có digest, chưa có kết quả chạy kiểm tra chữ ký và hàm băm bằng `validate-logs`. [Cách AWS xác thực tệp CloudTrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-log-file-validation-intro.html).

## 6. Kiểm thử vòng đời Security Group

Ngày 17/12/2026, Hoàng Anh Kiệt tạo Security Group `ct-week02-test` trong EC2 tại `us-east-1`. Nhóm dùng mã `sg-0fd6d2a5f3f49ad9e` làm bộ lọc **Resource name** trong CloudTrail. [Event history](../../evidence/week-02/16-cloudtrail-event-history.png) hiển thị bốn sự kiện từ `ec2.amazonaws.com` cho cùng tài nguyên.

| Giờ Việt Nam (UTC+07:00) | Giờ UTC | Sự kiện CloudTrail | Kết quả trên EC2 |
| --- | --- | --- | --- |
| 17:00:05 | 10:00:05 | `CreateSecurityGroup` | [Tạo nhóm](../../evidence/week-02/12-create-security-group.png), ban đầu không có quy tắc inbound. |
| 17:06:06 | 10:06:06 | `AuthorizeSecurityGroupIngress` | [Thêm quy tắc](../../evidence/week-02/13-add-inbound-rule.png) TCP cổng 8080 từ `10.0.0.1/32`. |
| 17:09:30 | 10:09:30 | `RevokeSecurityGroupIngress` | [Thu hồi quy tắc](../../evidence/week-02/14-remove-inbound-rule.png). Danh sách inbound trở lại trống. |
| 17:14:04 | 10:14:04 | `DeleteSecurityGroup` | [Xóa nhóm thử nghiệm](../../evidence/week-02/15-delete-security-group.png). EC2 báo xóa thành công. |

Quy tắc tồn tại 3 phút 24 giây và chỉ định một địa chỉ nguồn. Kịch bản kiểm tra khả năng truy vết thay đổi cấu hình. Các sự kiện này không chứng minh đã có kết nối mạng đến cổng 8080.

### Đối chiếu sự kiện tạo nhóm với tệp log

Nhóm đối chiếu [chi tiết CreateSecurityGroup](../../evidence/week-02/18-cloudtrail-event-details.png) với bản JSON giải nén từ [đối tượng S3](../../evidence/week-02/19-s3-log-object-details.png) có tên `325403416451_CloudTrail_us-east-1_20261217T1005Z_XnToXwN8OZMzUZIf.json.gz`. Tệp chứa 41 bản ghi trong mảng `Records`, trong đó có một sự kiện `CreateSecurityGroup`.

| Trường trong bản ghi | Giá trị dùng để đối chiếu |
| --- | --- |
| `eventID` | `2c163e20-b659-40a5-a942-09e73986302e` |
| `eventTime` | `2026-12-17T10:00:05Z`, tương ứng 17:00:05 trên Console |
| `eventSource` và `awsRegion` | `ec2.amazonaws.com`, `us-east-1` |
| `requestParameters.groupName` | `ct-week02-test` |
| `responseElements.groupId` | `sg-0fd6d2a5f3f49ad9e` |
| `userIdentity.type`, `managementEvent`, `readOnly` | `AssumedRole`, `true`, `false` |

Bản ghi này khớp với ảnh Event history về mã sự kiện, thời điểm, vùng và tài nguyên. Ba thao tác tiếp theo xảy ra sau khi tệp mẫu đã được ghi lên S3. Truy vấn trên Athena ở mục 7 đọc cả thư mục log để tìm đủ bốn thao tác.

## 7. Đối chiếu bằng Athena ngày 18/12/2026

Nhóm sử dụng phiên Lab của Kiệt để đọc log ngày 17/12. Trail đã dừng ghi sau buổi thực hành, các tệp trên S3 vẫn còn để truy vấn.

| Bước | Kết quả |
| --- | --- |
| [Kiểm tra Athena](../../evidence/week-02/athena-glue/01-athena-settings.png) | Workgroup `primary`, Athena engine 3. Kết quả lưu tại `s3://ct-results-24110264-24110318/results/`. |
| [Tạo bảng](../../evidence/week-02/athena-glue/02-create-table.png) | Athena báo `Completed` cho lệnh tạo bảng `cloudtrail_db.cloudtrail_logs`. |
| [Kiểm tra Glue](../../evidence/week-02/athena-glue/03-glue-table.png) | Bảng có 20 cột. Thư mục dữ liệu là `s3://ct-logs-24110264-24110318/AWSLogs/325403416451/CloudTrail/us-east-1/`. |
| [Đọc thử](../../evidence/week-02/athena-glue/04-read-log.png) | Athena trả về 10 dòng theo giới hạn `LIMIT 10`. |

Để kiểm tra Athena có đọc đúng tệp ở mục 6 hay không, nhóm lọc theo mã sự kiện và lấy thêm cột `"$path"`.

```sql
SELECT eventid, requestid, eventname, eventtime, awsregion,
       json_extract_scalar(responseelements, '$.groupId') AS group_id,
       "$path" AS s3_object
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'ec2.amazonaws.com'
  AND eventname = 'CreateSecurityGroup'
  AND awsregion = 'us-east-1'
  AND eventid = '2c163e20-b659-40a5-a942-09e73986302e';
```

[Kết quả đối chiếu](../../evidence/week-02/athena-glue/05-event-match.png) có một dòng. Mã sự kiện, mã yêu cầu (`26f13a11-68e5-42bb-b850-ba2b30238ab5`), tên sự kiện, thời điểm, vùng và mã nhóm đều khớp với JSON ở mục 6. Cột `s3_object` trỏ đến đúng tệp nguồn. Athena quét 84.22 KB trong lần chạy `1373bef7-a020-4f8a-9109-3b854c74bc2d`.

### Kết quả 10 truy vấn

| Truy vấn | Quan sát trên Athena |
| --- | --- |
| [Q01](../../evidence/week-02/athena-glue/q01.png), [Q02](../../evidence/week-02/athena-glue/q02.png), [Q03](../../evidence/week-02/athena-glue/q03.png) | Mỗi câu trả về 0 dòng. Trong phạm vi log đã đọc, nhóm chưa thấy sự kiện ConsoleLogin. |
| [Q04](../../evidence/week-02/athena-glue/q04.png), [Q05](../../evidence/week-02/athena-glue/q05.png), [Q06](../../evidence/week-02/athena-glue/q06.png) | Có một sự kiện xóa Security Group, không thấy DeleteBucket. Q06 tổng hợp một sự kiện xóa duy nhất cho một danh tính. |
| [Q07](../../evidence/week-02/athena-glue/q07.png), [Q08](../../evidence/week-02/athena-glue/q08.png), [Q09](../../evidence/week-02/athena-glue/q09.png), [Q10](../../evidence/week-02/athena-glue/q10.png) | Mỗi câu trả về một dòng. Bốn dòng có cùng mã nhóm và khớp với bốn mốc thời gian ở mục 6. Q04 và Q10 cùng ghi nhận một lần xóa. |

## 8. Phạm vi và hỗ trợ AI

Nhóm dùng AWS Console để triển khai và chụp minh chứng. ChatGPT hỗ trợ viết và chạy truy vấn Athena. ChatGPT và OpenAI Codex hỗ trợ soạn tài liệu, đối chiếu bản ghi JSON với ảnh và kiểm tra đường dẫn. Các trạng thái trong tài liệu phản ánh các phiên Lab ngày 17 và 18/12/2026.
