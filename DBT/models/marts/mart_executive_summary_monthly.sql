with months as (

    select distinct month_start
    from {{ source('gold', 'dim_date') }}

),

population as (

    select
        count(distinct employee_key)
            as eligible_employees

    from {{ ref('stg_employees') }}

    where employment_status = 'active'

),

usage_metrics as (

    select
        u.month_start,

        count(
            distinct case
                when e.employment_status = 'active'
                then u.employee_key
            end
        ) as active_ai_users,

        sum(u.event_count) as total_events,

        sum(u.success_count) as successful_events

    from {{ ref('stg_ai_usage') }} u

    inner join {{ ref('stg_employees') }} e
        on u.employee_key = e.employee_key

    group by u.month_start

),

monthly_licenses as (

    select
        m.month_start,
        l.license_key,
        l.monthly_license_cost

    from months m

    cross join {{ ref('stg_licenses') }} l

    where l.license_status = 'active'
    and l.assigned_date <= last_day(m.month_start)

),

used_licenses as (

    select distinct
        month_start,
        license_key

    from {{ ref('stg_ai_usage') }}

),

license_metrics as (

    select
        l.month_start,

        count(*) as assigned_licenses,

        count(u.license_key) as used_licenses,

        count(*) - count(u.license_key)
            as unused_licenses,

        sum(
            case
                when u.license_key is null
                then l.monthly_license_cost
                else 0
            end
        ) as unused_license_cost

    from monthly_licenses l

    left join used_licenses u
        on l.month_start = u.month_start
        and l.license_key = u.license_key

    group by l.month_start

),

cost_metrics as (

    select
        month_start,
        sum(total_ai_cost) as total_ai_cost

    from {{ ref('mart_ai_cost_monthly') }}

    where currency = 'USD'

    group by month_start

),

productivity_metrics as (

    select
        month_start,

        count(*) as validated_feedback_count,

        count(distinct employee_key)
            as feedback_contributors,

        sum(minutes_saved)
            as total_minutes_saved,

        sum(baseline_minutes)
            as total_baseline_minutes,

        sum(modeled_productivity_value)
            as modeled_productivity_value

    from {{ ref('stg_productivity') }}

    group by month_start

    having count(distinct employee_key)
        >= {{ var('minimum_cohort_size') }}

)

select
    m.month_start,

    pop.eligible_employees,

    coalesce(u.active_ai_users, 0)
        as active_ai_users,

    round(
        coalesce(u.active_ai_users, 0) * 100.0
        / nullif(pop.eligible_employees, 0),
        2
    ) as adoption_rate_pct,

    coalesce(u.total_events, 0)
        as total_events,

    round(
        u.successful_events * 100.0
        / nullif(u.total_events, 0),
        2
    ) as success_rate_pct,

    l.assigned_licenses,
    l.used_licenses,
    l.unused_licenses,

    round(
        l.used_licenses * 100.0
        / nullif(l.assigned_licenses, 0),
        2
    ) as license_utilization_pct,

    l.unused_license_cost,

    c.total_ai_cost,

    p.validated_feedback_count,

    round(
        p.total_minutes_saved / 60.0,
        2
    ) as estimated_hours_saved,

    round(
        p.total_minutes_saved * 100.0
        / nullif(p.total_baseline_minutes, 0),
        2
    ) as productivity_improvement_pct,

    p.modeled_productivity_value,

    round(
        (
            p.modeled_productivity_value
            - c.total_ai_cost
        ) * 100.0
        / nullif(c.total_ai_cost, 0),
        2
    ) as modeled_roi_pct,

    case
        when p.month_start is null
            then 'INSUFFICIENT_PUBLISHABLE_EVIDENCE'
        else 'PARTIAL_EVIDENCE'
    end as evidence_status

from months m

cross join population pop

left join usage_metrics u
    on m.month_start = u.month_start

left join license_metrics l
    on m.month_start = l.month_start

left join cost_metrics c
    on m.month_start = c.month_start

left join productivity_metrics p
    on m.month_start = p.month_start

where pop.eligible_employees
    >= {{ var('minimum_cohort_size') }}

and coalesce(u.active_ai_users, 0)
    >= {{ var('minimum_cohort_size') }}
