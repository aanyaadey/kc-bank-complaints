# What are Kansas City bank customers complaining about?

I analyzed 30,734 federal consumer complaints about four banks to see what customers complain about, how that is changing, and what the regional banks should look at first.

**[View the interactive dashboard](https://public.tableau.com/app/profile/aanya.adey1886/viz/KansasCityBankComplaintsAnalysis/Dashboard)**

![Dashboard](dashboard.png)

## Key findings

1. **Complaints rose at every bank.** From January-November 2021 to the same months of 2026, they grew 3.2 times at UMB, 2.0 times at Commerce Bank, 1.9 times at U.S. Bank and 1.4 times at Arvest.
2. **Checking and savings accounts are the top complaint at all four banks**, from 33% of complaints at U.S. Bank to 57% at UMB.
3. **Arvest's total hides a shift.** Between 2021-22 and 2025-26, its checking and savings complaints rose from 64 to 157, while mortgage complaints fell from 96 to 45.
4. **Money back is uneven.** 9.6% of closed U.S. Bank complaints and 8.2% of UMB's ended with money back, compared with 2.8% at Commerce Bank and 2.3% at Arvest.

## Recommendation

Regional banks should review deposits and withdrawals first. Since January 2025, "Managing an account" has been the top issue at every bank, and deposits and withdrawals are its largest part (35-39% at the three regional banks). The data does not show the cause, so the next step would be to review individual cases.

## Adjusting for bank size

| Bank | Complaints, Jan-Nov 2026 | Deposits, Sept 30, 2026 | Complaints per $1B |
|---|---|---|---|
| U.S. Bank | 6,825 | $541.95B | 12.6 |
| Arvest | 161 | $24.37B | 6.6 |
| Commerce Bank | 145 | $27.53B | 5.3 |
| UMB | 116 | $60.44B | 1.9 |

UMB had the fastest growth but the lowest rate for its size. Part of its recent growth may come from buying Heartland Financial in January 2025, although complaints were already rising before that.

## How I did it

1. **Collected** the data from the CFPB database with filters for four banks, January 2021 to November 2026.
2. **Loaded** it into SQLite with Python and checked that the totals matched the CFPB website.
3. **Cleaned** the product names. The CFPB renamed several categories in August 2023, so I combined 14 names into 10 groups to avoid false trends.
4. **Analyzed** it in SQL using CTEs, window functions and conditional counts.
5. **Visualized** the results in Tableau.

**Tools:** Python (pandas), SQL (SQLite), Tableau

## Limits

- Complaints are not a random sample of customers, and the CFPB does not verify every claim.
- The regional banks have small counts, so a few dozen complaints can change a trend.
- Deposits are a rough stand-in for customers, because large business accounts can inflate them.
- Banks have different mixes of complaints, so money-back rates do not prove unfair treatment.
- 2026 data ends on November 30, so yearly comparisons use January to November only.

## Run it yourself

1. Download the data using [this filtered search](https://www.consumerfinance.gov/data-research/consumer-complaints/search/?company=COMMERCE%20BANK&company=UMB%20FINANCIAL%20CORPORATION&company=ARVEST%20BANK%20GROUP%2C%20INC.&company=U.S.%20BANCORP&date_received_min=2021-01-01&date_received_max=2026-11-30&page=1&searchField=all&size=10&sort=created_date_desc) and save it as `complaints.csv`.
2. Run `pip install pandas`, then `python load_complaints.py complaints.csv`.
3. Open `complaints.db` in DB Browser for SQLite and run the queries in `analysis.sql`.

Totals may differ slightly because the database is updated over time.

## Sources

- [CFPB Consumer Complaint Database](https://www.consumerfinance.gov/data-research/consumer-complaints/)
- [Bank deposits from call reports](https://www.bankregreports.com/rankings/largest-banks-by-deposits/)
- [UMB first quarter 2025 results](https://www.businesswire.com/news/home/20250425228188/en/UMB-Financial-Corporation-Reports-First-Quarter-2025-Results)
