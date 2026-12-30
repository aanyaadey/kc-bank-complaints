"""Load the CFPB complaint export into a SQLite database.

Usage:  python load_complaints.py path/to/your_download.csv
Output: complaints.db, with one table called complaints
"""
import sqlite3
import sys

import pandas as pd

# CFPB column name -> short name that is easy to type in SQL
COLUMNS = {
    "Complaint ID": "complaint_id",
    "Date received": "date_received",
    "Date sent to company": "date_sent",
    "Company": "company",
    "Product": "product",
    "Sub-product": "sub_product",
    "Issue": "issue",
    "Sub-issue": "sub_issue",
    "State": "state",
    "ZIP code": "zip_code",
    "Submitted via": "submitted_via",
    "Company response to consumer": "company_response",
    "Timely response?": "timely",
    "Tags": "tags",
}

if len(sys.argv) != 2:
    sys.exit("Usage: python load_complaints.py path/to/your_download.csv")

# Read everything as text so ZIP codes keep their leading zeros
raw = pd.read_csv(sys.argv[1], dtype=str)

missing = [name for name in COLUMNS if name not in raw.columns]
if missing:
    sys.exit(f"These columns are missing: {missing}\nFound: {list(raw.columns)}")

df = raw[list(COLUMNS)].rename(columns=COLUMNS)

# Store dates as YYYY-MM-DD so SQLite can sort and group them
for col in ["date_received", "date_sent"]:
    df[col] = pd.to_datetime(df[col], format="mixed").dt.strftime("%Y-%m-%d")

rows_before = len(df)
df = df.drop_duplicates(subset="complaint_id")

with sqlite3.connect("complaints.db") as con:
    df.to_sql("complaints", con, if_exists="replace", index=False)

# Checks: compare these with the numbers on the CFPB website
print(f"Rows in file:       {rows_before:,}")
print(f"Duplicates removed: {rows_before - len(df):,}")
print(f"Rows loaded:        {len(df):,}")
print(f"Date range:         {df['date_received'].min()} to {df['date_received'].max()}")
print("\nComplaints per company:")
print(df["company"].value_counts().to_string())
print("\nBlank values per column:")
print(df.isna().sum().to_string())
