with rides as (
    select * from {{ ref('stg_live_rides') }}
),

down_counts as (
    select
        park_slug,
        count(*) as rides_down_now
    from {{ ref('stg_down_rides') }}
    group by park_slug
),

weather as (
    select
        time as weather_observed_at,
        cast(temperature_2m as double) as orlando_temp_c,
        cast(precipitation as double) as orlando_precip_mm,
        cast(rain as double) as orlando_rain_mm,
        cast(weather_code as integer) as orlando_weather_code
    from read_csv_auto('../data/processed/orlando_weather_current.csv', header=true)
)

select
    r.feed_name,
    r.park_label,
    count(*) as total_tracked_rides,
    round(avg(r.wait_minutes), 1) as avg_wait_minutes,
    max(r.wait_minutes) as max_wait_minutes,
    sum(case when r.has_lightning_lane then 1 else 0 end) as lightning_lane_ride_count,
    round(avg(case when r.lightning_lane_usd > 0 then r.lightning_lane_usd end), 2) as avg_lightning_lane_usd,
    coalesce(d.rides_down_now, 0) as rides_down_in_park_snapshot,
    w.weather_observed_at,
    w.orlando_temp_c,
    w.orlando_precip_mm,
    w.orlando_rain_mm
from rides r
left join down_counts d
    on replace(r.feed_name, '_live', '') = d.park_slug
cross join weather w
group by
    r.feed_name,
    r.park_label,
    d.rides_down_now,
    w.weather_observed_at,
    w.orlando_temp_c,
    w.orlando_precip_mm,
    w.orlando_rain_mm
order by avg_wait_minutes desc nulls last