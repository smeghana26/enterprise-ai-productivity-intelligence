# Enterprise AI Productivity Intelligence

## dbt Transformation Layer

This project transforms validated Databricks Gold
tables into reusable business metric marts.

## Architecture

Gold Delta Tables
  -> dbt Staging Views
  -> dbt Business Marts
  -> Dashboards / Genie / FastAPI / MCP

## Business Metrics

- AI adoption
- Tool engagement
- License utilization
- AI expenditure
- Unused license cost
- Estimated hours saved
- Modeled productivity value
- Partial-evidence modeled ROI
- Workflow improvement

## Metric Definitions

Adoption:
Active eligible employees with recorded usage divided
by the eligible active employee population.

License utilization:
Assigned licenses with at least one recorded event
during the month divided by assigned licenses.

Productivity:
Baseline minutes minus actual minutes for validated
synthetic feedback. Negative savings are retained.

Modeled ROI:
Sampled validated productivity value minus total
subscription cost, divided by subscription cost.

## Assumptions

Employee and license attributes are static snapshots.
All assigned licenses remain active throughout 2026.
Usage includes successful and failed events.
Monthly distinct-user counts are not additive over time.
All financial values are synthetic and denominated in USD.

## Privacy

Employee-level staging models must remain restricted.
Selected aggregate marts apply minimum cohort thresholds.
Thresholds alone do not guarantee anonymity.
Unity Catalog permissions are required before publication.

## Execution

Install the dbt-databricks adapter in a compatible
Python environment.

Configure DATABRICKS_HOST, DATABRICKS_HTTP_PATH
and DATABRICKS_TOKEN as environment variables.

Run:

    dbt debug --profiles-dir profiles
    dbt build --profiles-dir profiles
    dbt docs generate --profiles-dir profiles

Do not commit credentials to GitHub.
