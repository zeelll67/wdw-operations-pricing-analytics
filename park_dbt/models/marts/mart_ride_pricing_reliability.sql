with live_rides as (
    select
        ride_name,
        case feed_name
            when 'magic_kingdom_live' then 'Magic Kingdom'
            when 'epcot_live' then 'EPCOT'
            when 'hollywood_studios_live' then 'Hollywood Studios'
            when 'animal_kingdom_live' then 'Animal Kingdom'
            else park_label
        end as park_name,
        wait_minutes,
        ride_status,
        has_lightning_lane,
        lightning_lane_usd as live_lightning_lane_usd
    from {{ ref('stg_live_rides') }}
),

down_now as (
    select
        trim(park_name) as park_name,
        trim(ride_name) as ride_name,
        true as is_down_now
    from {{ ref('stg_down_rides') }}
),

prices as (
    select * from {{ ref('stg_lightning_lane_prices') }}
),

reliability as (
    select * from {{ ref('stg_reliability_90d') }}
),

ride_keys as (
    select park_name, ride_name from live_rides
    union
    select park_name, ride_name from prices
    union
    select park_name, ride_name from reliability
)

select
    k.park_name,
    k.ride_name,
    l.ride_status,
    l.wait_minutes as live_wait_minutes,
    coalesce(d.is_down_now, false) as is_down_now,
    coalesce(l.live_lightning_lane_usd, p.latest_price_usd) as current_lightning_lane_usd,
    coalesce(coalesce(l.live_lightning_lane_usd, p.latest_price_usd) > 0, false) as is_paid_lightning_lane,
    p.typical_price_usd,
    p.cheapest_price_usd,
    p.priciest_price_usd,
    p.cheapest_hour,
    case
        when l.wait_minutes > 0 and coalesce(l.live_lightning_lane_usd, p.latest_price_usd) > 0
            then round((coalesce(l.live_lightning_lane_usd, p.latest_price_usd) / l.wait_minutes) * 10.0, 2)
        else null
    end as usd_per_10min_wait,
    r.availability_percent_90d,
    r.reliability_grade_90d,
    r.outages_90d,
    r.avg_outage_minutes_90d,
    r.operating_days_90d
from ride_keys k
left join live_rides l
    on lower(k.park_name) = lower(l.park_name)
   and lower(k.ride_name) = lower(l.ride_name)
left join down_now d
    on lower(k.park_name) = lower(d.park_name)
   and lower(k.ride_name) = lower(d.ride_name)
left join prices p
    on lower(k.park_name) = lower(p.park_name)
   and lower(k.ride_name) = lower(p.ride_name)
left join reliability r
    on lower(k.park_name) = lower(r.park_name)
   and lower(k.ride_name) = lower(r.ride_name)
where l.wait_minutes is not null
   or coalesce(l.live_lightning_lane_usd, p.latest_price_usd) is not null
   or r.availability_percent_90d is not null
order by k.park_name, current_lightning_lane_usd desc nulls last, live_wait_minutes desc nulls last