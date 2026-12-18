# Nhật ký công việc tuần 1

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

**Đề tài** · Monitoring Account Activity with CloudTrail and Athena

**Nhóm** · Security & Compliance

**Môi trường** · AWS Academy Learner Lab, `us-east-1`

**Ngày có minh chứng** · 11/12/2026 (UTC+07:00)

## Công việc và thời lượng theo thành viên

| Người thực hiện | MSSV | Phần việc có minh chứng | Tổng giờ nhóm đã nhập | Trạng thái |
| --- | --- | --- | ---: | --- |
| Hoàng Anh Kiệt | 24110264 | Khởi tạo kho mã, thao tác AWS, lưu minh chứng, cập nhật sơ đồ và nhật ký | 8 | Chưa xác nhận giờ từng việc |
| Nguyễn Đặng Khánh Sơn | 24110318 | Đưa tài liệu triển khai và báo cáo tuần 1 lên Git | 8 | Chưa xác nhận giờ từng việc |

Môn học yêu cầu tối thiểu 8 giờ/người/tuần. Cột **Phân bổ tham khảo (giờ)** chia đều tổng 8 giờ đã nhập theo số đầu việc của mỗi người. Kiệt có 8 đầu việc, mỗi việc 1 giờ. Sơn có 2 đầu việc, mỗi việc 4 giờ. Hai thành viên cần xác nhận thời gian đã làm ở cột **Giờ thực tế** trước khi nộp.

## Chi tiết ngày 11/12/2026

| Người thực hiện | Công việc và kết quả | Phân bổ tham khảo (giờ) | Giờ thực tế | Minh chứng |
| --- | --- | ---: | --- | --- |
| Hoàng Anh Kiệt | Khởi tạo README và cấu trúc thư mục dự án cho sơ đồ, tài liệu, minh chứng, SQL và nhật ký. | 1 | Chờ xác nhận | [3ec474d](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/3ec474d4362b522122a40b3d3ee6b021fb84092d), [141dd7e](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/141dd7e56223916dc4a24247457e3b46eb11c51b) |
| Hoàng Anh Kiệt | Mở AWS Console, kiểm tra vùng N. Virginia và quyền của `LabRole`. | 1 | Chờ xác nhận | [Console](../evidence/week-01/01-aws-console.png) · [IAM](../evidence/week-01/06-labrole.png) |
| Hoàng Anh Kiệt | Tạo `ct-logs-24110264-24110318`. Trên biểu mẫu đã chọn chặn truy cập công khai, Versioning, hai tag và SSE-S3. | 1 | Chờ xác nhận | [Biểu mẫu](../evidence/week-01/02-create-logs-bucket.png) · [Tag](../evidence/week-01/03-logs-bucket-tags.png) · [Mã hóa](../evidence/week-01/04-logs-bucket-encryption.png) |
| Hoàng Anh Kiệt | Tạo `ct-results-24110264-24110318` để lưu kết quả Athena. Kiểm tra danh sách hai bucket tại `us-east-1`. | 1 | Chờ xác nhận | [Danh sách S3](../evidence/week-01/05-s3-buckets.png) |
| Hoàng Anh Kiệt | Lọc `CreateBucket` trong CloudTrail Event history. Hai sự kiện lúc 13:15:03 và 13:17:44 khớp với hai bucket của nhóm. | 1 | Chờ xác nhận | [Event history](../evidence/week-01/07-cloudtrail-event-history.png) |
| Hoàng Anh Kiệt | Kiểm tra `cloudtrail_db` trong Glue Data Catalog và chạy truy vấn thử trên Athena. Truy vấn trả về một dòng, trạng thái `Completed`. Database lúc này có 0 bảng. | 1 | Chờ xác nhận | [Glue](../evidence/week-01/11-glue-database.png) · [Athena](../evidence/week-01/10-athena-test.png) |
| Hoàng Anh Kiệt | Sắp xếp minh chứng AWS và cập nhật nhật ký công việc tuần 1. | 1 | Chờ xác nhận | [Ảnh tuần 1](../evidence/week-01/) · [283d094](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/283d0945a36ce030f794a310690b63c2f5235228) · [2277215](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/227721547ea8d4032111618503997a5884f4b0b7) |
| Hoàng Anh Kiệt | Chỉnh sửa sơ đồ kiến trúc CloudTrail, S3, Glue và Athena. | 1 | Chờ xác nhận | [Sơ đồ](../architecture/architecture-v1.png) · [Bản vẽ](../architecture/architecture-v1.drawio) · [43e59f7](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/43e59f70f05897e4d48689f172b1f52730401cd6) |
| Nguyễn Đặng Khánh Sơn | Bổ sung tài liệu triển khai, gồm cấu hình AWS, kết quả kiểm thử và kế hoạch tuần 2. | 4 | Chờ xác nhận | [Tài liệu triển khai](../docs/week-01-implementation.md) · [b124707](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/b1247077a7f4d4891bb38e7b9e26580f8a598f88) |
| Nguyễn Đặng Khánh Sơn | Đưa báo cáo tuần 1 lên Git và đổi tên tệp thành `Week1Report.docx`. | 4 | Chờ xác nhận | [Báo cáo tuần 1](../docs/Week1Report.docx) · [b124707](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/b1247077a7f4d4891bb38e7b9e26580f8a598f88), [7dbd05a](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/7dbd05a3a380e5e082226d451939874a9a16d5df) |

## Lưu ý khi đối chiếu

- IAM báo thiếu quyền `access-analyzer:ListPolicyGenerations` ở mục tạo policy từ CloudTrail. Nhóm tiếp tục dùng quyền sẵn có của Learner Lab.
- Truy vấn tuần 1 dùng các giá trị cố định và thời gian hệ thống. Việc đọc log thật từ S3 thuộc phần triển khai tuần 2.
- Nhóm dùng AI để hỗ trợ soạn tài liệu, sắp xếp minh chứng và rà soát liên kết. Chi tiết có trong [mục 8 của tài liệu tuần 1](../docs/week-01-implementation.md).
