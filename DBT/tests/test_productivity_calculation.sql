select *

from {{ ref('stg_productivity') }}

where minutes_saved
    <> baseline_minutes - actual_minutes

   or baseline_minutes <= 0

   or actual_minutes <= 0

   or modeled_productivity_value is null

   or is_validated <> true
