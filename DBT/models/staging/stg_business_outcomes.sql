select
    outcome_id,
    department_key,
    cast(date_trunc('month', measurement_date) as date)
        as month_start,
    workflow,
    baseline_kpi,
    actual_kpi,
    kpi_unit,
    kpi_improvement

from {{ source('gold', 'fact_business_outcomes') }}
