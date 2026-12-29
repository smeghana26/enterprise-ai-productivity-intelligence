select
    event_id,
    employee_key,
    license_key,
    department_key,
    tool_key,
    date_key,
    event_date,
    event_time,
    cast(date_trunc('month', event_date) as date)
        as month_start,
    lower(trim(status)) as status,
    action,
    duration_seconds,
    event_count,
    success_count,
    failure_count

from {{ source('gold', 'fact_ai_usage') }}
