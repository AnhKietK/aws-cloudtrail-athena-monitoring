-- Kiểm thử tuần 4 trên Athena v3, us-east-1, AwsDataCatalog.
-- Chạy riêng từng câu trong Query editor. Các mốc thời gian dùng UTC.
-- Các Event ID cố định thuộc lần thực hành của nhóm ngày 17 và 30/12/2026.

-- Q18. Tìm tệp CloudTrail ghi nhận thao tác tạo nhóm thử nghiệm tuần 4.
SELECT
    eventid, eventtime, eventsource, eventname, awsregion,
    useridentity.type AS identity_type,
    json_extract_scalar(requestparameters, '$.groupName') AS group_name,
    json_extract_scalar(responseelements, '$.groupId') AS group_id,
    "$path" AS s3_object
FROM cloudtrail_db.cloudtrail_logs
WHERE eventsource = 'ec2.amazonaws.com'
  AND eventname = 'CreateSecurityGroup'
  AND awsregion = 'us-east-1'
  AND eventid = 'a3fb5571-a256-4abe-a664-c5f4489e731d';

-- Q19. Kiểm tra lại bản xuất Event History đã gắn nhãn của tuần 3.
SELECT
    COUNT(DISTINCT eventid) AS total_logins,
    COUNT(DISTINCT actor) AS total_actors,
    COUNT(DISTINCT ip_label) AS unique_ips,
    COUNT(DISTINCT CASE WHEN outcome = 'Success' THEN eventid END) AS successful_logins,
    COUNT(DISTINCT CASE WHEN outcome = 'Failure' THEN eventid END) AS failed_logins,
    MIN(eventtime) AS first_login_utc,
    MAX(eventtime) AS last_login_utc
FROM cloudtrail_db.login_history_w03;

-- Q20. Giới hạn ngày 17/12 để đối chiếu với Q11, Q12 và Q17 tuần 3.
WITH stats AS (
    SELECT
        COUNT(DISTINCT eventid) AS total_api_calls,
        COUNT(DISTINCT CASE WHEN errorcode IS NOT NULL THEN eventid END) AS total_api_errors,
        COUNT(DISTINCT CASE WHEN errorcode = 'AccessDenied' THEN eventid END) AS access_denied_errors,
        COUNT(DISTINCT errorcode) AS error_types
    FROM cloudtrail_db.cloudtrail_logs
    WHERE eventtype = 'AwsApiCall'
      AND awsregion = 'us-east-1'
      AND substr(eventtime, 1, 10) = '2026-12-17'
)
SELECT
    total_api_calls, total_api_errors, access_denied_errors, error_types,
    ROUND(100.0 * access_denied_errors / NULLIF(total_api_errors, 0), 2) AS access_denied_pct
FROM stats;

-- Q21. Tính lại hai khoảng thời gian từ bốn sự kiện của sự cố mô phỏng.
WITH events AS (
    SELECT eventid, eventname, from_iso8601_timestamp(eventtime) AS event_ts
    FROM cloudtrail_db.cloudtrail_logs
    WHERE eventsource = 'ec2.amazonaws.com'
      AND awsregion = 'us-east-1'
      AND errorcode IS NULL
      AND eventid IN (
          '2c163e20-b659-40a5-a942-09e73986302e',
          'c2b3cabe-a2ad-43d0-9db3-232f477d2da2',
          '0dc5038b-7c8d-4486-81fd-ca92e8451344',
          '8abef355-46ba-4e2c-8edd-186cef1beedc'
      )
), timeline AS (
    SELECT
        COUNT(DISTINCT eventid) AS total_events,
        MIN(CASE WHEN eventname = 'CreateSecurityGroup' THEN event_ts END) AS created_at,
        MIN(CASE WHEN eventname = 'AuthorizeSecurityGroupIngress' THEN event_ts END) AS authorized_at,
        MIN(CASE WHEN eventname = 'RevokeSecurityGroupIngress' THEN event_ts END) AS revoked_at,
        MIN(CASE WHEN eventname = 'DeleteSecurityGroup' THEN event_ts END) AS deleted_at
    FROM events
)
SELECT
    total_events, created_at, authorized_at, revoked_at, deleted_at,
    date_diff('second', authorized_at, revoked_at) AS rule_duration_seconds,
    date_diff('second', created_at, deleted_at) AS sg_duration_seconds
FROM timeline;

-- Q22. Đối chiếu sự kiện tạo và xóa cùng một Security Group ngày 30/12.
WITH sg_events AS (
    SELECT
        eventid, eventname, eventtime, awsregion,
        useridentity.type AS identity_type,
        COALESCE(
            json_extract_scalar(responseelements, '$.groupId'),
            json_extract_scalar(requestparameters, '$.groupId')
        ) AS group_id,
        errorcode,
        "$path" AS s3_object
    FROM cloudtrail_db.cloudtrail_logs
    WHERE eventsource = 'ec2.amazonaws.com'
      AND awsregion = 'us-east-1'
      AND eventid IN (
          'a3fb5571-a256-4abe-a664-c5f4489e731d',
          'e479f94b-0d26-4525-9f90-529d625a4252'
      )
)
SELECT
    eventtime, eventname, eventid, group_id, awsregion, identity_type,
    CASE WHEN errorcode IS NULL THEN 'SUCCESS' ELSE errorcode END AS result,
    s3_object
FROM sg_events
ORDER BY eventtime;
