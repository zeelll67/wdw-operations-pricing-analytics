import json
from datetime import datetime, timezone
from pathlib import Path

import requests

BASE_URL = "https://ropedropnews.com"

JSON_FEEDS = {
    "down_now": "/parks/down-now",
    "magic_kingdom_live": "/parks/magic-kingdom/live",
    "epcot_live": "/parks/epcot/live",
    "hollywood_studios_live": "/parks/hollywood-studios/live",
    "animal_kingdom_live": "/parks/animal-kingdom/live",
}

CSV_FEEDS = {
    "reliability_90d": "/reliability.csv",
    "lightning_lane_prices": "/lightning-lane-prices.csv",
}


def main() -> None:
    raw_dir = Path("data/raw")
    raw_dir.mkdir(parents=True, exist_ok=True)
    run_ts = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")

    for name, path in JSON_FEEDS.items():
        resp = requests.get(f"{BASE_URL}{path}", timeout=30)
        resp.raise_for_status()
        out_file = raw_dir / f"{name}_{run_ts}.json"
        out_file.write_text(json.dumps(resp.json(), indent=2), encoding="utf-8")
        print(f"Saved JSON: {out_file}")

    for name, path in CSV_FEEDS.items():
        resp = requests.get(f"{BASE_URL}{path}", timeout=30)
        resp.raise_for_status()
        out_file = raw_dir / f"{name}_{run_ts}.csv"
        out_file.write_text(resp.text, encoding="utf-8")
        print(f"Saved CSV:  {out_file}")


if __name__ == "__main__":
    main()