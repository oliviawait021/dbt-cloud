select
    customer_segment,
    ad_strategy,
    product_category,
    count_if(event_type = 'email_opened')                                           as emails_opened,
    count_if(event_type = 'email_clicked')                                          as emails_clicked,
    count_if(event_type = 'add_to_cart')                                            as add_to_carts,
    count_if(event_type = 'conversion')                                             as conversions,
    count_if(event_type = 'email_clicked') / count_if(event_type = 'email_opened')  as click_through_rate,
    count_if(event_type = 'add_to_cart') / count_if(event_type = 'email_clicked')   as add_to_cart_rate,
    count_if(event_type = 'conversion') / count_if(event_type = 'add_to_cart')      as cart_conversion_rate
from dbt_dev.stg_ecom__email_campaigns
where customer_segment = 'repeat_customers' AND ad_strategy = 'retargeting' AND product_category = 'Accessories'
group by customer_segment, ad_strategy, product_category
order by customer_segment, ad_strategy, product_category
