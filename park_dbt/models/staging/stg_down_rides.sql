select
    cast(ride as varchar) as ride_name,
    cast(park as varchar) as park_name,
    cast(slug as varchar) as park_slug,
    cast(source_file as varchar) as source_file
from read_csv_auto(
    '../data/processed/down_now_flat.csv',
    header=true,
    all_varchar=true,
    types={'ride': 'varchar', 'park': 'varchar', 'slug': 'varchar', 'source_file': 'varchar'}
)
where ride is not null and trim(ride) != ''