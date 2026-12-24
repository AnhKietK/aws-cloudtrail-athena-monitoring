-- Q17. Phân loại lỗi API theo mã và xác định thao tác gặp lỗi nhiều nhất.
-- Nếu đồng hạng, hiển thị một thao tác theo thứ tự tên dịch vụ và API.
WITH by_api AS (
    SELECT errorcode, eventsource, eventname,
           COUNT(DISTINCT eventid) AS api_errors
    FROM cloudtrail_db.cloudtrail_logs
    WHERE eventtype = 'AwsApiCall' AND errorcode IS NOT NULL
    GROUP BY errorcode, eventsource, eventname
), ranked AS (
    SELECT by_api.*,
           SUM(api_errors) OVER (PARTITION BY errorcode) AS error_count,
           ROW_NUMBER() OVER (
               PARTITION BY errorcode
               ORDER BY api_errors DESC, eventsource, eventname
           ) AS rn
    FROM by_api
)
SELECT errorcode, error_count, eventsource AS top_service_for_api,
       eventname AS top_api, api_errors AS top_api_errors,
       SUM(error_count) OVER () AS total_errors
FROM ranked
WHERE rn = 1
ORDER BY error_count DESC, errorcode;
