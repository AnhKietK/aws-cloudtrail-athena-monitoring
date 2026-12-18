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
- Week 3: Security, integration and automation.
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

## 9. AI Usage

The team used ChatGPT for technical guidance, SQL drafting and execution, result checks, and documentation. The [Athena screenshots](evidence/week-02/athena-glue/) show the results obtained in AWS Academy Learner Lab.
