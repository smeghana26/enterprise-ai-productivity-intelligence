select
    p.month_start,
    p.tool_key,
    t.tool_name,

    count(*) as validated_feedback_count,

    count(distinct p.employee_key)
        as feedback_contributors,

    sum(p.baseline_minutes)
        as total_baseline_minutes,

    sum(p.actual_minutes)
        as total_actual_minutes,

    sum(p.minutes_saved)
        as total_minutes_saved,

    round(
        sum(p.minutes_saved) / 60.0,
        2
    ) as estimated_hours_saved,

    round(
        sum(p.minutes_saved) * 100.0
        / nullif(sum(p.baseline_minutes), 0),
        2
    ) as productivity_improvement_pct,

    sum(p.modeled_productivity_value)
        as modeled_productivity_value

from {{ ref('stg_productivity') }} p

inner join {{ source('gold', 'dim_ai_tool') }} t
    on p.tool_key = t.tool_key

group by
    p.month_start,
    p.tool_key,
    t.tool_name

having count(distinct p.employee_key)
    >= {{ var('minimum_cohort_size') }}
