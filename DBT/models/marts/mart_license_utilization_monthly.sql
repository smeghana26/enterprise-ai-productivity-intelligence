with months as (

    select distinct month_start
    from {{ source('gold', 'dim_date') }}

),

monthly_licenses as (

    select
        m.month_start,
        l.license_key,
        l.employee_key,
        l.tool_key,
        l.monthly_license_cost

    from months m

    cross join {{ ref('stg_licenses') }} l

    where l.license_status = 'active'

    and l.assigned_date <= last_day(m.month_start)

),

monthly_usage as (

    select distinct
        month_start,
        license_key

    from {{ ref('stg_ai_usage') }}

)

select
    l.month_start,
    l.tool_key,
    t.tool_name,

    count(*) as assigned_licenses,

    count(u.license_key) as used_licenses,

    count(*) - count(u.license_key)
        as unused_licenses,

    round(
        count(u.license_key) * 100.0
        / nullif(count(*), 0),
        2
    ) as utilization_rate_pct,

    sum(l.monthly_license_cost)
        as assigned_license_cost,

    sum(
        case
            when u.license_key is null
            then l.monthly_license_cost
            else 0
        end
    ) as unused_license_cost

from monthly_licenses l

left join monthly_usage u
    on l.month_start = u.month_start
    and l.license_key = u.license_key

inner join {{ source('gold', 'dim_ai_tool') }} t
    on l.tool_key = t.tool_key

group by
    l.month_start,
    l.tool_key,
    t.tool_name

having count(distinct l.employee_key)
    >= {{ var('minimum_cohort_size') }}

and count(
    distinct case
        when u.license_key is not null
        then l.employee_key
    end
) >= {{ var('minimum_cohort_size') }}
