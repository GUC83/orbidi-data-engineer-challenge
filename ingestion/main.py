import os
import requests
from datetime import date, datetime, timedelta
from google.cloud import bigquery
import pandas as pd

PROJECT_ID = os.environ["GCP_PROJECT_ID"]
BQ_DATASET = os.environ["BQ_DATASET"]
BQ_TABLE = os.environ["BQ_TABLE"]
HIST_START = os.environ.get("HIST_START", "2023-01-01")

LAT = 41.8781   # Chicago
LON = -87.6298

client = bigquery.Client(project=PROJECT_ID)

ARCHIVE_URL = "https://archive-api.open-meteo.com/v1/archive"

HOURLY_VARS = [
    "temperature_2m",
    "precipitation",
    "rain",
    "snowfall",
    "wind_speed_10m",
    "weather_code",
]


def month_start(d: date) -> date:
    return d.replace(day=1)


def next_month(d: date) -> date:
    # safe month increment
    if d.month == 12:
        return d.replace(year=d.year + 1, month=1, day=1)
    return d.replace(month=d.month + 1, day=1)


def last_day_of_month(d: date) -> date:
    return next_month(month_start(d)) - timedelta(days=1)


def get_last_loaded_date():
    query = f"""
        SELECT MAX(date) AS max_date
        FROM `{PROJECT_ID}.{BQ_DATASET}.{BQ_TABLE}`
    """
    try:
        rows = list(client.query(query).result())
        return rows[0].max_date
    except Exception:
        return None


def fetch_weather_archive(start_date: date, end_date: date) -> dict:
    params = {
        "latitude": LAT,
        "longitude": LON,
        "hourly": ",".join(HOURLY_VARS),  # IMPORTANT: archive expects comma-separated string
        "start_date": start_date.isoformat(),
        "end_date": end_date.isoformat(),
        "timezone": "UTC",
    }
    r = requests.get(ARCHIVE_URL, params=params, timeout=60)
    if r.status_code != 200:
        # include body for debugging
        raise RuntimeError(f"Open-Meteo error {r.status_code}: {r.text}")
    return r.json()


def transform(payload: dict) -> pd.DataFrame:
    hourly = payload.get("hourly")
    if not hourly or "time" not in hourly:
        raise RuntimeError(f"Unexpected Open-Meteo payload: {payload}")

    df = pd.DataFrame({
        "hour_ts": pd.to_datetime(hourly["time"], utc=True),
        "temperature_2m": hourly.get("temperature_2m"),
        "precipitation": hourly.get("precipitation"),
        "rain": hourly.get("rain"),
        "snowfall": hourly.get("snowfall"),
        "wind_speed_10m": hourly.get("wind_speed_10m"),
        "weather_code": hourly.get("weather_code"),
    })

    df["date"] = df["hour_ts"].dt.date
    df["hour"] = df["hour_ts"].dt.hour
    df["latitude"] = float(payload.get("latitude", LAT))
    df["longitude"] = float(payload.get("longitude", LON))
    df["ingested_at"] = datetime.utcnow()

    # drop possible null times
    df = df.dropna(subset=["hour_ts"])
    return df


def load_partition(date_value: date, df: pd.DataFrame):
    table_id = f"{PROJECT_ID}.{BQ_DATASET}.{BQ_TABLE}"

    # idempotent load: delete partition then append
    delete_q = f"""
        DELETE FROM `{table_id}`
        WHERE date = '{date_value.isoformat()}'
    """
    client.query(delete_q).result()

    part_df = df[df["date"] == date_value]
    if part_df.empty:
        return

    job_config = bigquery.LoadJobConfig(write_disposition="WRITE_APPEND")
    client.load_table_from_dataframe(part_df, table_id, job_config=job_config).result()


def daterange_months(start_d: date, end_d: date):
    cur = month_start(start_d)
    while cur <= end_d:
        yield cur
        cur = next_month(cur)


def main():
    today = datetime.utcnow().date()
    yesterday = today - timedelta(days=1)

    last_date = get_last_loaded_date()
    if last_date is None:
        start_date = date.fromisoformat(HIST_START)
    else:
        start_date = last_date + timedelta(days=1)

    if start_date > yesterday:
        print("No new data to ingest.")
        return

    print(f"Ingesting weather from {start_date} to {yesterday} using Open-Meteo ARCHIVE")

    # Backfill month-by-month to avoid API limits
    for m in daterange_months(start_date, yesterday):
        chunk_start = max(start_date, m)
        chunk_end = min(yesterday, last_day_of_month(m))
        print(f"Fetching chunk {chunk_start} -> {chunk_end}")

        payload = fetch_weather_archive(chunk_start, chunk_end)
        df = transform(payload)

        # Load day-by-day partitions contained in the chunk
        for d in sorted(df["date"].unique()):
            d_date = d if isinstance(d, date) else date.fromisoformat(str(d))
            print(f"Loading partition date={d_date}")
            load_partition(d_date, df)

    print("Done.")


if __name__ == "__main__":
    main()