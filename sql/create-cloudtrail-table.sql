-- Athena, AwsDataCatalog. Đối chiếu LOCATION với nhánh CloudTrail/us-east-1/ trên S3 trước khi chạy.
-- Nếu bảng đã tồn tại, kiểm tra SHOW CREATE TABLE trước khi dùng lại.
CREATE EXTERNAL TABLE IF NOT EXISTS cloudtrail_db.cloudtrail_logs (
    eventversion STRING,
    useridentity STRUCT<
        type:STRING,
        principalid:STRING,
        arn:STRING,
        accountid:STRING,
        invokedby:STRING,
        username:STRING,
        sessioncontext:STRUCT<
            sessionissuer:STRUCT<type:STRING,arn:STRING,username:STRING>,
            attributes:STRUCT<mfaauthenticated:STRING,creationdate:STRING>
        >
    >,
    eventtime STRING,
    eventsource STRING,
    eventname STRING,
    awsregion STRING,
    sourceipaddress STRING,
    useragent STRING,
    errorcode STRING,
    errormessage STRING,
    requestparameters STRING,
    responseelements STRING,
    additionaleventdata STRING,
    requestid STRING,
    eventid STRING,
    resources ARRAY<STRUCT<arn:STRING,accountid:STRING,type:STRING>>,
    eventtype STRING,
    readonly STRING,
    recipientaccountid STRING,
    eventcategory STRING
)
ROW FORMAT SERDE 'org.apache.hive.hcatalog.data.JsonSerDe'
STORED AS INPUTFORMAT 'com.amazon.emr.cloudtrail.CloudTrailInputFormat'
OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION 's3://ct-logs-24110264-24110318/AWSLogs/325403416451/CloudTrail/us-east-1/';
