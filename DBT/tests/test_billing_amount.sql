select *

from {{ ref('stg_billing') }}

where billing_amount < 0

   or billing_amount is null

   or assigned_licenses < 0

   or assigned_licenses is null
