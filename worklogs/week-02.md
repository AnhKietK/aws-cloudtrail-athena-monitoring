# Nhật ký tuần 2 · Monitoring Account Activity with CloudTrail and Athena

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

**Nhóm** · Security & Compliance

## Phân công

- **Hoàng Anh Kiệt** phụ trách cấu hình CloudTrail và S3, thực hành trên Learner Lab và chụp ảnh minh chứng.
- **Nguyễn Đặng Khánh Sơn** phụ trách rà soát SQL, phân tích kết quả và tổng hợp báo cáo.

## Ngày 17/12/2026 · Ghi log CloudTrail

Kiệt kiểm tra hai bucket S3, cấu hình [bucket policy](../evidence/week-02/08-cloudtrail-bucket-policy.png) và bật [trail](../evidence/week-02/11-trail-created.png). Sau khi tạo nhóm `ct-week02-test`, Kiệt thêm rồi thu hồi quy tắc TCP 8080 cho `10.0.0.1/32` và xóa nhóm.

[Event history](../evidence/week-02/16-cloudtrail-event-history.png) ghi nhận đủ bốn thao tác. Nhóm tìm thấy sự kiện tạo nhóm trong [tệp log trên S3](../evidence/week-02/19-s3-log-object-details.png). Thư mục [CloudTrail-Digest](../evidence/week-02/20-cloudtrail-digest.png) cũng có tệp của ngày 17/12.

## Ngày 18/12/2026 · Truy vấn bằng Athena

Trong phiên Lab của Kiệt, nhóm kiểm tra [bảng Glue](../evidence/week-02/athena-glue/03-glue-table.png) và [đọc thử 10 dòng](../evidence/week-02/athena-glue/04-read-log.png). Cả [10 truy vấn](../sql/week-02-investigation.sql) đều chạy thành công.

| Truy vấn | Kết quả |
| --- | --- |
| Q01–Q03 | Không tìm thấy `ConsoleLogin` trong phần log đã đọc. |
| Q04–Q06 | Ghi nhận một lần xóa Security Group và không thấy `DeleteBucket`. |
| Q07–Q10 | Bốn sự kiện khớp với mã nhóm và thời gian trong Event history. |

[Truy vấn theo Event ID](../evidence/week-02/athena-glue/05-event-match.png) trả về một dòng. Đường dẫn trong cột `s3_object` trùng với tệp log ngày 17/12. Kiệt chụp và lưu [15 ảnh Glue và Athena](../evidence/week-02/athena-glue/).

[Phân công](../docs/week-02-task-assignment.md) · [Kết quả từng câu SQL](../docs/week-02-query-results.md) · [Khai báo sử dụng AI](../docs/week-02-implementation.md#8-phạm-vi-và-hỗ-trợ-ai)
