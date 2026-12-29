# Data dictionary

## Catalog and data lineage

Catalog: `ai_productivity`. Source files reside in `/Volumes/ai_productivity/raw/source_data`. Source dataset names map to Bronze and Silver tables, with `billing_records` mapped to `billing` in those layers.

All data is synthetic; the generated reporting period is 2026-01-01 through 2026-12-31. This dictionary describes the implemented logical schema. Exact physical types, constraints and nullable flags should be inspected from the deployed tables (for example, using SQL `DESCRIBE TABLE`), rather than inferred from this document.

## Source, Bronze and Silver inventory

| Source folder | Bronze / Silver table name | Grain | Logical key | Verified rows per layer |
| --- | --- | --- | --- | ---: |
| departments | departments | Department | department_id | 12 |
| employees | employees | Employee | user_id | 5,000 |
| ai_tools | ai_tools | AI tool | tool_id | 5 |
| license_assignments | license_assignments | Assigned license | license_id | 12,000 |
| ai_usage_events | ai_usage_events | Individual usage event | event_id | 1,000,000 |
| billing_records | billing | Billing/invoice record | invoice_id | 720 |
| productivity_feedback | productivity_feedback | Feedback record | feedback_id | 50,000 |
| business_outcomes | business_outcomes | Business outcome observation | outcome_id | 2,000 |
| **Total** | | | | **1,069,737** |

Bronze preserves ingested source records and ingestion metadata. Silver applies type/quality rules, consistency checks and deduplication logic, then writes valid data and quarantines invalid data. In the verified run, all records were valid and no rows were quarantined.

## Gold model

### Dimensions

| Table | Rows | Grain / key | Main attributes |
| --- | ---: | --- | --- |
| dim_date | 365 | One calendar day; date_key | calendar_date, year, quarter, month, month_name, year_month, month_start, week_of_year, day_of_month, day_name, is_weekend |
| dim_department | 12 | One department; department_key | department_id, department_name, headcount |
| dim_employee | 5,000 | One employee; employee_key | user_id, department_id, region, employment_status |
| dim_ai_tool | 5 | One AI tool; tool_key | tool_id, tool_name, vendor, category, monthly_license_cost |
| dim_license | 12,000 | One license assignment; license_key | license_id, employee_key, user_id, department_key, tool_key, assigned_date, license_status, monthly_license_cost |
| **Total** | **17,382** | | |

### Facts

| Table | Rows | Grain / key | Relationship keys | Main measures / attributes |
| --- | ---: | --- | --- | --- |
| fact_ai_usage | 1,000,000 | One event; event_id | employee_key, license_key, department_key, tool_key, date_key | event_time, event_date, action, status, source_system, duration_seconds, event_count, success_count, failure_count |
| fact_ai_billing | 720 | One invoice record; invoice_id | date_key, department_key, tool_key | billing_month, assigned_licenses, subscription_cost, billing_amount, currency, payment_status |
| fact_productivity | 50,000 | One feedback record; feedback_id | event_id, employee_key, department_key, tool_key, date_key | feedback_date, task_type, baseline_minutes, actual_minutes, minutes_saved, hours_saved, productivity_improvement_pct, modeled_productivity_value, evidence_type, validation_status, is_validated |
| fact_business_outcomes | 2,000 | One outcome observation; outcome_id | department_key, date_key | measurement_date, workflow, baseline_kpi, actual_kpi, kpi_unit, kpi_improvement, kpi_improvement_pct, measurement_type |
| **Total** | **1,052,720** | | | |

**Gold total:** 1,070,102 rows across nine tables. Dimension and fact keys here are logical relationships, not a claim that the database enforces foreign-key constraints.

### Key field meanings

| Field or group | Meaning |
| --- | --- |
| *_id | Synthetic source/business identifiers; event_id also joins feedback to usage. |
| *_key | Analytical join keys in the Gold model. |
| date_key / month_start | Calendar day join key / first calendar date of reporting month. |
| duration_seconds | Event execution duration; observed range 5–304 seconds. |
| event_count / success_count / failure_count | Additive event-level counters; success and failure partition the verified usage records. |
| monthly_license_cost | Modeled monthly price of a license. |
| assigned_licenses | Billed assignment quantity at a billing record's grain; not additive across months as a distinct license count. |
| billing_amount / currency | Recorded synthetic billing amount and its currency; do not aggregate across currencies without conversion. |
| baseline_minutes / actual_minutes | Task time before AI and with AI according to feedback. |
| minutes_saved / hours_saved | Time difference and its hour equivalent. |
| is_validated / validation_status | Feedback evidence eligibility markers, not a claim of causal verification. |
| modeled_productivity_value | Estimated monetary value of time saved; not actual realized savings. |
| baseline_kpi / actual_kpi / kpi_unit | Outcome metric before and after, and its measurement unit; avoid summing incomparable units. |

## dbt analytics layer

Six staging views in `ai_productivity.analytics`:

| View | Gold source / purpose |
| --- | --- |
| stg_ai_usage | fact_ai_usage; event-level analytical fields and reporting month |
| stg_employees | dim_employee; employee attributes and eligibility context |
| stg_licenses | dim_license; license assignment and utilization context |
| stg_billing | fact_ai_billing; expense and billing context |
| stg_productivity | fact_productivity; only validated feedback |
| stg_business_outcomes | fact_business_outcomes; outcome measurements |

Eight monthly marts:

| Model | Logical reporting grain | Business use |
| --- | --- | --- |
| mart_ai_adoption_monthly | Month, department | Eligible employees and active users |
| mart_tool_engagement_monthly | Month, tool | Event volume and success |
| mart_license_utilization_monthly | Month, tool | Assigned, used and unused licenses |
| mart_ai_cost_monthly | Month, tool, currency | Expenditure |
| mart_productivity_monthly | Month, tool | Validated feedback, time saved, modeled value |
| mart_ai_roi_monthly | Month, tool (USD model) | Productivity value vs expenditure |
| mart_business_outcomes_monthly | Month, department, workflow, KPI unit | Observed outcome changes |
| mart_executive_summary_monthly | Month | Executive KPIs; 12 verified rows |

Approved governance views use the corresponding `v_approved_` prefix instead of `mart_` within the governance schema. The exact projections are maintained in the view definitions. Approved views are the intended consumer boundary.

## Join and aggregation safeguards

- Join event-level feedback using event_id; avoid duplicating event counts when multiple facts are combined.
- Aggregate each fact to the desired reporting grain before joining marts; billing, usage and feedback are not the same grain.
- Compute distinct active users and licenses over the requested time period; monthly distinct counts are not additive.
- Use a ratio of summed numerators and denominators when appropriate, not an unweighted mean of group-level rates.
- Use validated feedback only for evidence-based productivity KPIs. Do not infer that unobserved events have the same savings.
- Preserve units and currencies when aggregating business outcomes and expenses.
