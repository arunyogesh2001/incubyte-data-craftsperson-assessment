# Part D1 — Code review: review/monthly_revenue.sql
| # | Problem | Why it matters | Fix |
|---|---|---|---|
|1|Web orders only; marketplace ignored|Misses ₹58.4L FY26|Union both channels (staging.orders)|
|2|JOIN order_items fans out order_total per line; LEFT JOIN returns fans out again|Revenue multiplied by lines/returns|Aggregate lines/refunds separately at order grain, or build from line fact|
|3|Region = customer country, not shipping country; country spellings unnormalised|Wrong region, fragmented groups|Use order shipping country/region|
|4|status='Delivered' exact case; excludes Shipped/Returned valid orders|Drops ~25% delivered + valid statuses|Normalise status; valid IN (Delivered,Shipped,Returned)|
|5|order_total includes shipping, sometimes ignores discount; no FX conversion|Not Net Sales; GBP/USD at face value|qty*price-discount from lines, convert at as-of Treasury FX|
|6|WHERE r.reason<>'Changed mind' turns LEFT JOIN into inner join and excludes a refund reason|Orders without returns vanish; refunds understated|Filter refunds in refunds aggregate, include all reasons|
|7|BETWEEN '2025-04-01' AND '2026-03-31' on UTC timestamp|Drops 31 Mar daytime, wrong IST FY boundary|IST date >=2025-04-01 AND <2026-04-01|
|8|COUNT(order_id) after joins; AOV on fanned-out rows|Orders/AOV meaningless|COUNT DISTINCT (channel,order_id); AOV=Net Sales/Orders|
|9|Test accounts, duplicates, cancelled/pending handling absent|Inflated/deflated unpredictably|Exclude test accounts, dedupe, status filter|
|10|Refunds recognised in order month, summed on sales rows|Wrong period per Finance definition|Refunds fact on return date|
Corrected query: sql/04_analysis.sql (monthly_net_revenue) built on reporting.fact_sales/fact_refunds.
