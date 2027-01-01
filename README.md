# Monitoring Account Activity with CloudTrail and Athena

## 1. Project Information

- Course: Cloud Computing
- Semester: HK1 2026–2027
- Group: Security & Compliance
- Instructor: Huỳnh Xuân Phụng
- Hoàng Anh Kiệt - 24110264
- Nguyễn Đặng Khánh Sơn - 24110318

[Watch the demo in Vietnamese](https://drive.google.com/file/d/1SjEGNf7MaZKL3toRZYfWwdITgwwBkDeM/view?usp=sharing) · [Video chapters and evidence](docs/week-04/demo-script.md)

## 2. Project Objective

The team used CloudTrail, S3, Athena and AWS Glue to investigate AWS account activity. The [week 4 walkthrough](docs/week-04/week-04-implementation.md) traces the creation and deletion of one EC2 security group from CloudTrail Event history to two log files on S3.

## 3. Architecture

![CloudTrail logs and a separate sign-in export on S3 feed Athena through two Glue table definitions. Athena writes results to a second S3 bucket.](architecture/architecture-final.png)

[Editable diagram](architecture/architecture-final.drawio) · [Initial design](architecture/architecture-v1.png) · [Proposed alerting workflow](docs/week-03/alerting-design.md)

The multi-Region trail stores management events in S3. The `cloudtrail_logs` table reads the `us-east-1` log prefix. The `login_history_w03` table reads a separate export of four console sign-ins from Event history, with labels replacing the original ARNs and IP addresses.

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
- Owner: `24110264-24110318`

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

### Week 4 — System testing and cost review

On 30 December 2026, the team created and deleted `ct-week04-e2e-test` in `us-east-1`. Athena returned the same group ID for both events. The creation record in Q22 also matched the event ID and S3 object path in Q18.

| Query | Check | Result |
| --- | --- | --- |
| [Q18](evidence/week-04/testing/q18-e2e.csv) | Trace the creation event | One record matched the [original CloudTrail JSON](evidence/week-04/testing/10-s3-raw-event.png). |
| [Q19](evidence/week-04/testing/q19-logins.csv) | Recheck the 11–23 December sign-in sample | 4 successful sign-ins, 1 actor and 3 IP labels. |
| [Q20](evidence/week-04/testing/q20-api-errors.csv) | Recount API errors on 17 December | 213 of 565 calls had errors. Of those errors, 194 were `AccessDenied` (91.08%). |
| [Q21](evidence/week-04/testing/q21-incident.csv) | Rebuild the 17 December incident timeline | The TCP 8080 rule lasted 204 seconds. That security group existed for 839 seconds. |
| [Q22](evidence/week-04/testing/q22-sg-lifecycle.csv) | Verify the 30 December security group lifecycle | Two successful events, one group ID and two distinct S3 log files. |

**Cost snapshot.** The 10–30 December Cost Explorer exports showed **USD 0.0036741874** for the entire Learner Lab account. Service-level values for 30 December were still blank at export time. The team recorded the demo. The cost figures above predate the final cleanup and cost review.

- [Implementation](docs/week-04/week-04-implementation.md) · [Q18–Q22 SQL](sql/week-04-testing.sql) · [System testing](docs/week-04/system-testing.md)
- [19 screenshots and 5 Athena exports](evidence/week-04/testing/) · [Cost analysis](docs/week-04/cost-analysis.md) · [Cost evidence](evidence/week-04/cost/)

## 9. AI Usage

The team used ChatGPT for technical guidance, SQL drafting and execution. The [Athena screenshots](evidence/week-02/athena-glue/) show the results obtained in AWS Academy Learner Lab.

In [week 3](docs/week-03/week-03-implementation.md#6-phân-công-và-công-cụ-hỗ-trợ), ChatGPT and OpenAI Codex assisted with SQL execution, data preparation, verification and diagramming.

In [week 4](docs/week-04/week-04-implementation.md#5-phân-công-và-công-cụ-hỗ-trợ), the team used ChatGPT and OpenAI Codex to draft SQL, calculate cost shares, draw the architecture and prepare documentation.
