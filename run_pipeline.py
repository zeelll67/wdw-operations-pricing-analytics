import subprocess
import sys
from pathlib import Path

import duckdb


def run_step(cmd: list[str], cwd: Path | None = None) -> None:
    print(f"\n>>> Running: {' '.join(cmd)}")
    subprocess.run(cmd, cwd=cwd, check=True)


def export_marts_to_csv(db_path: Path, marts_dir: Path) -> None:
    marts_dir.mkdir(parents=True, exist_ok=True)
    tables = [
        "mart_park_operations",
        "mart_ride_pricing_reliability",
    ]
    with duckdb.connect(str(db_path), read_only=True) as con:
        for table in tables:
            df = con.execute(f"SELECT * FROM main.{table}").fetchdf()
            out_csv = marts_dir / f"{table}.csv"
            df.to_csv(out_csv, index=False)
            print(f">>> Exported {len(df)} rows to {out_csv}")


def main() -> None:
    root = Path(__file__).resolve().parent
    dbt_dir = root / "park_dbt"
    db_file = dbt_dir / "park_analytics.duckdb"
    marts_dir = root / "data" / "marts"

    py = sys.executable
    run_step([py, "fetch_park_data.py"], cwd=root)
    run_step([py, "flatten_and_enrich.py"], cwd=root)
    run_step([py, "-m", "dbt.cli.main", "build", "--profiles-dir", "."], cwd=dbt_dir)
    export_marts_to_csv(db_file, marts_dir)
    print("\nPipeline finished successfully.")


if __name__ == "__main__":
    main()