-- Event History | ConsoleLogin | us-east-1 | 11-23/12/2026
-- Mỗi dòng là một sự kiện. ROLE-xx và IP-xx thay cho ARN và IP theo thứ tự xuất hiện.
-- Chạy từng câu riêng trong Athena. Giữ bảng này tách biệt với cloudtrail_logs.
CREATE EXTERNAL TABLE IF NOT EXISTS cloudtrail_db.login_history_w03 (
    eventid STRING, eventtime STRING, awsregion STRING,
    actor STRING, ip_label STRING, outcome STRING
)
ROW FORMAT SERDE 'org.apache.hive.hcatalog.data.JsonSerDe'
LOCATION 's3://ct-logs-24110264-24110318/week03-logins/';

-- Kiểm tra số lượng và đối chiếu eventID với Event history.
SELECT eventtime, eventid, awsregion, actor, ip_label, outcome
FROM cloudtrail_db.login_history_w03
ORDER BY eventtime;

-- Q14b | Kết quả đăng nhập theo danh tính và IP. Giữ riêng kết quả không xác định.
WITH logins AS (
    SELECT actor, ip_label, eventid, eventtime,
           outcome
    FROM cloudtrail_db.login_history_w03
)
SELECT actor, ip_label, COUNT(DISTINCT eventid) AS attempts,
       COUNT(DISTINCT CASE WHEN outcome = 'Success' THEN eventid END) AS successes,
       COUNT(DISTINCT CASE WHEN outcome = 'Failure' THEN eventid END) AS failures,
       COUNT(DISTINCT CASE WHEN outcome IS NULL OR outcome NOT IN ('Success','Failure')
                           THEN eventid END) AS other_results,
       MIN(eventtime) AS first_seen_utc, MAX(eventtime) AS last_seen_utc
FROM logins
GROUP BY actor, ip_label
ORDER BY failures DESC, attempts DESC, actor;

-- Q15b | Đếm lần thất bại theo IP trong các khoảng cố định 00–09, 10–19, ... mỗi giờ.
-- Ngưỡng minh họa do nhóm đề xuất. Có thể bỏ sót chuỗi nằm hai bên ranh giới khoảng.
WITH failures AS (
    SELECT ip_label, eventid, substr(eventtime, 1, 15) || '0:00Z' AS window_start_utc
    FROM cloudtrail_db.login_history_w03
    WHERE outcome = 'Failure'
      AND ip_label IS NOT NULL AND ip_label <> ''
)
SELECT ip_label, window_start_utc, COUNT(DISTINCT eventid) AS failed_logins,
       CASE WHEN COUNT(DISTINCT eventid) >= 5 THEN 'REVIEW' ELSE 'BELOW_THRESHOLD' END AS status
FROM failures
GROUP BY ip_label, window_start_utc
ORDER BY failed_logins DESC, window_start_utc;

-- Q16b | IP đăng nhập thành công lần đầu theo danh tính so với các ngày UTC trước đó.
-- Chỉ so sánh cùng định danh. Phiên đổi ARN có thể khiến lịch sử không đủ.
-- NO_HISTORY = chưa có ngày trước để so sánh. NEW_IP = cần kiểm tra, chưa kết luận xâm nhập.
WITH logins AS (
    SELECT actor,
           ip_label, substr(eventtime, 1, 10) AS day_utc, eventid
    FROM cloudtrail_db.login_history_w03
    WHERE outcome = 'Success'
      AND ip_label IS NOT NULL AND ip_label <> ''
), daily AS (
    SELECT actor, ip_label, day_utc, COUNT(DISTINCT eventid) AS successes
    FROM logins
    WHERE actor IS NOT NULL AND actor <> ''
    GROUP BY actor, ip_label, day_utc
), history AS (
    SELECT daily.*,
           MIN(day_utc) OVER (PARTITION BY actor) AS first_actor_day,
           MIN(day_utc) OVER (PARTITION BY actor, ip_label) AS first_ip_day
    FROM daily
)
SELECT day_utc, actor, ip_label, successes, first_actor_day, first_ip_day,
       CASE WHEN day_utc = first_actor_day THEN 'NO_HISTORY'
            WHEN day_utc = first_ip_day THEN 'NEW_IP'
            ELSE 'KNOWN_IP' END AS status
FROM history
ORDER BY day_utc DESC, actor, ip_label;
