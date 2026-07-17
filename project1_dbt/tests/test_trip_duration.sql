select *
from {{ ref('transform') }} 
where trip_duration_minutes <= 0