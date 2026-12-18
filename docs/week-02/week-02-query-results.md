# Tuần 2 · Kết quả phân tích log CloudTrail

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

Ngày 18/12/2026, Athena đọc được cả bốn sự kiện quản trị của Security Group `sg-0fd6d2a5f3f49ad9e` ngày 17/12. Các mốc thời gian khớp với [Event history](../../evidence/week-02/16-cloudtrail-event-history.png). Quy tắc cho phép TCP 8080 từ `10.0.0.1/32` tồn tại 3 phút 24 giây. Các sự kiện quản trị này chưa cho biết có kết nối nào đến cổng 8080 hay không.

## Môi trường thực hành

- [Workgroup và thư mục kết quả](../../evidence/week-02/athena-glue/01-athena-settings.png) · `primary`, Athena engine 3, `s3://ct-results-24110264-24110318/results/`.
- [Tạo bảng](../../evidence/week-02/athena-glue/02-create-table.png) · `Completed`, mã thực thi `f7f0389c-5224-478c-98c5-a17b70ea5c19`.
- [Glue](../../evidence/week-02/athena-glue/03-glue-table.png) · `AwsDataCatalog`, `cloudtrail_db.cloudtrail_logs`, 20 cột. Nguồn là `s3://ct-logs-24110264-24110318/AWSLogs/325403416451/CloudTrail/us-east-1/`.
- [Đọc thử](../../evidence/week-02/athena-glue/04-read-log.png) · `Completed`, mã thực thi `afd63f91-2a5d-49d8-8e0a-1cd51011309b`, 10 dòng theo `LIMIT 10`, 84.22 KB.

## Kết quả 10 câu SQL

Cả [10 câu](../../sql/week-02-investigation.sql) đều có trạng thái `Completed`. Mỗi câu quét 84.22 KB. Kiệt lưu ảnh kết quả theo mã truy vấn từ Q01 đến Q10.

| Ảnh | Dòng | Thời gian chạy (ms) | Query execution ID | Diễn giải |
| --- | ---: | ---: | --- | --- |
| [Q01](../../evidence/week-02/athena-glue/q01.png) | 0 | 945 | `e9b87e51-571d-4602-99e4-1e3ab8022741` | Không thấy `ConsoleLogin` trong dữ liệu đã quét. |
| [Q02](../../evidence/week-02/athena-glue/q02.png) | 0 | 597 | `e20a9c60-e011-498e-8670-fa707fbc06a5` | Không có bản ghi đăng nhập thỏa điều kiện lỗi. |
| [Q03](../../evidence/week-02/athena-glue/q03.png) | 0 | 817 | `bf982013-dd73-4efa-afd7-a224f9b204de` | Không có IP đăng nhập để tổng hợp. |
| [Q04](../../evidence/week-02/athena-glue/q04.png) | 1 | 1147 | `7f1ab736-1c44-4d76-baa6-939a70a5f19d` | Một yêu cầu `DeleteSecurityGroup` không có mã lỗi, trùng sự kiện Q10. |
| [Q05](../../evidence/week-02/athena-glue/q05.png) | 0 | 753 | `ba747aad-857b-4a14-b913-d5c13bc5c23d` | Không thấy `DeleteBucket`, kể cả yêu cầu có mã lỗi. |
| [Q06](../../evidence/week-02/athena-glue/q06.png) | 1 | 667 | `ed906075-4b1b-4f95-ae7b-fdd34fff3f34` | Một danh tính, một `eventID` xóa duy nhất. Lần cuối lúc 10:14:04 UTC. |
| [Q07](../../evidence/week-02/athena-glue/q07.png) | 1 | 811 | `612399c3-44dd-449e-81d1-66b38ae6e716` | Tạo `ct-week02-test` trong VPC `vpc-02e6fd2971c1d6637`. |
| [Q08](../../evidence/week-02/athena-glue/q08.png) | 1 | 749 | `1f42c290-c5a4-4aa5-8e67-1aaeeb85d2d8` | Cho phép TCP 8080 từ `10.0.0.1/32`. |
| [Q09](../../evidence/week-02/athena-glue/q09.png) | 1 | 700 | `c1c97dc8-f5b8-4b01-a4bd-279f2236fcbb` | Thu hồi cùng quy tắc sau 3 phút 24 giây. |
| [Q10](../../evidence/week-02/athena-glue/q10.png) | 1 | 683 | `82c46114-a449-48f4-8450-0a0aaba1672c` | Xóa đúng nhóm đã tạo ở Q07 sau 13 phút 59 giây. |

Q01–Q03 không đủ để kết luận tài khoản chưa từng đăng nhập. Bảng chỉ bao gồm các tệp đã có ở nhánh `us-east-1/`. Q03 và Q06 trả về các nhóm tổng hợp. Khi đếm sự kiện xóa, chỉ tính một lần mã sự kiện xuất hiện ở cả Q04 và Q10.

## Đối chiếu nguồn

| Giờ UTC ngày 17/12 | Sự kiện | CloudTrail eventID |
| --- | --- | --- |
| 10:00:05 | `CreateSecurityGroup` | `2c163e20-b659-40a5-a942-09e73986302e` |
| 10:06:06 | `AuthorizeSecurityGroupIngress` | `c2b3cabe-a2ad-43d0-9db3-232f477d2da2` |
| 10:09:30 | `RevokeSecurityGroupIngress` | `0dc5038b-7c8d-4486-81fd-ca92e8451344` |
| 10:14:04 | `DeleteSecurityGroup` | `8abef355-46ba-4e2c-8edd-186cef1beedc` |

[Truy vấn kiểm tra riêng](week-02-athena-glue.md#4-khớp-bản-ghi-s3-với-athena) có mã thực thi `1373bef7-a020-4f8a-9109-3b854c74bc2d`. [Ảnh 05](../../evidence/week-02/athena-glue/05-event-match.png) ghi nhận `Completed`, một dòng, 523 ms và 84.22 KB. Tên tệp trong cột `s3_object` trùng với [đối tượng S3](../../evidence/week-02/19-s3-log-object-details.png) là `325403416451_CloudTrail_us-east-1_20261217T1005Z_XnToXwN8OZMzUZIf.json.gz`. Sáu giá trị còn lại khớp với JSON gồm `eventID` của dòng đầu, `requestID` là `26f13a11-68e5-42bb-b850-ba2b30238ab5`, tên `CreateSecurityGroup`, thời điểm `2026-12-17T10:00:05Z`, vùng `us-east-1` và mã nhóm `sg-0fd6d2a5f3f49ad9e`.

Mã thực thi xác định một lần chạy SQL trên Athena. Mã sự kiện xác định thao tác được CloudTrail ghi nhận. Hai mã này có mục đích khác nhau.
