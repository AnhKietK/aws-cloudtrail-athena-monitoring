# Nhật ký công việc tuần 1

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

**Đề tài** · Monitoring Account Activity with CloudTrail and Athena

**Nhóm** · Security & Compliance

## Phân công tuần 1

| Thành viên | Phần việc | Tổng giờ thực tế |
| --- | --- | ---: |
| Hoàng Anh Kiệt | Thiết lập kho mã, thực hành trên AWS, vẽ sơ đồ và lưu minh chứng | 8 giờ |
| Nguyễn Đặng Khánh Sơn | Viết tài liệu triển khai và tổng hợp báo cáo tuần 1 | 8 giờ |

Mỗi thành viên làm 8 giờ trong tuần. Thời lượng từng việc là ước tính.

## Nhật ký ngày 11/12/2026

Nhóm thực hành trên AWS Academy Learner Lab tại vùng N. Virginia (`us-east-1`). Hai bucket xuất hiện trong danh sách S3 và có hai sự kiện `CreateBucket` tương ứng trong CloudTrail. Truy vấn thử trên Athena trả về một dòng.

| Người thực hiện | Công việc và kết quả | Thời lượng ước tính | Minh chứng |
| --- | --- | ---: | --- |
| Hoàng Anh Kiệt | Khởi tạo README và cấu trúc thư mục dự án cho sơ đồ, tài liệu, minh chứng, SQL và nhật ký. | 55 phút | [3ec474d](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/3ec474d4362b522122a40b3d3ee6b021fb84092d), [141dd7e](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/141dd7e56223916dc4a24247457e3b46eb11c51b) |
| Hoàng Anh Kiệt | Mở AWS Console, kiểm tra vùng N. Virginia và quyền của `LabRole`. | 55 phút | [Console](../evidence/week-01/01-aws-console.png) · [IAM](../evidence/week-01/06-labrole.png) |
| Hoàng Anh Kiệt | Tạo `ct-logs-24110264-24110318`. Chọn Block all public access, Versioning, hai tag và mã hóa SSE-S3 trên biểu mẫu tạo bucket. | 1 giờ 05 phút | [Biểu mẫu](../evidence/week-01/02-create-logs-bucket.png) · [Tag](../evidence/week-01/03-logs-bucket-tags.png) · [Mã hóa](../evidence/week-01/04-logs-bucket-encryption.png) |
| Hoàng Anh Kiệt | Tạo `ct-results-24110264-24110318` để lưu kết quả Athena. Kiểm tra danh sách hai bucket tại `us-east-1`. | 55 phút | [Danh sách S3](../evidence/week-01/05-s3-buckets.png) |
| Hoàng Anh Kiệt | Lọc `CreateBucket` trong CloudTrail Event history. Hai sự kiện lúc 13:15:03 và 13:17:44 khớp với hai bucket của nhóm. | 55 phút | [Event history](../evidence/week-01/07-cloudtrail-event-history.png) |
| Hoàng Anh Kiệt | Kiểm tra `cloudtrail_db` trong Glue Data Catalog và chạy truy vấn thử trên Athena. Truy vấn trả về một dòng, trạng thái `Completed`. Lúc kiểm tra, database chưa có bảng. | 1 giờ 05 phút | [Glue](../evidence/week-01/11-glue-database.png) · [Athena](../evidence/week-01/10-athena-test.png) |
| Hoàng Anh Kiệt | Sắp xếp minh chứng AWS và cập nhật nhật ký công việc tuần 1. | 1 giờ | [Ảnh tuần 1](../evidence/week-01/) · [283d094](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/283d0945a36ce030f794a310690b63c2f5235228) · [2277215](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/227721547ea8d4032111618503997a5884f4b0b7) |
| Hoàng Anh Kiệt | Chỉnh sửa sơ đồ kiến trúc CloudTrail, S3, Glue và Athena. | 1 giờ 10 phút | [Sơ đồ](../architecture/architecture-v1.png) · [Bản vẽ](../architecture/architecture-v1.drawio) · [43e59f7](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/43e59f70f05897e4d48689f172b1f52730401cd6) |
| Nguyễn Đặng Khánh Sơn | Bổ sung tài liệu triển khai, gồm cấu hình AWS, kết quả kiểm thử và kế hoạch tuần 2. | 4 giờ 08 phút | [Tài liệu triển khai](../docs/week-01/week-01-implementation.md) · [b124707](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/b1247077a7f4d4891bb38e7b9e26580f8a598f88) |
| Nguyễn Đặng Khánh Sơn | Đưa báo cáo tuần 1 lên Git và đổi tên tệp thành `Week1Report.docx`. | 3 giờ 52 phút | [Báo cáo tuần 1](../docs/week-01/Week1Report.docx) · [b124707](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/b1247077a7f4d4891bb38e7b9e26580f8a598f88), [7dbd05a](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/7dbd05a3a380e5e082226d451939874a9a16d5df) |

## Ghi chú kỹ thuật

- IAM báo thiếu quyền `access-analyzer:ListPolicyGenerations` khi mở chức năng tạo policy từ CloudTrail. Nhóm vẫn kiểm tra được các quyền hiện có của `LabRole`.
- Truy vấn tuần 1 dùng giá trị cố định và thời gian hệ thống. Sang [tuần 2](../docs/week-02/week-02-implementation.md), nhóm dùng Athena để đọc log CloudTrail từ S3.

[Tài liệu triển khai tuần 1](../docs/week-01/week-01-implementation.md) · [Khai báo sử dụng AI](../docs/week-01/week-01-implementation.md#8-worklog-và-khai-báo-ai)
