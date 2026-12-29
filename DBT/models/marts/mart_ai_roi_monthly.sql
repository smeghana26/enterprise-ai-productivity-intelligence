select
    c.month_start,
    c.tool_key,
    c.tool_name,
    c.currency,

    c.total_ai_cost,

    p.validated_feedback_count,

    p.estimated_hours_saved,

    p.modeled_productivity_value,

    p.modeled_productivity_value
        - c.total_ai_cost
        as modeled_net_value,

    round(
        (
            p.modeled_productivity_value
            - c.total_ai_cost
        ) * 100.0
        / nullif(c.total_ai_cost, 0),
        2
    ) as modeled_roi_pct,

    case
        when p.tool_key is null
            then 'INSUFFICIENT_PUBLISHABLE_EVIDENCE'
        else 'PARTIAL_EVIDENCE'
    end as evidence_status,

    'Synthetic modeled estimate'
        as measurement_type

from {{ ref('mart_ai_cost_monthly') }} c

left join {{ ref('mart_productivity_monthly') }} p
    on c.month_start = p.month_start
    and c.tool_key = p.tool_key

where c.currency = 'USD'
