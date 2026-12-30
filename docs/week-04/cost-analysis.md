# Chi phí AWS sau kiểm thử tuần 4

**Hoàng Anh Kiệt – 24110264 · Nguyễn Đặng Khánh Sơn – 24110318**

Tại thời điểm lấy số liệu ngày 30/12/2026, AWS Cost Explorer ghi nhận **0,0036741874 USD** cho toàn tài khoản Learner Lab trong kỳ 10–30/12. Số tiền này tương đương **0,00735%** ngân sách 50 USD. S3 và Athena chiếm **83,34%** tổng chi phí. Đây là hai dịch vụ nhóm ưu tiên khi xem xét cách tiết kiệm.

## 1. Đối chiếu ngân sách và chi phí

Các mốc dưới đây theo giờ Việt Nam (UTC+7). Cost Explorer tổng hợp theo ngày UTC, với tùy chọn `Daily`, `Unblended costs` và không áp dụng bộ lọc. Phạm vi bao gồm mọi dịch vụ và khu vực của tài khoản. Dữ liệu hiện có chưa tách riêng chi phí của dự án theo tài nguyên.

| Thời điểm ngày 30/12 | Nguồn | Kết quả |
| --- | --- | --- |
| 11:10 | [Learner Lab trước kiểm thử](../../evidence/week-04/cost/01-learner-lab-budget.png) | Đã dùng 0 USD trên ngân sách 50 USD |
| 11:13 | [AWS Console](../../evidence/week-04/cost/02-aws-console-cost.png) | Chi phí tháng hiện tại hiển thị 0,00 USD |
| 16:44–16:46 | [Tổng quan Cost Explorer](../../evidence/week-04/cost/03-cost-explorer-overview.png) và [chi tiết dịch vụ](../../evidence/week-04/cost/04-cost-explorer-services.png) | 9 dịch vụ, tổng hiển thị 0,00 USD |
| 16:49 | [Loại phí](../../evidence/week-04/cost/05-cost-explorer-charge-type.png) | Chỉ có dòng Usage |
| 16:51 | [Learner Lab sau kiểm thử](../../evidence/week-04/cost/06-learner-lab-budget-after-testing.png) | Phiên đang chạy, vẫn hiển thị 0 USD trên 50 USD |

Cost Explorer hiển thị hai chữ số thập phân nên 0,0036741874 USD được làm tròn thành 0,00 USD. Theo hướng dẫn trong ảnh Learner Lab, ngân sách thường cập nhật sau mỗi 8–12 giờ. Hai lần xem ngân sách cùng hiện 0 USD chưa đủ để xác định chi phí tăng thêm trong ngày.

## 2. Kiểm tra hai bản xuất CSV

Tổng từng ngày trong [CSV theo dịch vụ](../../evidence/week-04/cost/cost-by-service.csv) khớp với [CSV theo loại phí](../../evidence/week-04/cost/cost-by-charge-type.csv) ở cả 21 ngày. Tổng của 21 dòng ngày bằng dòng tổng hợp ở đầu mỗi tệp. Toàn bộ số tiền thuộc loại `Usage`. Bản xuất không có dòng `Credit` hay `Refund`.

| Dịch vụ | Chi phí (USD) | Tỷ trọng |
| --- | ---: | ---: |
| Amazon S3 | 0,0019621874 | 53,40% |
| Amazon Athena | 0,0011000000 | 29,94% |
| Amazon CloudWatch | 0,0006000000 | 16,33% |
| AWS Key Management Service | 0,0000120000 | 0,33% |
| CloudFormation, Glue, Lambda, SNS và CloudTrail | 0 | 0,00% |
| **Tổng** | **0,0036741874** | **100,00%** |

Trong bản xuất này, phí Athena xuất hiện vào ngày 18/12 và 23/12. Ngày 30/12 có tổng bằng 0 và các ô chi phí dịch vụ còn trống. Vì vậy, chưa thể dùng con số 0,0011 USD để tính phí cho năm truy vấn kiểm thử ngày 30/12. Một số khoản có thể cập nhật muộn hơn 24 giờ. [Cách Cost Explorer cập nhật dữ liệu](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-exploring-data.html)

## 3. Biện pháp tối ưu

**S3.** Nhóm đã [tách bucket lưu nhật ký và bucket lưu kết quả](../../evidence/week-04/testing/01-s3-buckets.png). Sau khi lưu đủ minh chứng và hoàn thành video, nhóm có thể dọn các kết quả truy vấn tạm. Nếu tiếp tục vận hành, nhóm đề xuất đặt thời hạn lưu riêng cho kết quả Athena và giữ nhật ký gốc theo yêu cầu kiểm toán. Cần kiểm tra dung lượng và số yêu cầu S3 trước khi quy phần phí S3 cho từng nguyên nhân. [Quản lý kết quả Athena trên S3](https://docs.aws.amazon.com/athena/latest/ug/querying.html)

**Athena.** Năm lần chạy dưới đây quét tổng cộng 530,53 KB theo số liệu hiển thị. Với phương thức tính phí theo dữ liệu quét, Athena áp dụng mức tối thiểu 10 MB cho mỗi truy vấn SQL tính phí. Ở quy mô này, nhóm nên dùng lại kết quả đã lưu khi chỉ cần trích số liệu cho báo cáo. Khi cần kiểm chứng sự kiện mới, nhóm vẫn chạy truy vấn trên dữ liệu mới nhất. [Cách tính phí Athena](https://aws.amazon.com/athena/pricing/)

| Truy vấn | [Q18](../../evidence/week-04/testing/08-athena-q18-e2e.png) | [Q19](../../evidence/week-04/testing/12-athena-q19-logins.png) | [Q20](../../evidence/week-04/testing/13-athena-q20-api-errors.png) | [Q21](../../evidence/week-04/testing/14-athena-q21-incident.png) | [Q22](../../evidence/week-04/testing/19-athena-q22-sg-lifecycle.png) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dữ liệu quét (KB) | 99,72 | 0,65 | 128,46 | 129,55 | 172,15 |

Khi lượng nhật ký tăng, nhóm có thể thử phân vùng bảng theo ngày và lọc trực tiếp trên khóa phân vùng. Để đo hiệu quả, chạy cùng một truy vấn cho cùng khoảng thời gian trên hai cấu hình, đối chiếu kết quả và so sánh chỉ số `Data scanned`. Nhóm chưa đo mức tiết kiệm của phương án này. [Phân vùng dữ liệu trong Athena](https://docs.aws.amazon.com/athena/latest/ug/partitions.html)

## 4. Cập nhật sau khi dọn tài nguyên

Số liệu trên là mốc sau kiểm thử. Sau khi hoàn thành video và dọn tài nguyên, nhóm sẽ kiểm tra lại ngân sách và xuất lại hai báo cáo từ 10/12 đến hết ngày dọn tài nguyên khi dữ liệu đã cập nhật. Giữ riêng hai bản xuất ban đầu để so sánh. Nếu dữ liệu còn thiếu tại thời điểm nộp, báo cáo sẽ ghi rõ thời điểm lấy số liệu và phạm vi còn chờ cập nhật.

**Công cụ hỗ trợ.** ChatGPT và OpenAI Codex hỗ trợ đọc ảnh, tra cứu tài liệu AWS và soạn nội dung phân tích.
