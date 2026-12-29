select
    b.month_start,
    b.tool_key,
    t.tool_name,
    b.currency,

    sum(b.assigned_licenses)
        as billed_licenses,

    sum(b.billing_amount)
        as total_ai_cost

from {{ ref('stg_billing') }} b

inner join {{ source('gold', 'dim_ai_tool') }} t
    on b.tool_key = t.tool_key

group by
    b.month_start,
    b.tool_key,
    t.tool_name,
    b.currency
