select *
from {{ ref('stg_adventure_db__products') }}
where sell_end_date is not null