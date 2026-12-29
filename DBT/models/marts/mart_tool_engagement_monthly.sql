select
    u.month_start,
    u.tool_key,
    t.tool_name,

    count(distinct u.employee_key)
        as active_users,

    count(distinct u.license_key)
        as used_licenses,

    sum(u.event_count)
        as total_events,

    sum(u.success_count)
        as successful_events,

    sum(u.failure_count)
        as failed_events,

    round(
        sum(u.success_count) * 100.0
        / nullif(sum(u.event_count), 0),
        2
    ) as success_rate_pct,

    round(
        avg(u.duration_seconds),
        2
    ) as avg_duration_seconds,

    round(
        sum(u.event_count) * 1.0
        / nullif(count(distinct u.employee_key), 0),
        2
    ) as events_per_active_user

from {{ ref('stg_ai_usage') }} u

inner join {{ source('gold', 'dim_ai_tool') }} t
    on u.tool_key = t.tool_key

group by
    u.month_start,
    u.tool_key,
    t.tool_name

having count(distinct u.employee_key)
    >= {{ var('minimum_cohort_size') }}
