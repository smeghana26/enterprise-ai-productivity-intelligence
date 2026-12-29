select
    month_start,
    cast(tool_key as string) as group_key,
    feedback_contributors as cohort_size

from {{ ref('mart_productivity_monthly') }}

where feedback_contributors
    < {{ var('minimum_cohort_size') }}

union all

select
    month_start,
    cast(department_key as string) as group_key,
    active_ai_users as cohort_size

from {{ ref('mart_ai_adoption_monthly') }}

where active_ai_users
    < {{ var('minimum_cohort_size') }}
