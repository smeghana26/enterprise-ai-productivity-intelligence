select
    feedback_id,
    event_id,
    employee_key,
    department_key,
    tool_key,
    cast(date_trunc('month', feedback_date) as date)
        as month_start,
    baseline_minutes,
    actual_minutes,
    minutes_saved,
    hours_saved,
    modeled_productivity_value,
    evidence_type,
    is_validated

from {{ source('gold', 'fact_productivity') }}

where is_validated = true
