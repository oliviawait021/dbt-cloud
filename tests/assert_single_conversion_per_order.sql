select
    order_id,
    count(*) as conversion_count
from {{ ref('stg_ecom__email_campaigns') }}
where event_type = 'conversion'
    and order_id is not null
group by order_id
having count(*) > 1