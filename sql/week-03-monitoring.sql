-- Athena engine 3. Truy vấn từng câu trên log gốc của trail ở us-east-1.
-- Phân tích đăng nhập từ Event history nằm trong week-03-login-history.sql.

-- Q11 | Kiểm tra phạm vi và số sự kiện. Chỉ một dòng kể cả khi bảng trống.
SELECT MIN(eventtime) AS first_event_utc, MAX(eventtime) AS last_event_utc,
       COUNT(DISTINCT awsregion) AS regions_observed,
       COUNT(DISTINCT eventid) AS total_events,
       COUNT(DISTINCT CASE WHEN eventtype = 'AwsApiCall' THEN eventid END) AS api_calls,
       COUNT(DISTINCT CASE WHEN eventsource = 'signin.amazonaws.com'
                           AND eventname = 'ConsoleLogin' THEN eventid END) AS console_logins,
       COUNT(DISTINCT CASE WHEN eventsource = 'signin.amazonaws.com'
                           AND eventname = 'ConsoleLogin'
                           AND json_extract_scalar(responseelements, '$.ConsoleLogin') = 'Failure'
                           THEN eventid END) AS failed_logins
FROM cloudtrail_db.cloudtrail_logs;

-- Q12 | Tần suất API theo danh tính và giờ UTC. Một ARN assumed-role có thể là một phiên.
WITH calls AS (
    SELECT substr(eventtime, 1, 13) AS hour_utc, useridentity.type AS identity_type,
           COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                    useridentity.invokedby, 'unknown') AS actor,
           eventid, errorcode
    FROM cloudtrail_db.cloudtrail_logs
    WHERE eventtype = 'AwsApiCall'
)
SELECT hour_utc, identity_type, actor, COUNT(DISTINCT eventid) AS api_calls,
       COUNT(DISTINCT CASE WHEN errorcode IS NOT NULL THEN eventid END) AS api_errors
FROM calls
GROUP BY hour_utc, identity_type, actor
ORDER BY hour_utc, api_calls DESC, actor;

-- Q13 | Dịch vụ và thao tác nào đóng góp nhiều nhất vào số lần gọi của mỗi danh tính?
SELECT COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                useridentity.invokedby, 'unknown') AS actor,
       eventsource, eventname, COUNT(DISTINCT eventid) AS api_calls
FROM cloudtrail_db.cloudtrail_logs
WHERE eventtype = 'AwsApiCall'
GROUP BY 1, 2, 3
ORDER BY actor, api_calls DESC, eventsource, eventname;

-- Q14 | Kết quả đăng nhập theo danh tính và IP. Giữ riêng kết quả không xác định.
WITH logins AS (
    SELECT COALESCE(useridentity.arn, useridentity.username, useridentity.principalid,
                    'unknown') AS actor, sourceipaddress, eventid, eventtime,
           json_extract_scalar(responseelements, '$.ConsoleLogin') AS outcome
    FROM cloudtrail_db.cloudtrail_logs
    WHERE eventsource = 'signin.amazonaws.com' AND eventname = 'ConsoleLogin'
)
SELECT actor, sourceipaddress, COUNT(DISTINCT eventid) AS attempts,
       COUNT(DISTINCT CASE WHEN outcome = 'Success' THEN eventid END) AS successes,
       COUNT(DISTINCT CASE WHEN outcome = 'Failure' THEN eventid END) AS failures,
       COUNT(DISTINCT CASE WHEN outcome IS NULL OR outcome NOT IN ('Success','Failure')
                           THEN eventid END) AS other_results,
       MIN(eventtime) AS first_seen_utc, MAX(eventtime) AS last_seen_utc
FROM logins
GROUP BY actor, sourceipaddress
ORDER BY failures DESC, attempts DESC, actor;
