"""Download every 311 request made in Queens in 2025 from NYC Open Data.

Run:  python 01_download.py
Makes data/queens_311_2025.csv (about 878,000 rows). Takes roughly 5 to 20 minutes.
If it stops, run it again: finished months are kept and skipped.
"""
import csv
import json
import os
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

API = os.environ.get("API_311", "https://data.cityofnewyork.us/resource/erm2-nwe9.json")
YEAR, BOROUGH = 2025, "QUEENS"
PAGE = 50_000
# Addresses are left out on purpose: the analysis does not need them.
COLUMNS = ["unique_key", "created_date", "closed_date", "agency", "complaint_type", "descriptor",
           "status", "community_board", "incident_zip", "open_data_channel_type"]
HERE = Path(__file__).parent
PARTS, OUT = HERE / "data" / "parts", HERE / "data" / f"queens_311_{YEAR}.csv"


def ask(**params):
    """Send one question to the city's API and return the rows. Waits and retries if the site is busy."""
    url = API + "?" + urllib.parse.urlencode({f"${k}": v for k, v in params.items()})
    for attempt in range(6):
        try:
            with urllib.request.urlopen(url, timeout=180) as reply:
                return json.load(reply)
        except Exception as problem:
            if attempt == 5:
                sys.exit(f"The city's site is not answering ({problem}). Wait a few minutes and run this again.")
            time.sleep(5 * 2 ** attempt)


def where(month=None):
    start = f"{YEAR}-{month or 1:02d}-01"
    end = f"{YEAR + 1}-01-01" if month in (None, 12) else f"{YEAR}-{month + 1:02d}-01"
    return f"borough='{BOROUGH}' AND created_date >= '{start}' AND created_date < '{end}'"


def download_month(month):
    part = PARTS / f"{YEAR}-{month:02d}.csv"
    if part.exists():
        print(f"{part.stem}: already downloaded")
        return
    rows = []
    while True:
        page = ask(select=",".join(COLUMNS), where=where(month), order="unique_key", limit=PAGE, offset=len(rows))
        rows += page
        if len(page) < PAGE:
            break
    unfinished = part.with_suffix(".tmp")
    with open(unfinished, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, COLUMNS, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)
    unfinished.replace(part)
    print(f"{part.stem}: {len(rows):,} requests")


def main():
    PARTS.mkdir(parents=True, exist_ok=True)
    for month in range(1, 13):
        download_month(month)

    saved = 0
    with open(OUT, "w", newline="", encoding="utf-8") as out:
        writer = csv.DictWriter(out, COLUMNS)
        writer.writeheader()
        for part in sorted(PARTS.glob("*.csv")):
            with open(part, newline="", encoding="utf-8") as f:
                for row in csv.DictReader(f):
                    writer.writerow(row)
                    saved += 1

    # Do not trust the download: ask the city how many there should be.
    expected = int(ask(select="count(*) AS n", where=where())[0]["n"])
    print(f"\nSaved {saved:,} rows to {OUT}")
    if abs(saved - expected) <= expected * 0.001:
        print(f"Check passed: the city's own count is {expected:,}.")
    else:
        sys.exit(f"Check FAILED: the city's own count is {expected:,}. Delete the data/parts folder and run this again.")


if __name__ == "__main__":
    main()
