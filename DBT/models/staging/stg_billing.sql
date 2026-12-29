select
    invoice_id,
    cast(billing_month as date) as month_start,
    department_key,
    tool_key,
    assigned_licenses,
    billing_amount,
    currency,
    payment_status

from {{ source('gold', 'fact_ai_billing') }}
