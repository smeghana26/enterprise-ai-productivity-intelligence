select *

from {{ ref('mart_ai_roi_monthly') }}

where modeled_productivity_value is not null

and total_ai_cost > 0

and (

    modeled_roi_pct is null

    or abs(

        modeled_roi_pct

        - round(
            (
                modeled_productivity_value
                - total_ai_cost
            ) * 100.0
            / total_ai_cost,
            2
        )

    ) > 0.01

)
