import json
from pathlib import Path

import pandas as pd
import requests

DOWN_NOW_COLUMNS = ["ride", "park", "slug", "source_file"]


def latest_file(raw_dir: Path, prefix: str, ext: str) -> Path:
    matches = sorted(raw_dir.glob(f"{prefix}_*.{ext}"))
    if not matches:
        raise FileNotFoundError(f"No file matching {prefix}_*.{ext} in {raw_dir}")
    return matches[-1]


def flatten_down_now(raw_dir: Path) -> pd.DataFrame:
    path = latest_file(raw_dir, "down_now", "json")
    data = json.loads(path.read_text(encoding="utf-8"))
    print(f"down_now type: {type(data).__name__}, sample keys/len:", end=" ")
    if isinstance(data, list):
        print(f"list of {len(data)} items; first item keys = {list(data[0].keys()) if data else []}")
        df = pd.json_normalize(data) if data else pd.DataFrame(columns=["ride", "park", "slug"])
    elif isinstance(data, dict):
        print(f"dict keys = {list(data.keys())}")
        df = pd.json_normalize(data)
    else:
        df = pd.DataFrame(columns=["ride", "park", "slug"])
    df["source_file"] = path.name
    return df.reindex(columns=DOWN_NOW_COLUMNS)


def flatten_live_parks(raw_dir: Path) -> pd.DataFrame:
    rows = []
    for park_prefix in [
        "magic_kingdom_live",
        "epcot_live",
        "hollywood_studios_live",
        "animal_kingdom_live",
    ]:
        path = latest_file(raw_dir, park_prefix, "json")
        data = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(data, list):
            df_part = pd.json_normalize(data)
        elif isinstance(data, dict):
            # If nested under a key like 'rides' or 'waits', handle gracefully
            list_key = next((k for k, v in data.items() if isinstance(v, list)), None)
            df_part = pd.json_normalize(data[list_key]) if list_key else pd.json_normalize(data)
        else:
            df_part = pd.DataFrame()
        df_part["feed_name"] = park_prefix
        df_part["source_file"] = path.name
        rows.append(df_part)

    combined = pd.concat(rows, ignore_index=True) if rows else pd.DataFrame()
    print(f"live_parks rows: {len(combined)}, columns: {list(combined.columns)}")
    return combined


def fetch_orlando_weather() -> pd.DataFrame:
    # Walt Disney World / Bay Lake, FL coordinates
    url = "https://api.open-meteo.com/v1/forecast"
    params = {
        "latitude": 28.3852,
        "longitude": -81.5639,
        "current": "temperature_2m,precipitation,rain,weather_code",
        "daily": "temperature_2m_max,temperature_2m_min,precipitation_sum",
        "timezone": "America/New_York",
        "forecast_days": 3,
    }
    resp = requests.get(url, params=params, timeout=30)
    resp.raise_for_status()
    payload = resp.json()
    current = payload.get("current", {})
    df_weather = pd.DataFrame([current])
    print("Orlando live weather:", current)
    return df_weather


def main() -> None:
    raw_dir = Path("data/raw")
    out_dir = Path("data/processed")
    out_dir.mkdir(parents=True, exist_ok=True)

    df_down = flatten_down_now(raw_dir)
    df_live = flatten_live_parks(raw_dir)
    df_weather = fetch_orlando_weather()

    df_down.to_csv(out_dir / "down_now_flat.csv", index=False)
    df_live.to_csv(out_dir / "live_parks_flat.csv", index=False)
    df_weather.to_csv(out_dir / "orlando_weather_current.csv", index=False)
    print("Saved flattened CSVs to data/processed/")


if __name__ == "__main__":
    main()