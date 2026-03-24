-- Singular test: verify that no inventory records have negative quantities.
-- If this query returns any rows, the test fails.

select
    product_id,
    location_id,
    quantity
from {{ ref('stg_adventure_db__inventory') }}
where quantity < 0
