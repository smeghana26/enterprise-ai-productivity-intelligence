# Enterprise AI Productivity Intelligence

A medium-scale, end-to-end data engineering portfolio project that turns **synthetic enterprise AI usage, licensing, billing and productivity data** into governed analytics for business decision-making.

Built with Databricks, PySpark, Delta Lake, Auto Loader, Unity Catalog and dbt Core. The project demonstrates ingestion, quality controls, dimensional modeling, analytics engineering and governance on a one-year dataset, without requiring production-scale compute.

![Enterprise AI Productivity Intelligence architecture](docs/architecture.png)

## Project results

| Metric | Verified result |
| --- | ---: |
| Source datasets | 8 |
| Bronze / Silver records per layer | 1,069,737 |
| AI usage events | 1,000,000 |
| Gold dimensions / facts | 5 / 4 |
| Gold records (dimensions + facts) | 1,070,102 |
| dbt models / data tests | 14 / 53 |
| dbt build result | 67 passed; 0 errors, warnings or skips |
| Approved business views | 8 |
| Reporting period | January–December 2026 |

All figures are from the project execution outputs reported during implementation. The input data is simulated, not extracted from a real employer or AI vendor.

## Business problem

Organizations need to understand whether AI investments are driving adoption, efficient license use, productivity improvements and measurable business outcomes. This project models a common analytical foundation for questions such as:

- Which departments and AI tools exhibit the highest adoption and engagement?
- How many licenses are assigned but unused, and what is their estimated cost?
- How much AI expenditure is recorded, and how does it vary across months?
- What time savings are supported by validated productivity feedback?
- How does modeled productivity value compare with AI spend?

## Architecture and implementation

| Stage | Technology / approach | Status |
| --- | --- | --- |
| Source generation | PySpark; eight synthetic datasets in a Unity Catalog Volume | Completed |
| Bronze | Auto Loader ingestion, schema handling, reconciliation, audit logging | Completed |
| Silver | PySpark / Delta MERGE, quality checks, quarantine, relationship validation | Completed |
| Gold | Dimensional model, fact tables, business KPIs, quality gate | Completed |
| Analytics | dbt Core on Databricks SQL; staging views, monthly marts and tests | Completed |
| Governance | Classification registry, approved views, policy design, audit checks | Completed foundation |
| Native governance | Tags and fixed column mask / row filter on an isolated demo table | Partial: not production-wide or identity-aware |
| Consumption | Draft Databricks AI/BI dashboards created via Genie | Partial: final validation/export deferred |
| Deployment / operations | Scheduled orchestration, CI/CD, operational alerting | Planned |
| Conversational analytics | Dedicated Genie space / data agent, optional API and MCP integration | Planned; not independently validated |
 
The data flows through the Unity Catalog catalog `ai_productivity`: `raw` → `bronze` → `silver` → `gold` → `analytics`. Approved consumption views live in `governance`; execution and quality evidence live in `audit`.

## Repository layout

This documentation package is designed to merge into the existing repository without modifying notebook or dbt source files.

```text
enterprise-ai-productivity-intelligence/
├── notebooks/                       # Existing exported Databricks notebooks
├── dbt/                             # Existing dbt project
│   ├── models/
│   │   ├── staging/
│   │   └── marts/
│   ├── tests/
│   ├── profiles/
│   ├── dbt_project.yml
│   └── requirements.txt
├── dashboards/                      # Reserved for dashboard exports
├── docs/
│   ├── architecture.png
│   ├── data_dictionary.md
│   ├── business_metrics.md
│   ├── governance_design.md
│   └── validation_results.md
├── .gitignore
└── README.md
```

The empty dashboard directory may not appear on GitHub until a file is committed. Actual notebook filenames are intentionally not assumed.

## Technology stack

- **Storage and governance:** Databricks Unity Catalog, Volumes, Delta Lake.
- **Data engineering:** Python, PySpark, Spark SQL, Auto Loader, Structured Streaming, Delta MERGE.
- **Analytics engineering:** dbt Core (reported version 1.12.8), dbt-databricks (1.13.2), Databricks SQL warehouse.
- **Consumption:** Databricks AI/BI dashboards and Genie-assisted exploration (draft).
- **Version control:** Git / GitHub repository packaging in progress.

## Data model

The Gold layer uses a dimensional model with five dimension tables and four fact tables:

| Dimensions | Facts |
| --- | --- |
| dim_date | fact_ai_usage |
| dim_department | fact_ai_billing |
| dim_employee | fact_productivity |
| dim_ai_tool | fact_business_outcomes |
| dim_license | |

dbt builds six staging views and eight monthly business marts for adoption, tool engagement, license utilization, expenditure, productivity, modeled ROI, business outcomes and executive summaries.

See the [data dictionary](docs/data_dictionary.md) for grains, relationships and record counts.

## Business insights from the synthetic dataset

| Indicator | Annual result |
| --- | ---: |
| Eligible employees / active AI users | 4,836 / 4,627 |
| AI adoption rate | 95.68% |
| AI event success rate | 96.02% |
| Assigned / used / unused licenses | 12,000 / 9,348 / 2,652 |
| License utilization | 77.90% |
| AI expenditure | $4,993,164 |
| Estimated unused license cost | $1,096,188 |
| Validated productivity feedback | 39,925 |
| Estimated hours saved | 13,376.93 |
| Measured time reduction | 28.14% |
| Modeled productivity value | $1,007,045.82 |
| Modeled ROI | -79.83% |

**Interpretation:** productivity value is based on 39,925 validated feedback records, equivalent to about 3.99% of the event count (not verified distinct-event coverage). The modeled ROI compares that partial evidence with annual expenditure; it is not a complete assessment of enterprise ROI, realized financial savings or causal AI impact. No extrapolation to all usage is implied. See [business metrics](docs/business_metrics.md).

## Data quality and governance

The pipeline reported full record reconciliation between Bronze and Silver, zero rescued usage records, zero quarantined Silver rows, and zero orphan violations across the 15 Silver relationship checks. All four composite consistency checks passed. Gold passed all nine table checks and all 19 relationship checks. The final dbt build passed all 67 model/test executions.

Governance includes eight approved views, classification and access-policy registries, minimum-cohort demonstrations and isolated native security checks. Actual multi-user RBAC and identity-aware security were not verified. The governance registries document the intended access model; they are not access grants.

- [Validation results](docs/validation_results.md)
- [Governance design](docs/governance_design.md)

## Reproduce the project

### Prerequisites

- A Databricks workspace with Unity Catalog, a SQL warehouse, sufficient compute and permissions to create the required catalog objects and write to Volumes.
- Python and a virtual environment on the local workstation for dbt.
- A valid Databricks authentication method with suitable scope and permissions; never commit a token.

### Execution sequence

1. Import the existing notebooks into a Databricks workspace and review configuration, runtime dependencies, permissions and cell order. Exported notebooks may contain iterative troubleshooting cells; do not blindly run all cells against an existing catalog.
2. Generate the synthetic source files in `/Volumes/ai_productivity/raw/source_data`.
3. Execute Bronze ingestion and confirm reconciliation before continuing.
4. Execute Silver transformation and its quality gate, then Gold dimensional modeling and its quality gate.
5. Run dbt locally from the existing `dbt/` directory. Configure the profile using environment variables, not literal credentials. The verified implementation used a local SQL warehouse connection and the `analytics` schema.
6. Execute the governance notebooks after analytics marts are available. Review grants, masks and filters carefully in the target workspace.
7. Optionally review the draft dashboards and add validated exports to `dashboards/`.

Example local dbt workflow (Windows PowerShell, from the repository's `dbt/` directory):

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

$env:DATABRICKS_HOST = "<workspace-host>"
$env:DATABRICKS_HTTP_PATH = "<warehouse-http-path>"
$secureToken = Read-Host "Databricks token" -AsSecureString
$env:DATABRICKS_TOKEN = [System.Net.NetworkCredential]::new("", $secureToken).Password

.\.venv\Scripts\dbt.exe debug --profiles-dir .\profiles
.\.venv\Scripts\dbt.exe build --profiles-dir .\profiles
.\.venv\Scripts\dbt.exe docs generate --profiles-dir .\profiles

Remove-Item Env:DATABRICKS_TOKEN -ErrorAction SilentlyContinue
```

The example uses placeholders and interactive entry. Adjust to the existing profile and workspace authentication policies. Prefer managed identity/service credentials for automated deployments. Run against a development environment; some notebook steps write or replace tables. The successful historical run does not guarantee the same randomly generated values or compatibility in every workspace.

## Next steps

- Finish dashboard validation and capture portable dashboard exports.
- Implement and test identity-aware masking, row filtering and actual multi-user access grants.
- Add automated orchestration with dependency gates, retry behavior and operational alerting.
- Add CI/CD, isolated development and deployment targets, and automated secret scanning.
- Test repeat runs, incremental arrivals, late data, schema changes and failure recovery explicitly.
- Evaluate a dedicated Genie space against business questions and expected SQL results. Consider optional API/MCP integration only after validation.
- Improve evidence coverage and model productivity economics, including uncertainty and cost allocation.

## Scope and limitations

This is a portfolio implementation using synthetic 2026 data, not a live production deployment or a real company's AI telemetry. Full operational reliability, multi-user enforcement, measured production performance and realized financial ROI are outside the verified scope. The documentation records the supplied execution results; it is not an independent rerun or source-code audit.
