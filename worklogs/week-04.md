# Nhật ký tuần 4 — Monitoring Account Activity with CloudTrail and Athena

Hoàng Anh Kiệt – 24110264  
Nguyễn Đặng Khánh Sơn – 24110318

Tuần này, nhóm kiểm thử hệ thống trên AWS Academy Learner Lab tại `us-east-1`, hoàn thành video demo và dọn tài nguyên sau khi sao lưu.

## Thời gian làm việc thực tế

Nhóm xác nhận Hoàng Anh Kiệt và Nguyễn Đặng Khánh Sơn mỗi người làm việc **9 giờ thực tế** trong tuần 4, tổng cộng **18 giờ**.

| Thành viên | MSSV | Tổng giờ thực tế trong tuần |
| --- | --- | ---: |
| Hoàng Anh Kiệt | 24110264 | 9 |
| Nguyễn Đặng Khánh Sơn | 24110318 | 9 |
| **Cả nhóm** | | **18** |

## Phân công và minh chứng

Nhóm ghi nhận tổng giờ theo từng thành viên và không bấm giờ từng đầu việc. Thời lượng dưới đây là ước tính khi tổng hợp nhật ký, dựa trên công việc đã thực hiện và tổng giờ thực tế của mỗi người.

### Hoàng Anh Kiệt

| Công việc | Minh chứng hoặc sản phẩm | Thời lượng ước tính |
| --- | --- | ---: |
| Kiểm tra trail và hai bucket, tạo Security Group, chạy Q18 và đối chiếu Event ID với CloudTrail và JSON gốc. | [Q18 và quy trình đối chiếu](../docs/week-04/week-04-implementation.md#2-theo-dõi-một-security-group-từ-khi-tạo-đến-khi-xóa) | 2 giờ |
| Kiểm tra hai bảng Glue, chạy Q19–Q21, xóa Security Group và chạy Q22 để kiểm tra vòng đời nhóm. | [19 ảnh và 5 CSV kiểm thử](../evidence/week-04/testing/) | 1 giờ 30 phút |
| Đối chiếu hai kỳ chi phí, kiểm tra lượng dữ liệu Athena quét và đề xuất cách tối ưu. | [Phân tích chi phí](../docs/week-04/cost-analysis.md), [ảnh và CSV](../evidence/week-04/cost/) | 1 giờ 30 phút |
| Hoàn thiện sơ đồ và tài liệu triển khai, quay và thuyết minh video demo. | [Kiến trúc](../architecture/architecture-final.png), [video và các mốc trình bày](../docs/week-04/demo-script.md), [quy trình triển khai](../docs/week-04/week-04-implementation.md) | 2 giờ |
| Sao lưu và kiểm tra 403 tệp, dọn tài nguyên, kiểm tra lại ngân sách và kết thúc phiên Lab. | [Quy trình dọn tài nguyên](../docs/week-04/cleanup.md), [19 ảnh minh chứng](../evidence/week-04/cleanup/) | 2 giờ |
| **Tổng thời lượng phân bổ** | | **9 giờ** |

### Nguyễn Đặng Khánh Sơn

| Công việc | Minh chứng hoặc sản phẩm | Thời lượng ước tính |
| --- | --- | ---: |
| Rà soát điều kiện lọc của Q18 và Q22, kiểm tra cách lấy Group ID và đường dẫn tệp S3. | [SQL Q18–Q22](../sql/week-04-testing.sql), [CSV Q22](../evidence/week-04/testing/q22-sg-lifecycle.csv) | 2 giờ |
| Đối chiếu mẫu đăng nhập của Q19 và số liệu lỗi API của Q20 với kết quả tuần 3. | [Mẫu đăng nhập](../evidence/week-03/query-results/login-history.csv), [thống kê tuần 3](../docs/week-03/monitoring-summary.csv) | 1 giờ 30 phút |
| Kiểm tra bốn Event ID và hai khoảng thời gian trong Q21, phân biệt hai Security Group ngày 17 và 30/12. | [Báo cáo sự cố](../docs/week-03/simulated-incident-report.md), [CSV Q21](../evidence/week-04/testing/q21-incident.csv) | 2 giờ |
| Tổng hợp tiêu chí kiểm thử, kết quả và cách kiểm tra lại năm truy vấn. | [Báo cáo kiểm thử](../docs/week-04/system-testing.md), [commit 6ac21f8](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/6ac21f8d9db01f3d65d2b6ec8ac4bb25af3dbc8e) | 2 giờ |
| Tổng hợp báo cáo tuần 4, cập nhật nhật ký và README. | [Báo cáo](../docs/week-04/Week4Report.docx), [README](../README.md), [commit 062353c](https://github.com/AnhKietK/aws-cloudtrail-athena-monitoring/commit/062353c) | 1 giờ 30 phút |
| **Tổng thời lượng phân bổ** | | **9 giờ** |

## Kết quả theo mốc công việc

- **30/12/2026** — Q18 và Q22 xác định cùng sự kiện tạo Security Group. Hai thao tác tạo và xóa cách nhau 5 giờ 02 phút 57 giây, bao gồm thời gian nghỉ giữa hai phiên Lab. Q19–Q21 khớp với mẫu đăng nhập, thống kê lỗi API và dòng thời gian sự cố ngày 17/12.
- **Trước khi dọn tài nguyên** — Kiệt hoàn thành [video demo](https://drive.google.com/file/d/1SjEGNf7MaZKL3toRZYfWwdITgwwBkDeM/view?usp=sharing) thay mặt nhóm.
- **01/01/2027** — Nhóm kiểm tra 403 tệp sao lưu, xóa trail, hai bảng, cơ sở dữ liệu và hai bucket. Chi phí ròng toàn tài khoản sau tín dụng xấp xỉ 0 USD tại thời điểm xuất. Nhóm lưu minh chứng và kết thúc phiên Lab.

## Khai báo sử dụng AI

Tuần 4, ChatGPT và OpenAI Codex hỗ trợ soạn SQL, đối chiếu CSV, tính chi phí, vẽ sơ đồ, kiểm tra bản sao và biên soạn nhật ký, [báo cáo tổng kết](../docs/week-04/Week4Report.docx). 
