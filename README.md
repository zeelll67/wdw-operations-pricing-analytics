# Walt Disney World - Operations & Dynamic Pricing Efficiency Monitor

End-to-end analytics engineering and business intelligence pipeline tracking live standby wait pressure, dynamic Lightning Lane pricing, weather conditions, and 90-day ride reliability across Walt Disney World's four theme parks.

## Architecture & Tech Stack
- **Ingestion (`fetch_park_data.py`):** Pulls live park wait times, active outages (`down_now`), Lightning Lane pricing tiers, and 90-day historical reliability metrics.
- **Transformation & Enrichment (`flatten_and_enrich.py`):** Normalizes nested JSON/CSV feeds and enriches park snapshots with live Orlando weather data.
- **Warehouse & Modeling (`park_dbt/` - DuckDB + dbt):** Builds staging views (`stg_*`), runs automated data quality tests (`not_null`), and materializes analytical marts (`mart_park_operations`, `mart_ride_pricing_reliability`).
- **Orchestration (`run_pipeline.py`):** Executes the full ingestion -> enrichment -> `dbt build` workflow in a single command.
- **BI & Visualization (`theme_park.pbix`):** Interactive Power BI executive dashboard styled with a custom dark theme (`disney_operations_theme.json`).

## Key Business Insights ("Why" It Matters)
- **Paid-Ride Reliability & Guest-Recovery Exposure:** *Star Wars: Rise of the Resistance* commands a near-ceiling **$24.00** Lightning Lane price (`$25.00` max) while recording **107 outages** over 90 days (**89.0% availability**), highlighting where downtime creates immediate guest-recovery and re-entry liabilities.
- **Dynamic Surge Mechanics vs. Wait Pressure:** *TRON Lightcycle / Run* sits at its **$25.00** ceiling (**+12.46%** above its `$22.23` typical price) during a **65-minute** wait, whereas *Guardians of the Galaxy: Cosmic Rewind* carries a **90-minute** standby wait at **$22.00** (**+2.33%** vs. typical) - separating active surge capture from potential pricing headroom.
- **Park-Wide Crowd Distribution:** Comparing peak vs. average standby waits distinguishes single-attraction bottlenecks (EPCOT: `90m` peak / `31m` avg) from broad afternoon crowd pressure (Magic Kingdom: `65m` peak / `27m` avg, with *Seven Dwarfs Mine Train* surging **+24.91%** above typical).

## How to Run Locally
1. Create and activate a virtual environment, then install dependencies from `requirements.txt`.
2. Run `python run_pipeline.py` to ingest data, run dbt models/tests, and refresh the marts.
3. Open `theme_park.pbix` in Power BI Desktop and select **Home -> Refresh**.

## Detailed Root-Cause Analysis
See [INSIGHTS.md](INSIGHTS.md) for a full breakdown of operational bottlenecks, dynamic pricing headroom, and stakeholder takeaways.
