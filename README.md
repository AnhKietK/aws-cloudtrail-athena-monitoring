# Monitoring Account Activity with CloudTrail and Athena

## 1. Project Information

- Course: Cloud Computing
- Semester: HK1 2026–2027
- Group: Security & Compliance
- Instructor: Huỳnh Xuân Phụng
- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

## 2. Project Objective

The objective is to build an AWS account activity monitoring system using CloudTrail, S3, Athena and AWS Glue to collect and analyze activity logs for security investigations.

## 3. Architecture

![Architecture Diagram](architecture/architecture-v1.png)

## 4. AWS Services

- AWS CloudTrail: Record AWS account activities.
- Amazon S3: Store activity logs and query results.
- Amazon Athena: Analyze activity logs using SQL.
- AWS Glue Data Catalog: Manage database and table metadata.

## 5. Environment

- AWS Academy Learner Lab
- Region: us-east-1
- Existing lab IAM permissions
- CloudWatch Logs integration disabled

## 6. Weekly Plan

- Week 1: Research, architecture design and foundation setup.
- Week 2: Core implementation and investigative queries.
- Week 3: Analyze API calls and sign-ins, investigate errors and design alerts.
- Week 4: Testing, cost optimization, cleanup and final report.

## 7. Resource Tagging

- Project: CloudTrailAthena
- Owner: 24110264, 24110318

## 8. Implementation and results

### Week 1 — AWS environment and architecture

The team created separate S3 buckets for CloudTrail logs and Athena results, verified both `CreateBucket` events in CloudTrail Event history, and ran a test query in `cloudtrail_db`.

[Implementation](docs/week-01/week-01-implementation.md) · [Worklog](worklogs/week-01.md) · [Evidence](evidence/week-01/) · [Week 1 report](docs/week-01/Week1Report.docx)

### Week 2 — CloudTrail monitoring with Athena

CloudTrail recorded read and write management events and delivered the logs to S3 with log file validation enabled. The team checked the digest file, created the `cloudtrail_db.cloudtrail_logs` table in the Glue Data Catalog, and ran 10 Athena queries against the logs in `us-east-1`.

| Queries | Investigation | Result |
| --- | --- | --- |
| Q01–Q03 | Console sign-ins and failures by IP | No `ConsoleLogin` events appeared in the logs scanned. |
| Q04–Q06 | Resource deletion | One security group was deleted. No `DeleteBucket` events appeared. |
| Q07–Q10 | Security group changes | The group was created, an inbound rule was added and revoked, and the group was deleted. Q04 and Q10 identified the same deletion. |

The TCP 8080 rule allowed traffic from `10.0.0.1/32` for 3 minutes and 24 seconds. A separate [event ID check](evidence/week-02/athena-glue/05-event-match.png) traced the group creation event to the original log file on S3.

- [CloudTrail and S3 setup](docs/week-02/week-02-implementation.md) and [Glue and Athena setup](docs/week-02/week-02-athena-glue.md)
- [Table definition](sql/create-cloudtrail-table.sql), [10 investigation queries](sql/week-02-investigation.sql) and [query results](docs/week-02/week-02-query-results.md)
- [Team responsibilities](docs/week-02/week-02-task-assignment.md), [worklog](worklogs/week-02.md), [35 screenshots](evidence/week-02/) and [Week 2 report](docs/week-02/Week2Report.docx)

### Week 3 — API activity, sign-ins and alert design

The team analyzed 565 API calls from the trail on 17 December. The voclabs session accounted for 533 calls and all 213 calls with an error code. AccessDenied accounted for 194 of those errors. The three hourly groups cover unequal time spans.

The trail sample contained no ConsoleLogin events. A separate table built from CloudTrail Event history showed four successful sign-ins across three IP labels. Two addresses appeared for the first time after the initial observation day. The data does not establish an account compromise.

- [Implementation](docs/week-03/week-03-implementation.md), [results and evidence index](docs/week-03/week-03-query-results.md), [summary CSV](docs/week-03/monitoring-summary.csv) and [consistency checks](scripts/week03_summary.py)
- [Q11–Q14](sql/week-03-monitoring.sql), [supplementary login table and Q14b–Q16b](sql/week-03-login-history.sql) and [Q17](sql/week-03-q17-api-errors.sql)
- [Simulated incident report](docs/week-03/simulated-incident-report.md), [proposed alerts](docs/week-03/alerting-design.md), [diagram](architecture/week-03-monitoring.png) and [editable source](architecture/week-03-monitoring.drawio)
- [17 screenshots and 9 Athena exports](evidence/week-03/), [worklog](worklogs/week-03.md) and [Week 3 report](docs/week-03/Week3Report.docx)

CloudWatch Logs integration for the trail remained disabled. The EventBridge, Lambda, CloudWatch and SNS alert path is a design proposal only.

## 9. AI Usage

The team used ChatGPT for technical guidance, SQL drafting and execution. The [Athena screenshots](evidence/week-02/athena-glue/) show the results obtained in AWS Academy Learner Lab.

For week 3, ChatGPT and OpenAI Codex assisted with SQL execution, data preparation, verification, the diagram. See the [week 3 implementation notes](docs/week-03/week-03-implementation.md#6-phân-công-và-công-cụ-hỗ-trợ).
