select
    'adoption' as model_name,
    month_start,
    cast(department_key as string) as group_key,
    count(*) as row_count

from {{ ref('mart_ai_adoption_monthly') }}

group by month_start, department_key

having count(*) > 1

union all

select
    'engagement',
    month_start,
    cast(tool_key as string),
    count(*)

from {{ ref('mart_tool_engagement_monthly') }}

group by month_start, tool_key

having count(*) > 1

union all

select
    'license_utilization',
    month_start,
    cast(tool_key as string),
    count(*)

from {{ ref('mart_license_utilization_monthly') }}

group by month_start, tool_key

having count(*) > 1

union all

select
    'productivity',
    month_start,
    cast(tool_key as string),
    count(*)

from {{ ref('mart_productivity_monthly') }}

group by month_start, tool_key

having count(*) > 1
