# Tài liệu triển khai – Tuần 1

## Giám sát hoạt động tài khoản với CloudTrail và Athena

| Mục | Nội dung |
| --- | --- |
| Môn học | Cloud Computing – Đợt 2, HK1 2026–2027 |
| Giảng viên hướng dẫn | Huỳnh Xuân Phụng |
| Nhóm | Security & Compliance |
| Thành viên 1 | Hoàng Anh Kiệt (24110264) |
| Thành viên 2 | Nguyễn Đặng Khánh Sơn (24110318) |
| Môi trường | AWS Academy Learner Lab |
| Tài khoản AWS | `325403416451` |
| Vùng triển khai | `us-east-1` (N. Virginia) |
| Ngày thực hiện có trong minh chứng | 11/12/2026 |

## 1. Mục tiêu và trạng thái Tuần 1

- [x] Kiểm tra môi trường Learner Lab và xem cấu hình của `LabRole`.
- [x] Tạo hai bucket S3 dùng cho log CloudTrail và kết quả Athena.
- [x] Kiểm tra hai sự kiện `CreateBucket` trong CloudTrail Event History.
- [x] Xác nhận Glue có database `cloudtrail_db` và Athena chạy thành công truy vấn thử.
- [x] Vẽ sơ đồ kiến trúc mục tiêu v1.
- [ ] Đối chiếu cấu hình bảo mật, tag của hai bucket sau khi tạo và vị trí lưu kết quả Athena.

## 2. Kiến trúc mục tiêu v1

[Sơ đồ kiến trúc PNG](../architecture/architecture-v1.png)

```mermaid
flowchart LR
    U["Người dùng AWS"] -->|Phát sinh sự kiện API| CT["CloudTrail trail"]
    CT -->|Ghi log JSON nén| L[("S3 · bucket log")]
    L -->|Đọc log để truy vấn| A["Athena"]
    A <-->|Tra metadata bảng| G["Glue Data Catalog · cloudtrail_db"]
    A -->|Ghi kết quả truy vấn| R[("S3 · bucket kết quả")]
```

| Thành phần | Lý do chọn |
| --- | --- |
| AWS CloudTrail | Ghi nhận hoạt động AWS theo loại sự kiện đã cấu hình. Dùng Event History để kiểm tra management events trong Tuần 1. |
| Amazon S3 | Lưu log và kết quả truy vấn trong hai bucket riêng để kiểm tra cấu hình, quản lý dữ liệu và dọn dẹp từng phần. |
| Amazon Athena | Dùng SQL để điều tra log trên S3 mà không cần triển khai máy chủ. |
| AWS Glue Data Catalog | Lưu tên cột, kiểu dữ liệu và vị trí dữ liệu cho bảng log để Athena đọc đúng cấu trúc. |
| IAM LabRole | Dùng quyền có sẵn được Learner Lab cấp theo phạm vi đề bài. |

Kiến trúc dùng S3 và Athena để phân tích log theo giới hạn của Learner Lab về tích hợp CloudWatch Logs với trail. Tuần 1 xác minh nền tảng và truy vấn thử. Trail ghi log vào S3 và bảng Athena đọc log thuộc kế hoạch Tuần 2.

## 3. Quy ước triển khai

- Vùng cho phép theo đề bài là `us-east-1` và `us-west-2`. Nhóm sử dụng `us-east-1`.
- Tên bucket dùng hậu tố gồm hai mã số sinh viên. Khi triển khai lại, kiểm tra tên còn khả dụng trong namespace đã chọn.
- Tag dự kiến cho tài nguyên của nhóm gồm `Project=CloudTrailAthena` và `Owner=24110264-24110318`.
- Số liệu thực tế bên dưới lấy từ ảnh AWS Console. Ví dụ CLI phục vụ kiểm tra hoặc tái lập khi cần.

## 4. Các bước thực hiện và kết quả

### Bước 1 – Kiểm tra môi trường và IAM

Trang IAM → Roles → `LabRole` hiển thị ARN `arn:aws:iam::325403416451:role/LabRole`, instance profile `LabInstanceProfile`, thời lượng phiên tối đa của vai trò là 1 giờ, 7 policy đính kèm và permissions boundary chưa được đặt. Giá trị 1 giờ là thuộc tính của vai trò hiển thị trong IAM. Ảnh lỗi Access Analyzer cho thấy yêu cầu được gửi từ phiên đăng nhập Learner Lab.

IAM hiển thị lỗi `Access denied to access-analyzer:ListPolicyGenerations` ở chức năng tạo policy từ CloudTrail. Chức năng này nằm ngoài phạm vi triển khai Tuần 1. [Trang IAM LabRole](../evidence/week-01/06-labrole.png) · [AWS Console](../evidence/week-01/01-aws-console.png)

### Bước 2 – Tạo bucket lưu log CloudTrail

Trong S3 → Buckets → Create bucket, màn hình tạo bucket log hiển thị các lựa chọn sau.

| Cấu hình | Giá trị trên biểu mẫu |
| --- | --- |
| Bucket và vùng | `ct-logs-24110264-24110318`, `us-east-1` |
| Loại bucket | General purpose |
| Quyền sở hữu và truy cập | ACLs disabled và Block all public access |
| Versioning | Enable |
| Tags | `Project=CloudTrailAthena`, `Owner=24110264-24110318` |
| Mã hóa mặc định | SSE-S3 |
| Storage class và Object Lock | Standard, Object Lock Disabled |

Danh sách S3 xác nhận bucket được tạo lúc 13:15:04 ngày 11/12/2026 (UTC+07:00). Hai ảnh Tags và Encryption là cùng một ảnh chụp biểu mẫu. Sau khi tạo, đối chiếu lại trong Permissions, Properties và trang quản lý tag của bucket. S3 Bucket Key áp dụng với SSE-KMS nên ví dụ cấu hình SSE-S3 chỉ cần `AES256`. [Màn hình tạo bucket](../evidence/week-01/02-create-logs-bucket.png) · [Tags và SSE-S3 trên biểu mẫu](../evidence/week-01/03-logs-bucket-tags.png) · [AWS S3 Bucket Key](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucket-key.html)

### Bước 3 – Tạo bucket lưu kết quả Athena

Danh sách S3 xác nhận bucket `ct-results-24110264-24110318` được tạo lúc 13:17:45 ngày 11/12/2026 (UTC+07:00) tại `us-east-1`. Cấu hình dự kiến là ACLs disabled, Block all public access, SSE-S3, hai tag của nhóm và Versioning tắt. Ảnh danh sách chỉ xác nhận tên, vùng và thời điểm tạo. [Danh sách hai bucket](../evidence/week-01/05-s3-buckets.png)

Ví dụ CLI để đọc trạng thái thực tế của hai bucket trong phiên Learner Lab có quyền phù hợp.

```bash
for bucket in ct-logs-24110264-24110318 ct-results-24110264-24110318; do
  aws s3api get-public-access-block --bucket "$bucket" --region us-east-1
  aws s3api get-bucket-versioning --bucket "$bucket" --region us-east-1
  aws s3api get-bucket-encryption --bucket "$bucket" --region us-east-1
  aws s3api get-bucket-tagging --bucket "$bucket" --region us-east-1
done
```

### Bước 4 – Kiểm chứng sự kiện trong CloudTrail

Trong CloudTrail → Event history, lọc `Event name = CreateBucket`. Hai kết quả có nguồn `s3.amazonaws.com` và cùng hiển thị người dùng Learner Lab của sinh viên 24110264.

| Thời điểm sự kiện (UTC+07:00) | Tài nguyên |
| --- | --- |
| 11/12/2026 13:15:03 | `ct-logs-24110264-24110318` |
| 11/12/2026 13:17:44 | `ct-results-24110264-24110318` |

Event History hiển thị management events trong 90 ngày theo vùng. Hai sự kiện trên xác nhận thao tác tạo bucket đã được ghi nhận. Chưa có minh chứng trail đưa file log vào S3 trong Tuần 1. [Ảnh Event History](../evidence/week-01/07-cloudtrail-event-history.png) · [Tài liệu CloudTrail Event History](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/view-cloudtrail-events.html)

### Bước 5 – Kiểm tra Glue Data Catalog

AWS Glue → Catalog explorer hiển thị hai database `cloudtrail_db` và `default` trong `AWSDataCatalog`. Ảnh Athena cho thấy `cloudtrail_db` đang có 0 bảng tại thời điểm kiểm thử. [Ảnh Glue Catalog explorer](../evidence/week-01/09-glue-database.png)

### Bước 6 – Chạy truy vấn thử trên Athena

Athena Query editor hiển thị workgroup `primary`, engine v3, data source `AwsDataCatalog` và database `cloudtrail_db`.

```sql
SELECT
    'CloudTrail Athena Project' AS project,
    'Week 1' AS phase,
    current_timestamp AS test_time;
```

Truy vấn báo `Completed`, trả về một dòng cùng thời điểm `2026-12-11 06:28:23.588 UTC`. Thời gian trong hàng đợi là 59 ms và thời gian chạy là 161 ms. Truy vấn thử dùng giá trị cố định và thời gian hệ thống. Việc truy vấn bảng log thuộc Tuần 2. Xác nhận đường dẫn kết quả thực tế từ lần chạy truy vấn hoặc Query settings trước khi ghi vào báo cáo. [Ảnh kết quả Athena](../evidence/week-01/08-athena-test.png) · [Cách kiểm tra vị trí kết quả Athena](https://docs.aws.amazon.com/athena/latest/ug/querying-finding-output-files.html)

## 5. Đối chiếu minh chứng sau triển khai

| Hạng mục | Trạng thái |
| --- | --- |
| Tài khoản, vùng và hai bucket | Đã thấy trong ảnh AWS Console và danh sách S3. |
| Block all public access, Versioning, SSE-S3 và tag của bucket log | Có ảnh biểu mẫu tạo bucket. Cần đối chiếu cấu hình đã lưu. |
| Cấu hình bảo mật và tag của bucket kết quả | Có ảnh xác nhận bucket tồn tại. Cần kiểm tra cấu hình đã lưu. |
| Hai sự kiện `CreateBucket`, database Glue, truy vấn thử Athena | Có ảnh minh chứng. |
| Vị trí kết quả truy vấn Athena | Chưa xác minh từ lần chạy hoặc Query settings. |
| Chi phí | Console Home hiển thị US$0.00 tại thời điểm chụp. Báo cáo chi phí cuối đợt sẽ lấy số liệu riêng. |

## 6. Kế hoạch Tuần 2

1. Chuẩn bị bucket policy cho trail dự kiến `ct-trail-24110264-24110318`. Giới hạn quyền bằng ARN `arn:aws:cloudtrail:us-east-1:325403416451:trail/ct-trail-24110264-24110318` trong điều kiện `aws:SourceArn` ở cả hai statement `s3:GetBucketAcl` và `s3:PutObject`. Quyền ghi giới hạn vào prefix `AWSLogs/325403416451/` và yêu cầu ACL `bucket-owner-full-control` theo mẫu AWS. [Bucket policy cho CloudTrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/create-s3-bucket-policy-for-cloudtrail.html)
2. Tạo trail ghi management events vào bucket log, bật log file validation và bắt đầu ghi.
3. Kiểm tra log thực tế xuất hiện trên S3, tạo bảng Athena trong `cloudtrail_db` rồi truy vấn bảng để xác nhận đọc được log.

## 7. Dọn dẹp cuối đợt

Sau khi lưu đủ minh chứng và số liệu chi phí, dừng và xóa trail của nhóm trước khi xóa bucket đích. Với bucket bật versioning, dùng chức năng **Empty** trong S3 Console để xóa cả các phiên bản và delete marker, rồi xóa bucket. Dọn các bảng, database Glue và bucket kết quả do nhóm tạo sau khi xác nhận chúng không còn được sử dụng. [Hướng dẫn làm rỗng bucket S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/empty-bucket.html)

## 8. Worklog và khai báo AI

[Worklog Tuần 1](../worklogs/week-01.md) ghi công việc, minh chứng, người thực hiện và số giờ thực tế. Tên người thực hiện và giờ do hai thành viên xác nhận và điền riêng.

| Phần được hỗ trợ | Công cụ | Nội dung hỗ trợ | Cách đối chiếu |
| --- | --- | --- | --- |
| Bản nháp tài liệu | Claude | Gợi ý cấu trúc, diễn đạt và lệnh CLI tham khảo. | Đối chiếu các mô tả triển khai với ảnh AWS Console. Các lệnh tham khảo cần được xác minh nếu nhóm sử dụng. |
| Minh chứng, worklog và rà soát tài liệu | ChatGPT | Sắp xếp và đổi tên ảnh, soạn worklog theo minh chứng, rà soát mô tả kỹ thuật và kiểm tra liên kết. | Đối chiếu nội dung với ảnh trong repo và tài liệu AWS được dẫn ở từng mục. |
