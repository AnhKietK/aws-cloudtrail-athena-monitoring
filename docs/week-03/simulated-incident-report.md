# Báo cáo sự cố mô phỏng về thay đổi Security Group

Hoàng Anh Kiệt - 24110264  
Nguyễn Đặng Khánh Sơn - 24110318

**Kết luận điều tra.** Phiên `voclabs` đã thêm quyền truy cập TCP 8080 từ `10.0.0.1/32` vào `ct-week02-test` rồi thu hồi sau 204 giây. Nhóm đã xóa Security Group thử nghiệm. Bằng chứng hiện có xác nhận thay đổi cấu hình, chưa chứng minh có lưu lượng tới cổng 8080.

## Tình huống và phạm vi

Giả định người trực giám sát phát hiện một quy tắc inbound chưa kèm thông tin phê duyệt. Câu hỏi cần trả lời là ai đã thay đổi, nguồn nào được phép truy cập, trong bao lâu và tài nguyên còn tồn tại hay không. Phần giả lập là tình huống nhận cảnh báo. Nhóm dùng các sự kiện thật của bài thực hành ngày 17/12/2026 và phân tích lại trong tuần 3.

- **Tài nguyên** — EC2 Security Group `sg-0fd6d2a5f3f49ad9e`, VPC `vpc-02e6fd2971c1d6637`, Region `us-east-1`.
- **Danh tính** — Phiên role `voclabs` trong Learner Lab của Hoàng Anh Kiệt. [Q08](../../evidence/week-02/athena-glue/q08.png) cho biết ARN phiên và IP gửi yêu cầu API. IP này trùng với địa chỉ được gắn nhãn `IP-02` trong bản xuất đăng nhập ngày 17/12. IP trùng khớp chưa đủ để xác nhận hai sự kiện dùng cùng một phiên kỹ thuật.
- **Phạm vi mạng** — `10.0.0.1/32` là nguồn được phép trong luật inbound, chỉ gồm một địa chỉ. Đây là trường khác với IP mà phiên quản trị dùng để gọi API.

## Dòng thời gian ngày 17/12/2026

| UTC | Việt Nam | Bằng chứng Athena | CloudTrail eventID |
| --- | --- | --- | --- |
| 10:00:05 | 17:00:05 | [CreateSecurityGroup](../../evidence/week-02/athena-glue/q07.png) | `2c163e20-b659-40a5-a942-09e73986302e` |
| 10:06:06 | 17:06:06 | [AuthorizeSecurityGroupIngress](../../evidence/week-02/athena-glue/q08.png) | `c2b3cabe-a2ad-43d0-9db3-232f477d2da2` |
| 10:09:30 | 17:09:30 | [RevokeSecurityGroupIngress](../../evidence/week-02/athena-glue/q09.png) | `0dc5038b-7c8d-4486-81fd-ca92e8451344` |
| 10:14:04 | 17:14:04 | [DeleteSecurityGroup](../../evidence/week-02/athena-glue/q10.png) | `8abef355-46ba-4e2c-8edd-186cef1beedc` |

## Cách kiểm chứng

1. Tra mã nhóm trong [Event history](../../evidence/week-02/16-cloudtrail-event-history.png). So sánh `eventID`, giờ UTC và Region với [bốn truy vấn Q07–Q10](../../sql/week-02-investigation.sql).
2. Đối chiếu quy tắc lúc [thêm](../../evidence/week-02/13-add-inbound-rule.png) và sau khi [thu hồi](../../evidence/week-02/14-remove-inbound-rule.png). Khoảng tồn tại của quy tắc là 3 phút 24 giây. Thời gian từ lúc tạo đến lúc xóa cả nhóm là 13 phút 59 giây.
3. Với sự kiện tạo nhóm, [truy vấn đường dẫn tệp](../../evidence/week-02/athena-glue/05-event-match.png) trỏ tới đúng [đối tượng S3](../../evidence/week-02/19-s3-log-object-details.png). Đối chiếu cấp tệp này áp dụng cho sự kiện tạo nhóm.
4. Lọc [CSV Q13](../../evidence/week-03/query-results/q13-api-ranking.csv) theo `ec2.amazonaws.com` và bốn tên API trên. Mỗi thao tác có một lượt. Dựa vào bản ghi chi tiết để kết luận về mã nhóm, vì CSV tổng hợp không chứa `groupId`.

## Đánh giá và xử lý

**Ưu tiên rà soát ban đầu ở mức trung bình.** Một quy tắc mới có thể thay đổi khả năng truy cập của tài nguyên gắn với nhóm. CIDR hẹp và thời gian ngắn làm giảm phạm vi cần xem xét, nhưng không loại trừ việc truy cập. Nhóm chưa có bằng chứng về máy đích đang lắng nghe, kết nối thành công hoặc thiệt hại. Không gán 213 lỗi API trong toàn mẫu cho tình huống này.

**Trạng thái đã đóng trong Lab.** [Ảnh xóa nhóm](../../evidence/week-02/15-delete-security-group.png) và Q10 xác nhận cleanup. Nếu gặp tình huống tương tự ngoài bài thử, người trực cần kiểm tra phê duyệt, tài nguyên gắn nhóm và các nguồn log mạng hoặc ứng dụng sẵn có. Nếu phát hiện thay đổi trái phép, chuyển người có thẩm quyền xử lý và lưu Event ID để đối chiếu.

**Phòng ngừa.** [Thiết kế cảnh báo](alerting-design.md) theo dõi thao tác thêm inbound thành công. Thông báo cần có thời gian, Region, mã nhóm, danh tính và Event ID để người trực tra cứu lại.
