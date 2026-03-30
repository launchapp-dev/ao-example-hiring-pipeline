# Maya Rodriguez — Senior Backend Engineer

**Email:** maya.rodriguez@email.com
**LinkedIn:** linkedin.com/in/mayarodriguez
**GitHub:** github.com/mayarodriguez
**Location:** San Francisco, CA

---

## Summary

Backend engineer with 7 years of experience building distributed data systems. Led the architecture of a real-time event processing platform at a Series B fintech company, scaling from 10M to 800M events per day. Strong Go and Python background. Passionate about reliability engineering and mentoring.

---

## Experience

### Payflo (Series B, $45M raised) — San Francisco, CA
**Staff Engineer, Platform** | Jan 2022 – Present

- Architected and led the rewrite of the core transaction event pipeline from a monolithic Rails service to a distributed Go microservices system; reduced p99 latency from 2.1s to 87ms
- Scaled the ingestion layer from 10M to 800M events/day by introducing Kafka-based fan-out and implementing backpressure mechanisms
- Led a 3-person subteam of engineers; established architecture review process that reduced production incidents by 40%
- Designed and built the real-time fraud detection data feed, integrating with 3 external ML model serving endpoints
- Drove adoption of Apache Flink for stream processing use cases, training the team and writing internal documentation
- On-call lead for Platform services; reduced mean time to recovery from 47 minutes to 12 minutes over 18 months

**Senior Backend Engineer, Data Platform** | Mar 2020 – Jan 2022

- Built the feature store integration layer connecting transaction data to the ML feature pipeline
- Implemented CDC (Change Data Capture) using Debezium + Kafka for real-time PostgreSQL replication
- Improved test coverage for core platform services from 40% to 88% over 6 months

### Stripe — San Francisco, CA
**Software Engineer, Billing Infrastructure** | Jul 2018 – Feb 2020

- Contributed to billing service handling $50B+ in annual transaction volume
- Built internal tooling for subscription lifecycle management used by 200+ internal teams
- Participated in weekly on-call rotation; authored 12 post-mortems

---

## Technical Skills

**Languages:** Go (expert), Python (proficient), SQL (proficient), Rust (learning)
**Databases:** PostgreSQL, Redis, ClickHouse, BigQuery
**Streaming:** Apache Kafka, Apache Flink, Kinesis
**Infrastructure:** AWS (EKS, RDS, MSK, Lambda), Kubernetes, Terraform, Datadog
**Other:** gRPC, Protocol Buffers, OpenTelemetry

---

## Education

**B.S. Computer Science** — UC Davis, 2018

---

## Open Source

- Maintainer of `go-backpressure` — Go library for adaptive rate limiting (1.2k GitHub stars)
- Contributed to Apache Flink connector for PostgreSQL CDC (merged upstream)

---

## Notable Projects

- **Real-time Risk Score Streaming** — designed architecture for streaming ML risk scores to 50M+ active accounts with < 200ms end-to-end latency
- **Multi-region Replication** — led design and execution of active-passive multi-region setup for core platform services, achieving 99.99% uptime SLA
