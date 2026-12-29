select *

from {{ ref('stg_ai_usage') }}

where event_count <> success_count + failure_count

   or event_count <> 1

   or duration_seconds <= 0

   or duration_seconds is null
