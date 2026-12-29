select
    b.month_start,
    b.department_key,
    d.department_name,
    b.workflow,
    b.kpi_unit,

    count(*) as observation_count,

    round(avg(b.baseline_kpi), 2)
        as avg_baseline_kpi,

    round(avg(b.actual_kpi), 2)
        as avg_actual_kpi,

    round(
        sum(b.kpi_improvement) * 100.0
        / nullif(sum(b.baseline_kpi), 0),
        2
    ) as workflow_improvement_pct,

    'Independent synthetic observation'
        as measurement_type

from {{ ref('stg_business_outcomes') }} b

inner join {{ source('gold', 'dim_department') }} d
    on b.department_key = d.department_key

group by
    b.month_start,
    b.department_key,
    d.department_name,
    b.workflow,
    b.kpi_unit

having count(*) >= {{ var('minimum_cohort_size') }}
