with

old_campaigns as (

    select
        event_id,
        campaign_id,
        event_date,
        event_type,
        customer_id,
        order_id,
        product_id,
        null as customer_segment_new,
        null as product_category_new,
        null as ad_strategy_new
    from {{ ref('base_ecom__email_campaigns') }}

),

new_campaigns as (

    select
        event_id,
        null as campaign_id,
        event_date,
        event_type,
        customer_id,
        order_id,
        null as product_id,
        customer_segment as customer_segment_new,
        product_category as product_category_new,
        ad_strategy as ad_strategy_new
    from {{ ref('base_ecom__email_mktg_new') }}

),

combined as (

    select * from old_campaigns
    union all
    select * from new_campaigns

),

deduped as (

    select *
    from combined
    QUALIFY ROW_NUMBER() OVER (PARTITION BY event_id ORDER BY event_date) = 1

),

single_conversion as (

    select *
    from deduped
    where event_type != 'conversion'

    union all

    select *
    from deduped
    where event_type = 'conversion'
    QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY event_date) = 1

),

final as (

    select
        event_id,
        campaign_id,
        coalesce(
            nullif(trim(split_part(campaign_id, '~', 1)), ''),
            customer_segment_new
        ) as customer_segment,
        coalesce(
            nullif(trim(split_part(campaign_id, '~', 2)), ''),
            product_category_new
        ) as product_category,
        coalesce(
            nullif(trim(split_part(campaign_id, '~', 3)), ''),
            ad_strategy_new
        ) as ad_strategy,
        event_date,
        event_type,
        customer_id,
        order_id,
        case
            when order_id is null then 0 else 1
        end as is_converted
    from single_conversion

)

select * from final