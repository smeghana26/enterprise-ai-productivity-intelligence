select *

from {{ ref('mart_ai_adoption_monthly') }}

where adoption_rate_pct < 0

   or adoption_rate_pct > 100

   or active_ai_users > eligible_employees

   or adoption_rate_pct is null
