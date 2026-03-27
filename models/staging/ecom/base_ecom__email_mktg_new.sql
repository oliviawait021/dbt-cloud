with source as (

    select * from {{ source('new_mktg', 'email_mktg_raw') }}

),

parsed as (

    select
        raw:EventID::string                                          as event_id,
        raw:customer_id::integer                                     as customer_id,
        raw:orderId::integer                                         as order_id,
        lower(replace(raw:eventType::string, ' ', '_'))              as event_type,
        to_timestamp(raw:eventDate::string, 'DD-Mon-YYYY HH12.MI AM') as event_date,
        split_part(raw:campaign_id::string, ' ~ ', 1)                as customer_segment,
        split_part(raw:campaign_id::string, ' ~ ', 2)                as product_category,
        split_part(raw:campaign_id::string, ' ~ ', 3)                as ad_strategy
    from source

)

select * from parsed

