# Tuần 2 · Đọc log CloudTrail bằng Glue và Athena

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

Ngày 18/12/2026, Hoàng Anh Kiệt phụ trách buổi thực hành trên AWS Academy Learner Lab và lưu [15 ảnh minh chứng](../../evidence/week-02/athena-glue/). Nguyễn Đặng Khánh Sơn phụ trách rà soát các câu SQL và phân tích kết quả truy vấn.

## 1. Nguồn dữ liệu

Nhóm dùng các tệp CloudTrail ngày 17/12/2026 trong [bucket lưu log](../../evidence/week-02/17-s3-cloudtrail-logs.png). Các tệp nằm dưới `AWSLogs/325403416451/CloudTrail/us-east-1/2026/12/17/`. Trong đó, [tệp mẫu](../../evidence/week-02/19-s3-log-object-details.png) chứa bản ghi tạo Security Group. Ba thao tác tiếp theo xảy ra sau khi CloudTrail đã ghi tệp này. Vì vậy, nhóm truy vấn cả thư mục log của vùng `us-east-1`.

## 2. Thiết lập bảng và đọc thử

1. Trong Athena, chọn `AwsDataCatalog`, database `cloudtrail_db` và workgroup `primary`. [Query settings](../../evidence/week-02/athena-glue/01-athena-settings.png) hiển thị nơi lưu kết quả là `s3://ct-results-24110264-24110318/results/`.
2. Chạy [lệnh tạo bảng](../../sql/create-cloudtrail-table.sql) trong Query editor. [Athena báo Completed](../../evidence/week-02/athena-glue/02-create-table.png).
3. Trong Glue Data Catalog, mở [cloudtrail_logs](../../evidence/week-02/athena-glue/03-glue-table.png). Bảng có 20 cột và đọc log từ `s3://ct-logs-24110264-24110318/AWSLogs/325403416451/CloudTrail/us-east-1/`. Tệp digest nằm ở thư mục khác.
4. Đọc thử 10 bản ghi mới nhất. Cột `s3_object` cho biết tệp nào chứa từng bản ghi.

```sql
SELECT eventtime, eventname, awsregion, eventid, "$path" AS s3_object
FROM cloudtrail_db.cloudtrail_logs
ORDER BY eventtime DESC, eventid
LIMIT 10;
```

[Truy vấn đọc thử](../../evidence/week-02/athena-glue/04-read-log.png) trả về 10 dòng theo giới hạn đã đặt.

## 3. Phân tích log

Nhóm chạy riêng từng câu trong [week-02-investigation.sql](../../sql/week-02-investigation.sql). [Bảng kết quả](week-02-query-results.md) ghi lại mã thực thi, số dòng và thời gian chạy.

- **Q01–Q03** tìm sự kiện đăng nhập Console, lọc các lần đăng nhập lỗi và thống kê theo IP. Cả ba câu trả về 0 dòng trong phạm vi dữ liệu đã đọc.
- **Q04–Q06** tìm thao tác xóa, kiểm tra riêng `DeleteBucket` và đếm số sự kiện xóa theo danh tính. Q04 và Q06 đều phản ánh cùng một lần xóa Security Group.
- **Q07–Q10** truy vết bốn thay đổi trên `sg-0fd6d2a5f3f49ad9e`. Nhóm đối chiếu cùng mã tài nguyên và thời gian với [Event history](../../evidence/week-02/16-cloudtrail-event-history.png).

## 4. Khớp bản ghi S3 với Athena

Nhóm lấy mã sự kiện từ [chi tiết CreateSecurityGroup](../../evidence/week-02/18-cloudtrail-event-details.png) để kiểm tra lại tệp nguồn. Với sự kiện này, EC2 trả về mã Security Group trong `responseElements.groupId`.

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

[Kết quả thực tế](../../evidence/week-02/athena-glue/05-event-match.png) có đúng một dòng. Bản ghi lúc `2026-12-17T10:00:05Z` trỏ tới nhóm `sg-0fd6d2a5f3f49ad9e`. Tên tệp cuối đường dẫn là `325403416451_CloudTrail_us-east-1_20261217T1005Z_XnToXwN8OZMzUZIf.json.gz`. Xem [bảng kết quả](week-02-query-results.md) để đối chiếu mã thực thi với mã sự kiện.
