# Nhật ký tuần 3 — Monitoring Account Activity with CloudTrail and Athena

Hoàng Anh Kiệt - 24110264  
Nguyễn Đặng Khánh Sơn - 24110318

Nhóm Security & Compliance thực hiện phân tích trên AWS Academy Learner Lab ở `us-east-1`. Tổng thời gian do nhóm cung cấp là **9 giờ mỗi thành viên**. Thời lượng phân bổ theo đầu việc là ước tính, làm tròn đến nửa giờ.

## Phân công và thời gian

| Người thực hiện | Công việc | Minh chứng hoặc sản phẩm | Giờ phân bổ |
| --- | --- | --- | ---: |
| Hoàng Anh Kiệt | Kiểm tra bucket, tệp CloudTrail và bảng Athena của tuần 2 | [S3](../evidence/week-03/02-s3-cloudtrail-logs.png), [Athena](../evidence/week-03/03-athena-cloudtrail-table.png) | 1,5 |
| Hoàng Anh Kiệt | Thực hành truy vấn và kiểm tra nguồn đăng nhập bổ sung, đối chiếu API có lỗi | [Q12](../evidence/week-03/athena/q12-api-frequency.png), [Q16b](../evidence/week-03/athena/q16b-new-ip.png), [Q17](../evidence/week-03/athena/q17-api-errors.png) | 2,5 |
| Hoàng Anh Kiệt | Lưu, phân loại và kiểm tra ảnh cùng CSV | [Minh chứng tuần 3](../evidence/week-03/) | 1,5 |
| Hoàng Anh Kiệt | Thiết kế luồng cảnh báo và xác định ngưỡng cần kiểm tra | [Sơ đồ](../architecture/week-03-monitoring.png), [phương án](../docs/week-03/alerting-design.md) | 2 |
| Hoàng Anh Kiệt | Tổng hợp quy trình triển khai và tiến độ vào README | [Triển khai](../docs/week-03/week-03-implementation.md), [README](../README.md) | 1,5 |
| Nguyễn Đặng Khánh Sơn | Rà soát truy vấn theo danh tính, IP và mã lỗi | [SQL](../sql/) | 2 |
| Nguyễn Đặng Khánh Sơn | Đối chiếu CSV và kiểm tra các trường hợp 0 dòng | [Chín bản xuất Athena](../evidence/week-03/query-results/) | 1,5 |
| Nguyễn Đặng Khánh Sơn | Tổng hợp tần suất và phân tích kết quả | [Bảng CSV](../docs/week-03/monitoring-summary.csv), [nhận xét](../docs/week-03/week-03-query-results.md) | 2 |
| Nguyễn Đặng Khánh Sơn | Lập dòng thời gian, phân tích quy tắc TCP 8080 và phạm vi ảnh hưởng | [Báo cáo sự cố mô phỏng](../docs/week-03/simulated-incident-report.md) | 2 |
| Nguyễn Đặng Khánh Sơn | Tổng hợp báo cáo tuần và đối chiếu nhật ký nhóm | [Báo cáo tuần 3](../docs/week-03/Week3Report.docx) | 1,5 |

| Thành viên | MSSV | Tổng giờ thực tế trong tuần |
| --- | --- | ---: |
| Hoàng Anh Kiệt | 24110264 | 9 |
| Nguyễn Đặng Khánh Sơn | 24110318 | 9 |
| **Cả nhóm** | | **18** |

## Kết quả theo buổi làm việc của nhóm

- **23/12/2026** — Nhóm sử dụng dữ liệu trên S3, phân tích 565 lượt API, tách 213 lượt có mã lỗi và đối chiếu 4 sự kiện đăng nhập từ Event history. Thư mục minh chứng có 17 ảnh và 9 CSV.
- **24/12/2026** — Nhóm tổng hợp số liệu theo danh tính và nguồn dịch vụ, phân tích kịch bản Security Group, lập sơ đồ cảnh báo và chuẩn bị báo cáo. Phần EventBridge và CloudWatch dừng ở thiết kế theo phạm vi Learner Lab.

[Phạm vi hỗ trợ của AI](../docs/week-03/week-03-implementation.md#6-phân-công-và-công-cụ-hỗ-trợ)
