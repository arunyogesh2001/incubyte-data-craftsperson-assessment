# Part A — Data Quality Log (ordered by revenue impact)
Counts from profiling queries on raw files (Python/pandas + DuckDB SQL in sql/02_staging.sql).

| # | File.column | Issue | Rows | Found by | Decision | Impact if missed |
|---|---|---|---|---|---|---|
|1|orders_marketplace (whole file)|Marketplace channel absent from Marketing query; order IDs overlap web (all 2,782 marketplace IDs also exist as web IDs)|2,782|ID overlap check|Fix: union channels, join on (source_system, order_id)|FY26 understated ₹58.4L; cross-channel joins fan out/corrupt|
|2|fx_rates.rate|GBP rates inverted Jan-2025 (0.0079 instead of ~126.9); USD rate 0 on 2024-04-02 & 2025-12-19; intraday duplicate corrections (12 rows)|23 inverted, 2 zero, 12 dup|Range check by currency|Fix: invert rate<1, drop zero (as-of carries prior), latest published_at wins|UK Jan-25 revenue ~zero; wrong-day FX|
|3|orders_web.status|Case/space/spelling variants: delivered/DELIVERED/'Delivered ' (948), cancelled variants (70), Canceled|~1,040|Value counts|Fix: normalise; valid=Delivered/Shipped/Returned|Exact-match 'Delivered' drops ~25% of delivered orders|
|4|order_items.unit_price|Price in paise/cents (x100 catalogue list); missing price|13 x100, 30 missing|Price vs catalogue list ratio; header reconciliation|Fix: divide by 100 where >=90x list; impute missing from list, flagged|Single lines overstated up to ₹1.39L; missing lines dropped|
|5|returns.refund_amount|Refund x10 line value|10|Refund vs returned line net|Fix: divide by 10 where refund=10x line net|Refunds overstated ~₹1.5L|
|6|orders_web / order_items / returns|Exact duplicate rows|150 / 60 / 15|Duplicated-row check|Fix: DISTINCT|Double-counted orders, lines, refunds|
|7|orders_marketplace|Stale snapshot rows (ExtractedAt 2026-03-01, status PROCESSING) duplicating final rows|40|Duplicate OrderNo + ExtractedAt|Fix: latest ExtractedAt wins|Valid orders misread as Pending/excluded|
|8|customers (test accounts)|Internal test users qa+*@brewcraft.test with orders|8 customers, 67 orders|Email domain|Exclude per Finance definition|Inflated revenue/orders|
|9|orders_web.order_ts|1900-01-01 sentinel (6) and future Nov-2026 dates after extract (4)|10|Date range check|Exclude from reporting, flag/ask client (not re-dated)|Revenue in wrong FY / lost|
|10|orders_marketplace amounts|GBP header amounts in pence (x100 lines, shipping 399)|32 orders|Header vs line reconciliation|Keep & flag: Net Sales built from lines, header not used|Header-based revenue x100 for those orders|
|11|orders_web.currency|Blank currency|30|Null check + country crosstab|Fix: infer from shipping country (1:1 elsewhere)|FX conversion impossible, rows dropped|
|12|order_items.quantity|Zero (25, synthetic line_id 900xxx) and negative (12) quantities|37|Range check|Exclude lines|Negative/zero sales distortion|
|13|products.product_sku|Duplicate SKUs with old prices (BC-SB-01, BC-BN-03, BC-EQ-05); SKUs in lines missing from catalogue (BC-ME-05/06, 1,114 lines); category spelling variants + 1 missing|3 dup, 2 missing|SKU uniqueness, anti-join|Fix: latest updated_at wins; inferred dim rows flagged; normalise category|Join fan-out x2 on those SKUs; 1,114 lines unclassified|
|14|returns|Orphan returns, order_id 190001-190006 not in orders; refunds on cancelled orders (8); 1 return dated before (invalid-dated) order|6 orphan|Anti-join to orders on (source, order_id)|Exclude orphans/cancelled from refunds fact|Phantom refunds ₹5,394|
|15|order_items.source_system|Case/label variants web/Web/mkt/Marketplace|1,537|Value counts|Fix: normalise to WEB/MKT|Lines fail to join orders|
|16|orders_marketplace.OrderDate|Mixed formats DD-MM-YYYY and YYYY/MM/DD|147 slash|Format pattern check|Fix: parse both explicitly|Misparsed/swapped dates, wrong month/FY|
|17|customers.country / signup_date|17 country spellings, 25 blank; mixed signup formats, 30 blank emails|~575 variant|Value counts|Fix: normalise country; parse DD/MM/YYYY; keep blanks flagged|Region misattribution if customer country used (we use shipping country)|
|18|orders_web.order_total|order_total ignores discount on 40 orders (subtotal+shipping)|40|Arithmetic check|Keep & flag: model uses lines, not header|Discount double-counted if header used|
|19|targets_FY26.xlsx|Q4 US targets revised (Revisions sheet), FY Total blank, figures in lakhs|3 cells|Workbook inspection|Fix: apply revised US Jan-Mar, convert lakhs→INR|US target overstated ₹75k|
|20|orders (orphan customer)|customer_id C999xx not in CRM|25 orders|Anti-join|Keep & flag: valid sales, unknown customer dim|Inner join to customers silently drops sales|
