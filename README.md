# DataOps with dbt Cloud

A production-grade analytics engineering workflow built on [dbt Cloud](https://www.getdbt.com/product/dbt-cloud), demonstrating data testing, CI/CD for SQL pipelines, and warehouse quality guarantees — on top of the layered Snowflake warehouse from the [dbt Core project](https://github.com/oliviawait021/dbt).

## Overview

This project extends a multi-source data warehouse with the DataOps practices that make it trustworthy and maintainable at team scale: automated data quality tests, GitHub-integrated CI runs, and gold-layer analysis models that serve as the consumer-facing output of the pipeline.

## What Was Built

**Gold Layer Analysis Models**
- `analyses/campaign_sales_analysis.sql` — revenue attribution across email marketing campaigns
- `analyses/email_campaign_performance.sql` — open/click/conversion funnel by campaign cohort

**dbt Testing Framework**
- Built-in schema tests (`not_null`, `unique`, `accepted_values`, `relationships`) applied across all model layers
- Custom singular tests for business logic validation
- Test failures block downstream model runs — no silent data corruption

**dbt Cloud CI/CD**
- GitHub PR integration: dbt Cloud runs `dbt build` on every pull request against a slim CI environment
- Separate dev / prod environments with isolated Snowflake schemas
- Scheduled production jobs with email alerting on failure

**Mart Layer**
- `mart_customer_orders` — customer-level order aggregates joining AdventureWorks and e-commerce sources

## Tech Stack

- **dbt Cloud** — managed dbt runs, CI/CD, environments, job scheduling
- **Snowflake** — cloud data warehouse
- **GitHub Actions** — PR triggers for dbt Cloud CI jobs

## Project Structure

```
models/
├── staging/          # Source-aligned base models
├── intermediate/     # Cross-source business logic
└── marts/            # Analysis-ready output tables
analyses/             # Ad-hoc analytical SQL (campaign performance)
```

## Quick Start (local dbt Core equivalent)

```bash
uv sync
source .venv/bin/activate
dbt run --select staging    # build staging layer
dbt run                     # build all models
dbt test                    # run all data quality tests
```

