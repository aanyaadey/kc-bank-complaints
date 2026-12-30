-- Kansas City bank complaints: analysis queries
-- Run against complaints.db, which load_complaints.py creates

-- 1. Check the totals and date range for each bank
SELECT company,
       COUNT(*)           AS complaints,
       MIN(date_received) AS first_date,
       MAX(date_received) AS last_date
FROM complaints
GROUP BY company
ORDER BY complaints DESC;

-- 2. Find product names that the CFPB changed over time
SELECT product,
       MIN(date_received) AS first_seen,
       MAX(date_received) AS last_seen,
       COUNT(*)           AS complaints
FROM complaints
GROUP BY product
ORDER BY product;

-- 3. Combine old and new product names into consistent groups
DROP VIEW IF EXISTS complaints_clean;

CREATE VIEW complaints_clean AS
SELECT *,
       CASE
           WHEN product IN ('Credit card', 'Credit card or prepaid card', 'Prepaid card')
               THEN 'Credit or prepaid card'
           WHEN product LIKE 'Credit reporting%' THEN 'Credit reporting'
           WHEN product LIKE 'Payday loan%'      THEN 'Payday or personal loan'
           ELSE product
       END AS product_group
FROM complaints;

-- 4. Top three products at each bank, as a share of its complaints
WITH counts AS (
    SELECT company, product_group, COUNT(*) AS n
    FROM complaints_clean
    GROUP BY company, product_group
),
ranked AS (
    SELECT company,
           product_group,
           n,
           ROUND(100.0 * n / SUM(n) OVER (PARTITION BY company), 1) AS pct_of_bank,
           RANK() OVER (PARTITION BY company ORDER BY n DESC)       AS rnk
    FROM counts
)
SELECT *
FROM ranked
WHERE rnk <= 3
ORDER BY company, rnk;

-- 5. Complaints per year, January to November only (2026 has no December data)
SELECT substr(date_received, 1, 4) AS year,
       SUM(CASE WHEN company = 'COMMERCE BANK'             THEN 1 ELSE 0 END) AS commerce,
       SUM(CASE WHEN company = 'UMB FINANCIAL CORPORATION' THEN 1 ELSE 0 END) AS umb,
       SUM(CASE WHEN company = 'ARVEST BANK GROUP, INC.'   THEN 1 ELSE 0 END) AS arvest,
       SUM(CASE WHEN company = 'U.S. BANCORP'              THEN 1 ELSE 0 END) AS us_bank
FROM complaints_clean
WHERE substr(date_received, 6, 2) <= '11'
GROUP BY year
ORDER BY year;

-- 6. Which products grew at the regional banks, 2021-22 compared with 2025-26
SELECT company,
       product_group,
       SUM(CASE WHEN substr(date_received, 1, 4) IN ('2021', '2022') THEN 1 ELSE 0 END) AS early,
       SUM(CASE WHEN substr(date_received, 1, 4) IN ('2025', '2026') THEN 1 ELSE 0 END) AS recent
FROM complaints_clean
WHERE company <> 'U.S. BANCORP'
  AND substr(date_received, 6, 2) <= '11'
GROUP BY company, product_group
ORDER BY company, recent DESC;

-- 7. Top five issues at each bank since 2025
WITH issues AS (
    SELECT company, product_group, issue, COUNT(*) AS n,
           RANK() OVER (PARTITION BY company ORDER BY COUNT(*) DESC) AS rnk
    FROM complaints_clean
    WHERE date_received >= '2025-01-01'
    GROUP BY company, product_group, issue
)
SELECT *
FROM issues
WHERE rnk <= 5
ORDER BY company, rnk;

-- 8. What is behind "Managing an account", the top issue at every bank
WITH details AS (
    SELECT company, sub_issue, COUNT(*) AS n,
           RANK() OVER (PARTITION BY company ORDER BY COUNT(*) DESC) AS rnk
    FROM complaints_clean
    WHERE date_received >= '2025-01-01'
      AND issue = 'Managing an account'
    GROUP BY company, sub_issue
)
SELECT *
FROM details
WHERE rnk <= 3
ORDER BY company, rnk;

-- 9. Share of closed complaints that ended with money back
SELECT company,
       COUNT(*) AS closed_complaints,
       SUM(CASE WHEN company_response = 'Closed with monetary relief' THEN 1 ELSE 0 END) AS got_money,
       ROUND(100.0 * SUM(CASE WHEN company_response = 'Closed with monetary relief' THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS pct_money
FROM complaints_clean
WHERE company_response <> 'In progress'
GROUP BY company
ORDER BY pct_money DESC;
