select
    license_key,
    employee_key,
    department_key,
    tool_key,
    cast(assigned_date as date) as assigned_date,
    lower(trim(license_status)) as license_status,
    cast(monthly_license_cost as decimal(18,2))
        as monthly_license_cost

from {{ source('gold', 'dim_license') }}
