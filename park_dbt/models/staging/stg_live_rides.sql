select
    name as ride_name,
    cast(wait as integer) as wait_minutes,
    status as ride_status,
    coalesce(
        try_cast(replace(replace(cast(lightningLane as varchar), '$', ''), ',', '') as double),
        cast(lightningLaneCents as double) / 100.0
    ) as lightning_lane_usd,
    coalesce(
        try_cast(replace(replace(cast(lightningLane as varchar), '$', ''), ',', '') as double) > 0,
        cast(lightningLaneCents as double) > 0,
        false
    ) as has_lightning_lane,
    cast(lat as double) as latitude,
    cast(lon as double) as longitude,
    feed_name,
    replace(replace(feed_name, '_live', ''), '_', ' ') as park_label,
    source_file
from read_csv_auto('../data/processed/live_parks_flat.csv', header=true)
where name is not null