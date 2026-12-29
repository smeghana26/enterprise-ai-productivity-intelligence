select *

from {{ ref('mart_license_utilization_monthly') }}

where assigned_licenses
    <> used_licenses + unused_licenses

   or utilization_rate_pct < 0

   or utilization_rate_pct > 100

   or unused_license_cost < 0

   or unused_license_cost > assigned_license_cost
