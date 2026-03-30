# Yuki Tanaka — Senior Software Engineer

**Email:** yuki.tanaka@email.com
**GitHub:** github.com/yukitanaka
**Location:** Seattle, WA (Open to remote or relocation to SF)

---

## Summary

7 years of backend engineering with deep specialization in real-time data systems and ML infrastructure. Built event streaming systems at Amazon and then led the data platform engineering team at a Series C AI startup. Strong Go and Python background with hands-on Kafka and Flink production experience.

---

## Experience

### Cohere — Remote (Previously Seattle, WA)
**Senior Staff Engineer, Data Platform** | Mar 2022 – Present

- Built and own the training data ingestion pipeline: 300GB+ of text data processed daily from 40+ source feeds
- Designed the feature engineering platform used by 8 ML researchers to prepare training datasets
- Led the migration from a batch-only processing model to hybrid batch+streaming, reducing feature freshness lag from 24h to < 5 minutes
- Architected the evaluation data pipeline that runs 10M+ benchmark inferences per week
- Hired and mentored 3 engineers on the data platform team
- Represented data platform in cross-functional architecture reviews with leadership

### Amazon — Seattle, WA
**Software Development Engineer II, Kinesis** | Jul 2019 – Mar 2022

- Core contributor to Amazon Kinesis Data Streams client libraries (Java + Python SDK)
- Built auto-scaling trigger system for Kinesis shards, used by 5,000+ AWS customers
- Designed and implemented a cross-region replication feature for Kinesis Streams
- On-call for Kinesis Data Streams service (1.5 trillion records processed per day)
- Mentored 2 SDEs on the team

### Amazon — Seattle, WA
**Software Development Engineer I** | Aug 2017 – Jul 2019

- Built internal tooling for the Kinesis team's deployment and testing pipeline
- Fixed critical bug in Kinesis checkpointing library affecting customer data recovery (P0 incident)

---

## Technical Skills

**Languages:** Go (expert), Python (expert), Java (proficient), SQL (proficient)
**Databases:** DynamoDB, PostgreSQL, Redis, ClickHouse
**Streaming:** Apache Kafka (deep), Apache Flink (deep), Amazon Kinesis (deep), Spark Streaming
**Infrastructure:** AWS (expert — EKS, MSK, EMR, Kinesis, SageMaker), Kubernetes, Terraform
**ML Adjacent:** Feature stores (Feast), Airflow, MLflow

---

## Education

**M.S. Computer Science** — University of Washington, 2017
**B.S. Information Science** — Keio University, Japan, 2015

---

## Open Source

- Contributor to Apache Flink (8 merged PRs — connector improvements and bug fixes)
- Author of `kinesis-go-client` — unofficial Go SDK for Kinesis with enhanced retry logic (340 GitHub stars)

---

## Talks & Writing

- "Hybrid Batch+Streaming for ML Feature Freshness" — QCon San Francisco 2024 (talk)
- "Lessons from Running Kinesis at AWS Scale" — AWS re:Invent 2021 (lightning talk)
- Blog: 4 technical posts on real-time ML infrastructure (medium.com/@yukitanaka)
