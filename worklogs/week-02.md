# Nhật ký tuần 2 · Monitoring Account Activity with CloudTrail and Athena

- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

**Nhóm** · Security & Compliance

## Phân công

- **Hoàng Anh Kiệt** phụ trách cấu hình CloudTrail và S3, thực hành trên Learner Lab và chụp ảnh minh chứng.
- **Nguyễn Đặng Khánh Sơn** phụ trách rà soát SQL, phân tích kết quả và tổng hợp báo cáo.

## Thời gian theo công việc

Mỗi thành viên làm 8 giờ trong tuần. Thời lượng từng việc là ước tính.

### Hoàng Anh Kiệt - 24110264

| STT | Công việc | Thời lượng ước tính |
| ---: | --- | ---: |
| 1 | Kiểm tra hai bucket S3, quyền truy cập, mã hóa và thẻ tài nguyên. | 1 giờ |
| 2 | Cấu hình bucket policy, tạo trail và bật Log file validation. | 1 giờ 15 phút |
| 3 | Tạo Security Group, thêm và thu hồi quy tắc TCP 8080, xóa nhóm thử nghiệm. | 1 giờ 10 phút |
| 4 | Đối chiếu Event history với tệp log trên S3 và kiểm tra tệp digest. | 1 giờ 05 phút |
| 5 | Kiểm tra bảng Glue và đọc thử log bằng Athena. | 1 giờ |
| 6 | Chạy 10 truy vấn và đối chiếu sự kiện tạo nhóm với tệp JSON. | 1 giờ 15 phút |
| 7 | Lưu 35 ảnh minh chứng và cập nhật tài liệu triển khai. | 1 giờ 15 phút |
| | **Tổng giờ thực tế trong tuần** | **8 giờ** |

### Nguyễn Đặng Khánh Sơn - 24110318

| STT | Công việc | Thời lượng ước tính |
| ---: | --- | ---: |
| 1 | Rà soát lệnh tạo bảng CloudTrail và cấu trúc dữ liệu trong Glue. | 1 giờ 15 phút |
| 2 | Kiểm tra bộ lọc đăng nhập và thống kê theo IP ở Q01 đến Q03. | 1 giờ 15 phút |
| 3 | Đối chiếu các yêu cầu xóa tài nguyên ở Q04 đến Q06. | 1 giờ 20 phút |
| 4 | Phân tích kết quả Q07 đến Q10 theo mã Security Group, nguồn truy cập và thời gian. | 1 giờ 30 phút |
| 5 | Tổng hợp bảng kết quả và liên kết đến ảnh minh chứng. | 1 giờ 15 phút |
| 6 | Rà soát phân công, nhật ký công việc và báo cáo tuần 2. | 1 giờ 25 phút |
| | **Tổng giờ thực tế trong tuần** | **8 giờ** |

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

[Phân công](../docs/week-02/week-02-task-assignment.md) · [Kết quả từng câu SQL](../docs/week-02/week-02-query-results.md) · [Khai báo sử dụng AI](../docs/week-02/week-02-implementation.md#8-phạm-vi-và-hỗ-trợ-ai)
