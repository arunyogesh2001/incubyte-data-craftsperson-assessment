-- Staging: one documented fix per issue in docs/data_quality_log.md
-- FX: latest published rate per day wins (intraday corrections); inverted GBP Jan-2025 (rate<1) inverted back; zero rates dropped (as-of join carries prior day)
CREATE OR REPLACE TABLE staging.fx_rates AS
SELECT rate_date, from_currency, rate FROM (
  SELECT CAST(rate_date AS DATE) rate_date, from_currency,
         CASE WHEN CAST(rate AS DOUBLE) < 1 THEN 1.0/CAST(rate AS DOUBLE) ELSE CAST(rate AS DOUBLE) END rate,
         ROW_NUMBER() OVER (PARTITION BY rate_date, from_currency ORDER BY published_at DESC) rn
  FROM raw.fx_rates WHERE CAST(rate AS DOUBLE) > 0) WHERE rn=1;
-- Customers: normalise country spellings, flag internal test accounts, parse both signup formats (slash = DD/MM/YYYY)
CREATE OR REPLACE TABLE staging.customers AS
SELECT customer_id, full_name, lower(email) email,
  CASE WHEN upper(trim(country)) IN ('IN','IND','INDIA') THEN 'India'
       WHEN upper(trim(country)) IN ('GB','UK','UNITED KINGDOM','ENGLAND') THEN 'UK'
       WHEN upper(trim(country)) IN ('US','USA','U.S.','UNITED STATES') THEN 'US' ELSE NULL END country,
  COALESCE(try_strptime(signup_date,'%Y-%m-%d'), try_strptime(signup_date,'%d/%m/%Y'))::DATE signup_date,
  (email LIKE '%@brewcraft.test') is_test_account
FROM raw.customers;
-- Products: dedupe SKU keeping latest updated_at; normalise category; add missing SKUs seen in order lines (flagged inferred)
CREATE OR REPLACE TABLE staging.products AS
SELECT product_sku, product_name,
  CASE WHEN lower(trim(category)) LIKE 'coffee%beans' OR lower(trim(category))='coffe beans' THEN 'Coffee Beans'
       WHEN lower(trim(category)) LIKE 'equipment%' THEN 'Equipment'
       WHEN lower(trim(category)) LIKE 'ground coffee' THEN 'Ground Coffee'
       WHEN lower(trim(category)) LIKE 'merch%' THEN 'Merchandise'
       WHEN category IS NULL THEN 'Unknown (missing in catalogue)' ELSE trim(category) END category,
  CAST(list_price_inr AS DOUBLE) list_price_inr, CAST(list_price_gbp AS DOUBLE) list_price_gbp, CAST(list_price_usd AS DOUBLE) list_price_usd,
  false is_inferred
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY product_sku ORDER BY updated_at DESC) rn FROM raw.products) WHERE rn=1
UNION ALL SELECT 'BC-ME-05','Unknown product BC-ME-05','Merchandise (inferred)',1389,15.99,19.99,true
UNION ALL SELECT 'BC-ME-06','Unknown product BC-ME-06','Merchandise (inferred)',979,10.99,13.99,true;
-- Orders unified. Web: exact duplicates removed, status/currency normalised (currency inferred from shipping country where blank),
-- UTC -> IST reporting date. Marketplace: latest ExtractedAt wins (stale PROCESSING snapshots dropped), status mapped, region from currency.
-- Invalid dates (1900 sentinel / after extract date) flagged and excluded from reporting, not silently re-dated.
CREATE OR REPLACE TABLE staging.orders AS
SELECT 'WEB' source_system, CAST(order_id AS BIGINT) order_id, customer_id,
  (CAST(order_ts AS TIMESTAMP) + INTERVAL '5 hours 30 minutes')::DATE order_date_ist,
  CASE country_code WHEN 'IN' THEN 'India' WHEN 'GB' THEN 'UK' WHEN 'US' THEN 'US' END region,
  COALESCE(NULLIF(currency,''), CASE country_code WHEN 'IN' THEN 'INR' WHEN 'GB' THEN 'GBP' WHEN 'US' THEN 'USD' END) currency,
  CASE lower(trim(status)) WHEN 'canceled' THEN 'Cancelled' WHEN 'cancelled' THEN 'Cancelled' WHEN 'delivered' THEN 'Delivered' WHEN 'shipped' THEN 'Shipped' WHEN 'returned' THEN 'Returned' WHEN 'pending' THEN 'Pending' ELSE trim(status) END status
FROM (SELECT DISTINCT * FROM raw.orders_web)
UNION ALL
SELECT 'MKT', CAST(OrderNo AS BIGINT), CustomerRef,
  COALESCE(try_strptime(OrderDate,'%d-%m-%Y'), try_strptime(OrderDate,'%Y/%m/%d'))::DATE,
  CASE Ccy WHEN 'INR' THEN 'India' WHEN 'GBP' THEN 'UK' END, Ccy,
  CASE OrderStatus WHEN 'COMPLETED' THEN 'Delivered' WHEN 'IN_TRANSIT' THEN 'Shipped'
       WHEN 'PROCESSING' THEN 'Pending' WHEN 'RETURNED' THEN 'Returned' WHEN 'CANCELLED' THEN 'Cancelled' END
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY OrderNo ORDER BY ExtractedAt DESC) rn FROM raw.orders_marketplace) WHERE rn=1;
-- Order lines: exact duplicates removed, source normalised, qty<=0 excluded (synthetic/negative lines),
-- unit_price x100 (paise/cents) corrected where price is >=90x catalogue list, missing price imputed from catalogue list (flagged)
CREATE OR REPLACE TABLE staging.order_items AS
SELECT line_id, source_system, order_id, product_sku, quantity,
  CASE WHEN unit_price IS NULL THEN list_price
       WHEN unit_price >= 90*list_price THEN unit_price/100 ELSE unit_price END unit_price,
  line_discount, (unit_price IS NULL) price_imputed
FROM (
  SELECT CAST(raw_i.line_id AS BIGINT) line_id,
    CASE WHEN lower(raw_i.source_system)='web' THEN 'WEB' ELSE 'MKT' END source_system,
    CAST(raw_i.order_id AS BIGINT) order_id, raw_i.product_sku, CAST(raw_i.quantity AS INTEGER) quantity,
    CAST(raw_i.unit_price AS DOUBLE) unit_price, CAST(raw_i.line_discount AS DOUBLE) line_discount,
    CASE o.currency WHEN 'INR' THEN p.list_price_inr WHEN 'GBP' THEN p.list_price_gbp WHEN 'USD' THEN p.list_price_usd END list_price
  FROM (SELECT DISTINCT * FROM raw.order_items) raw_i
  JOIN staging.orders o ON o.source_system = CASE WHEN lower(raw_i.source_system)='web' THEN 'WEB' ELSE 'MKT' END AND o.order_id = CAST(raw_i.order_id AS BIGINT)
  LEFT JOIN staging.products p ON p.product_sku = raw_i.product_sku
  WHERE CAST(raw_i.quantity AS INTEGER) > 0);
-- Returns: exact duplicates removed; orphan returns (no such order) and refunds on cancelled/test orders excluded in reporting;
-- refund x10 corrected where refund exceeds the returned line value and equals ~10x it
CREATE OR REPLACE TABLE staging.returns AS
SELECT r.return_id, r.source_system, r.order_id, r.product_sku, r.quantity, r.return_date,
  CASE WHEN r.refund_amount > r.line_net + 0.02 AND abs(r.refund_amount/10 - r.line_net) < 0.02 THEN r.refund_amount/10 ELSE r.refund_amount END refund_amount,
  r.currency, r.reason
FROM (
  SELECT return_id, source_system, CAST(order_id AS BIGINT) order_id, product_sku, CAST(quantity AS INTEGER) quantity,
    CAST(return_date AS DATE) return_date, CAST(refund_amount AS DOUBLE) refund_amount, currency, reason,
    (SELECT sum(quantity*unit_price-line_discount) FROM staging.order_items i
      WHERE i.source_system=r.source_system AND i.order_id=CAST(r.order_id AS BIGINT) AND i.product_sku=r.product_sku) line_net
  FROM (SELECT DISTINCT * FROM raw.returns) r) r;
