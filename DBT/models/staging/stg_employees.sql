select
    employee_key,
    department_id as department_key,
    region,
    lower(trim(employment_status))
        as employment_status

from {{ source('gold', 'dim_employee') }}
