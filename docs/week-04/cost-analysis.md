# Chi phí AWS tuần 4 trước và sau khi dọn tài nguyên

**Hoàng Anh Kiệt – 24110264 · Nguyễn Đặng Khánh Sơn – 24110318**

Ngày 01/01/2027, Cost Explorer ghi nhận **0,0059666988 USD tiền sử dụng** cho toàn tài khoản Learner Lab. Sau khi tính khoản tín dụng, chi phí ròng xấp xỉ **0,00 USD**. Số liệu ngày 01/01 còn thiếu chi tiết nên đây là kết quả tại thời điểm xuất báo cáo.

Ở lần kiểm tra ngày 30/12/2026, chi phí tạm tính cho kỳ 10–30/12 là **0,0036741874 USD**, tương đương **0,00735%** ngân sách 50 USD. S3 và Athena chiếm **83,34%** chi phí trong lần xuất này.

## 1. Ngân sách và chi phí ngày 30/12/2026

Các mốc dưới đây theo giờ Việt Nam (UTC+7). Cost Explorer tổng hợp theo ngày UTC, với tùy chọn `Daily`, `Unblended costs` và không áp dụng bộ lọc. Phạm vi bao gồm mọi dịch vụ và khu vực của tài khoản. Dữ liệu hiện có chưa tách riêng chi phí của dự án theo tài nguyên.

| Thời điểm ngày 30/12 | Nguồn | Kết quả |
| --- | --- | --- |
| 11:10 | [Learner Lab trước kiểm thử](../../evidence/week-04/cost/01-learner-lab-budget.png) | Đã dùng 0 USD trên ngân sách 50 USD |
| 11:13 | [AWS Console](../../evidence/week-04/cost/02-aws-console-cost.png) | Chi phí tháng hiện tại hiển thị 0,00 USD |
| 16:44–16:46 | [Tổng quan Cost Explorer](../../evidence/week-04/cost/03-cost-explorer-overview.png) và [chi tiết dịch vụ](../../evidence/week-04/cost/04-cost-explorer-services.png) | 9 dịch vụ, tổng hiển thị 0,00 USD |
| 16:49 | [Loại phí](../../evidence/week-04/cost/05-cost-explorer-charge-type.png) | Chỉ có dòng Usage |
| 16:51 | [Learner Lab sau kiểm thử](../../evidence/week-04/cost/06-learner-lab-budget-after-testing.png) | Phiên đang chạy, vẫn hiển thị 0 USD trên 50 USD |

Cost Explorer hiển thị hai chữ số thập phân nên 0,0036741874 USD được làm tròn thành 0,00 USD. Theo hướng dẫn trong ảnh Learner Lab, ngân sách thường cập nhật sau mỗi 8–12 giờ. Hai lần xem ngân sách cùng hiện 0 USD chưa đủ để xác định chi phí tăng thêm trong ngày.

## 2. Đối chiếu hai bản xuất theo ngày, kỳ 10–30/12/2026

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

**S3.** Nhóm đã [tách bucket lưu nhật ký và bucket lưu kết quả](../../evidence/week-04/testing/01-s3-buckets.png). Sau khi sao lưu, nhóm đã [xóa cả hai bucket](cleanup.md). Nếu tiếp tục vận hành, nhóm đề xuất đặt thời hạn lưu riêng cho kết quả Athena và giữ nhật ký gốc theo yêu cầu kiểm toán. Cần kiểm tra dung lượng và số yêu cầu S3 trước khi quy phần phí S3 cho từng nguyên nhân. [Quản lý kết quả Athena trên S3](https://docs.aws.amazon.com/athena/latest/ug/querying.html)

**Athena.** Năm lần chạy dưới đây quét tổng cộng 530,53 KB theo số liệu hiển thị. Với phương thức tính phí theo dữ liệu quét, Athena áp dụng mức tối thiểu 10 MB cho mỗi truy vấn SQL tính phí. Ở quy mô này, nhóm nên dùng lại kết quả đã lưu khi chỉ cần trích số liệu cho báo cáo. Khi cần kiểm chứng sự kiện mới, nhóm vẫn chạy truy vấn trên dữ liệu mới nhất. [Cách tính phí Athena](https://aws.amazon.com/athena/pricing/)

| Truy vấn | [Q18](../../evidence/week-04/testing/08-athena-q18-e2e.png) | [Q19](../../evidence/week-04/testing/12-athena-q19-logins.png) | [Q20](../../evidence/week-04/testing/13-athena-q20-api-errors.png) | [Q21](../../evidence/week-04/testing/14-athena-q21-incident.png) | [Q22](../../evidence/week-04/testing/19-athena-q22-sg-lifecycle.png) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dữ liệu quét (KB) | 99,72 | 0,65 | 128,46 | 129,55 | 172,15 |

Khi lượng nhật ký tăng, nhóm có thể thử phân vùng bảng theo ngày và lọc trực tiếp trên khóa phân vùng. Để đo hiệu quả, chạy cùng một truy vấn cho cùng khoảng thời gian trên hai cấu hình, đối chiếu kết quả và so sánh chỉ số `Data scanned`. Nhóm chưa đo mức tiết kiệm của phương án này. [Phân vùng dữ liệu trong Athena](https://docs.aws.amazon.com/athena/latest/ug/partitions.html)

## 4. Đối chiếu sau khi dọn tài nguyên

Ngày 01/01/2027, từ 09:18 đến 09:20 giờ Việt Nam, nhóm kiểm tra lại kỳ **10/12/2026–01/01/2027**. [Cost Explorer](../../evidence/week-04/cost/07-cost-overview-after-cleanup.png) ghi nhận 10 dịch vụ với tùy chọn `Monthly`, `Unblended costs` và không áp dụng bộ lọc. Nhóm giữ riêng hai bản xuất theo ngày ở mục 2.

| Khoản mục | Số tiền (USD) |
| --- | ---: |
| Phí sử dụng (Usage) | 0,0059666988 |
| Tín dụng (Credit) | −0,0059667026 |
| **Chi phí ròng** | **−0,0000000038** |

Tổng trong [CSV theo dịch vụ](../../evidence/week-04/cost/cost-by-service-after-cleanup.csv) và [CSV theo loại phí](../../evidence/week-04/cost/cost-by-charge-type-after-cleanup.csv) cùng bằng `-3.8e-9` USD. [Bảng dịch vụ](../../evidence/week-04/cost/08-cost-services-after-cleanup.png) hiển thị tổng là `-US$0.00` do làm tròn. [Bảng loại phí](../../evidence/week-04/cost/09-cost-charge-type-after-cleanup.png) cho thấy tín dụng đã bù gần như toàn bộ phí sử dụng. [Learner Lab](../../evidence/week-04/cost/10-learner-lab-budget-after-cleanup.png) hiển thị đã dùng 0 USD trong ngân sách 50 USD.

Hai dòng thời gian trong mỗi CSV là hai phần của kỳ báo cáo theo tháng. Dòng tháng 1 có tổng bằng 0 nhưng các ô chi tiết còn trống. Hai lần xuất có khoảng thời gian chồng lấn và mức tổng hợp khác nhau. Vì vậy, nhóm không cộng hai báo cáo hoặc coi chênh lệch giữa chúng là chi phí riêng của việc dọn tài nguyên.

**Công cụ hỗ trợ.** ChatGPT và OpenAI Codex hỗ trợ đọc ảnh, kiểm tra tổng từng kỳ trong bốn tệp CSV và biên soạn tài liệu.
