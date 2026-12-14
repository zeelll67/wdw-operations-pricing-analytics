with raw_reliability as (
    select
        trim(ride) as ride_name,
        trim(park) as park_name,
        cast(availability_percent as double) as availability_percent_90d,
        trim(grade) as reliability_grade_90d,
        cast(avg_outage_minutes as double) as avg_outage_minutes_90d,
        cast(outages as integer) as outages_90d,
        cast(operating_days as integer) as operating_days_90d,
        filename as source_file
    from read_csv_auto('../data/raw/reliability_90d_*.csv', header=true, union_by_name=true, filename=true)
    where trim(park) in ('Magic Kingdom', 'EPCOT', 'Hollywood Studios', 'Animal Kingdom')
)

select *
from raw_reliability
where source_file = (select max(source_file) from raw_reliability)