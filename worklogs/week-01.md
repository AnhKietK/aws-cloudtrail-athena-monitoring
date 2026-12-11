# Nhật ký công việc Tuần 1

- **Đề tài** · Monitoring Account Activity with CloudTrail and Athena
- **Môi trường** · AWS Academy Learner Lab, `us-east-1`
- **Thời gian** · Từ ____/____/______ đến ____/____/______

## Công việc đã thực hiện

| Ngày | Người thực hiện | Công việc và kết quả | Giờ thực tế | Dịch vụ / tài nguyên | Minh chứng | Vấn đề và cách xử lý |
| --- | --- | --- | --- | --- | --- | --- |
| | | Mở AWS Management Console của Learner Lab và kiểm tra vùng N. Virginia. | | AWS Academy Learner Lab | [AWS Console](../evidence/week-01/01-aws-console.png) | |
| 11/12/2026 | | Tạo bucket log `ct-logs-24110264-24110318`. Màn hình tạo bucket hiển thị Block all public access, Versioning bật, tag `Project` và `Owner` và mã hóa SSE-S3. Danh sách S3 xác nhận bucket đã được tạo. | | Amazon S3 | [Tạo bucket](../evidence/week-01/02-create-logs-bucket.png), [Tags](../evidence/week-01/03-logs-bucket-tags.png), [Mã hóa](../evidence/week-01/04-logs-bucket-encryption.png), [Danh sách bucket](../evidence/week-01/05-s3-buckets.png) | |
| 11/12/2026 | | Tạo bucket `ct-results-24110264-24110318` để lưu kết quả Athena. Xác nhận cả hai bucket xuất hiện trong danh sách S3 tại `us-east-1`. | | Amazon S3 | [Danh sách bucket](../evidence/week-01/05-s3-buckets.png) | |
| | | Mở trang chi tiết vai trò `LabRole` có sẵn và xem danh sách quyền. | | AWS IAM / `LabRole` | [Trang chi tiết LabRole](../evidence/week-01/06-labrole.png) | Chức năng tạo policy từ CloudTrail báo thiếu quyền `access-analyzer:ListPolicyGenerations`. Chức năng này nằm ngoài phạm vi Tuần 1. |
| 11/12/2026 | | Lọc sự kiện `CreateBucket` trong CloudTrail Event History và thấy hai sự kiện tương ứng với hai bucket của nhóm. | | AWS CloudTrail | [Event History](../evidence/week-01/07-cloudtrail-event-history.png) | |
| 11/12/2026 | | Chạy truy vấn `SELECT` kiểm thử trong Athena với `cloudtrail_db` được chọn. Truy vấn báo `Completed` và trả về một dòng. | | Amazon Athena | [Kết quả truy vấn](../evidence/week-01/08-athena-test.png) | |
| | | Kiểm tra Glue Data Catalog và thấy database `cloudtrail_db` trong Catalog explorer. | | AWS Glue Data Catalog | [Database trong Glue](../evidence/week-01/09-glue-database.png) | |
| | | Vẽ sơ đồ kiến trúc mục tiêu v1 gồm CloudTrail, S3, Athena và Glue Data Catalog. | | CloudTrail, S3, Athena, Glue | [Sơ đồ kiến trúc v1](../architecture/architecture-v1.png) | |

## Tổng giờ theo thành viên

| Họ và tên | MSSV | Tổng số giờ thực tế |
| --- | --- | --- |
| Hoàng Anh Kiệt | 24110264 | |
| Nguyễn Đặng Khánh Sơn | 24110318 | |

Điền ngày còn trống và số giờ thực tế của từng việc. Cộng tổng riêng cho từng thành viên. Yêu cầu của môn học là ít nhất 8 giờ mỗi người mỗi tuần.

[Tài liệu triển khai Tuần 1](../docs/week-01-implementation.md)
