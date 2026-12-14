with raw_prices as (
    select
        trim(ride) as ride_name,
        trim(park) as park_name,
        try_cast(replace(replace(cast(typical_price as varchar), '$', ''), ',', '') as double) as typical_price_usd,
        try_cast(replace(replace(cast(cheapest_price as varchar), '$', ''), ',', '') as double) as cheapest_price_usd,
        try_cast(replace(replace(cast(priciest_price as varchar), '$', ''), ',', '') as double) as priciest_price_usd,
        try_cast(replace(replace(cast(latest_price as varchar), '$', ''), ',', '') as double) as latest_price_usd,
        trim(cheapest_hour) as cheapest_hour,
        filename as source_file
    from read_csv_auto('../data/raw/lightning_lane_prices_*.csv', header=true, union_by_name=true, filename=true)
    where trim(park) in ('Magic Kingdom', 'EPCOT', 'Hollywood Studios', 'Animal Kingdom')
)

select *
from raw_prices
where source_file = (select max(source_file) from raw_prices)