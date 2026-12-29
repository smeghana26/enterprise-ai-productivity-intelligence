with months as (

    select distinct month_start
    from {{ source('gold', 'dim_date') }}

),

eligible_employees as (

    select
        employee_key,
        department_key

    from {{ ref('stg_employees') }}

    where employment_status = 'active'

),

department_population as (

    select
        department_key,
        count(distinct employee_key)
            as eligible_employees

    from eligible_employees

    group by department_key

),

monthly_population as (

    select
        m.month_start,
        p.department_key,
        p.eligible_employees

    from months m

    cross join department_population p

),

active_users as (

    select
        u.month_start,
        e.department_key,
        count(distinct u.employee_key)
            as active_ai_users

    from {{ ref('stg_ai_usage') }} u

    inner join eligible_employees e
        on u.employee_key = e.employee_key

    group by
        u.month_start,
        e.department_key

)

select
    p.month_start,
    p.department_key,
    d.department_name,
    p.eligible_employees,

    coalesce(a.active_ai_users, 0)
        as active_ai_users,

    round(
        coalesce(a.active_ai_users, 0) * 100.0
        / nullif(p.eligible_employees, 0),
        2
    ) as adoption_rate_pct

from monthly_population p

left join active_users a
    on p.month_start = a.month_start
    and p.department_key = a.department_key

inner join {{ source('gold', 'dim_department') }} d
    on p.department_key = d.department_key

where p.eligible_employees
    >= {{ var('minimum_cohort_size') }}

and coalesce(a.active_ai_users, 0)
    >= {{ var('minimum_cohort_size') }}
