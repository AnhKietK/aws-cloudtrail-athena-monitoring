-- Athena engine 3. Chạy riêng từng câu Q01–Q10. Thời gian CloudTrail theo UTC.
-- Các truy vấn chi tiết lấy tối đa 100 dòng mới nhất trong phạm vi bảng.

-- Q01. Các lần đăng nhập AWS Console và kết quả
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       json_extract_scalar(responseelements, '$.ConsoleLogin') AS login_result,
       errorcode, errormessage
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'signin.amazonaws.com' AND eventname = 'ConsoleLogin'
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q02. Các lần đăng nhập bị từ chối hoặc gặp lỗi
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       json_extract_scalar(responseelements, '$.ConsoleLogin') AS login_result,
       errorcode, errormessage
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'signin.amazonaws.com' AND eventname = 'ConsoleLogin'
  AND (json_extract_scalar(responseelements, '$.ConsoleLogin') = 'Failure'
       OR errorcode IS NOT NULL OR errormessage = 'Failed authentication')
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q03. Số lần đăng nhập theo IP, đếm mỗi eventID một lần
SELECT sourceipaddress, COUNT(DISTINCT eventid) AS login_attempts,
       MIN(eventtime) AS first_seen_utc, MAX(eventtime) AS last_seen_utc
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'signin.amazonaws.com' AND eventname = 'ConsoleLogin'
GROUP BY sourceipaddress
ORDER BY login_attempts DESC, sourceipaddress;

-- Q04. Các yêu cầu Delete* trên nhiều dịch vụ hoặc TerminateInstances của EC2 không có mã lỗi
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       eventsource, requestparameters
FROM cloudtrail_db.cloudtrail_logs
WHERE (eventname LIKE 'Delete%' OR eventname = 'TerminateInstances')
  AND errorcode IS NULL
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q05. Ai đã gọi DeleteBucket, bucket nào và có gặp lỗi không?
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       json_extract_scalar(requestparameters, '$.bucketName') AS bucket_name,
       errorcode, errormessage
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 's3.amazonaws.com' AND eventname = 'DeleteBucket'
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q06. Số yêu cầu xóa theo danh tính, cùng phạm vi API với Q04
SELECT COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       COUNT(DISTINCT eventid) AS deletion_calls, MAX(eventtime) AS last_seen_utc
FROM cloudtrail_db.cloudtrail_logs
WHERE (eventname LIKE 'Delete%' OR eventname = 'TerminateInstances')
  AND errorcode IS NULL
GROUP BY 1
ORDER BY deletion_calls DESC, actor;

-- Q07. Tạo security group
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       requestid,
       json_extract_scalar(responseelements, '$.groupId') AS group_id,
       json_extract_scalar(requestparameters, '$.groupName') AS group_name,
       json_extract_scalar(requestparameters, '$.vpcId') AS vpc_id
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'ec2.amazonaws.com' AND eventname = 'CreateSecurityGroup'
  AND errorcode IS NULL
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q08. Thêm quy tắc inbound
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       requestid,
       json_extract_scalar(requestparameters, '$.groupId') AS group_id,
       requestparameters AS rule_details
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'ec2.amazonaws.com' AND eventname = 'AuthorizeSecurityGroupIngress'
  AND errorcode IS NULL
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q09. Thu hồi quy tắc inbound
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       requestid,
       json_extract_scalar(requestparameters, '$.groupId') AS group_id,
       requestparameters AS rule_details
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'ec2.amazonaws.com' AND eventname = 'RevokeSecurityGroupIngress'
  AND errorcode IS NULL
ORDER BY eventtime DESC, eventid
LIMIT 100;

-- Q10. Xóa security group
SELECT eventtime, eventname, eventid, awsregion, sourceipaddress,
       COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       requestid,
       json_extract_scalar(requestparameters, '$.groupId') AS group_id,
       json_extract_scalar(requestparameters, '$.groupName') AS group_name
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'ec2.amazonaws.com' AND eventname = 'DeleteSecurityGroup'
  AND errorcode IS NULL
ORDER BY eventtime DESC, eventid
LIMIT 100;
