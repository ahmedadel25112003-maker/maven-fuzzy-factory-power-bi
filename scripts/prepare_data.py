"""
prepare_data.py  -  Project 1: Maven Fuzzy Factory (Toy Store E-Commerce)

What it does (run ONCE):
  1. Splits data/raw/website_sessions.csv into one file per year
        -> data/source/sessions/website_sessions_YYYY.csv   (for Folder Connector)
  2. Builds a WIDE targets file (one column per month)
        -> data/source/targets.csv                          (for Unpivot practice)
  3. Copies the other raw files to data/source/

Run from anywhere:   python scripts/prepare_data.py
Requires:            pip install pandas
"""
from pathlib import Path
import shutil
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
SRC = ROOT / "data" / "source"
SESS_DIR = SRC / "sessions"
SESS_DIR.mkdir(parents=True, exist_ok=True)

# ---- 1) Split sessions by year -------------------------------------------
print("Reading website_sessions.csv ...")
sessions = pd.read_csv(RAW / "website_sessions.csv")
sessions["_year"] = pd.to_datetime(sessions["created_at"]).dt.year
for year, part in sessions.groupby("_year"):
    out = SESS_DIR / f"website_sessions_{year}.csv"
    part.drop(columns="_year").to_csv(out, index=False)
    print(f"  {out.name}: {len(part):,} rows")

# ---- 2) Wide targets file ------------------------------------------------
print("Building targets.csv ...")
orders = pd.read_csv(RAW / "orders.csv", parse_dates=["created_at"])
orders["year"] = orders["created_at"].dt.year
orders["month"] = orders["created_at"].dt.month
monthly = orders.groupby(["year", "month"]).agg(
    revenue=("price_usd", "sum"), orders=("order_id", "count")
).reset_index()

months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
          "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
rows = []
for year in sorted(monthly["year"].unique()):
    for metric, col, uplift in [("Revenue Target", "revenue", 1.08),
                                ("Orders Target", "orders", 1.05)]:
        row = {"Year": int(year), "Metric": metric}
        for i, m in enumerate(months, start=1):
            hit = monthly[(monthly.year == year) & (monthly.month == i)]
            # target = actual * uplift (months with no data stay empty)
            row[m] = round(float(hit[col].iloc[0]) * uplift, 0) if len(hit) else None
        rows.append(row)
pd.DataFrame(rows).to_csv(SRC / "targets.csv", index=False)
print("  targets.csv written")

# ---- 3) Copy the remaining raw files -------------------------------------
for name in ["orders", "order_items", "order_item_refunds",
             "products", "website_pageviews"]:
    shutil.copy2(RAW / f"{name}.csv", SRC / f"{name}.csv")
    print(f"  copied {name}.csv")

print("\nDone. Check data/source/")
