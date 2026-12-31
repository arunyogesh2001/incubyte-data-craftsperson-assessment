-- Reporting layer. Finance definitions: valid = Delivered/Shipped/Returned, excl. test accounts;
-- Net Sales = qty*unit_price - line_discount (excl shipping/tax) on order date IST; Refunds on return date; INR at latest FX on/before txn date.
CREATE OR REPLACE TABLE reporting.dim_region AS SELECT * FROM (VALUES ('India'),('UK'),('US')) t(region);
CREATE OR REPLACE TABLE reporting.dim_customer AS SELECT * FROM staging.customers;
CREATE OR REPLACE TABLE reporting.dim_product AS SELECT * FROM staging.products;
CREATE OR REPLACE TABLE reporting.dim_date AS
SELECT d::DATE date_key, year(d) calendar_year, month(d) month_no, strftime(d,'%b-%y') month_label,
  CASE WHEN month(d)>=4 THEN 'FY'||right(CAST(year(d)+1 AS VARCHAR),2) ELSE 'FY'||right(CAST(year(d) AS VARCHAR),2) END fiscal_year,
  ((month(d)+8)%12)+1 fiscal_month_no,
  'Q'||CAST((((month(d)+8)%12)/3)+1 AS VARCHAR) fiscal_quarter
FROM range(DATE '2024-04-01', DATE '2026-04-01', INTERVAL 1 DAY) t(d);
CREATE OR REPLACE VIEW staging.valid_orders AS
SELECT o.* FROM staging.orders o LEFT JOIN staging.customers c ON c.customer_id=o.customer_id
WHERE o.status IN ('Delivered','Shipped','Returned') AND NOT COALESCE(c.is_test_account,false)
  AND o.order_date_ist BETWEEN DATE '2024-04-01' AND DATE '2026-03-31';
-- Grain: one row per order line. Key: (source_system, order_id, line_id)
CREATE OR REPLACE TABLE reporting.fact_sales AS
SELECT i.line_id, i.source_system channel, i.order_id, o.customer_id, i.product_sku, o.region, o.order_date_ist order_date,
  i.quantity, i.unit_price, i.line_discount, o.currency,
  (i.quantity*i.unit_price - i.line_discount) net_sales_ccy,
  (i.quantity*i.unit_price - i.line_discount) * COALESCE(fx.rate,1) net_sales_inr, fx.rate fx_rate
FROM staging.order_items i JOIN staging.valid_orders o ON o.source_system=i.source_system AND o.order_id=i.order_id
LEFT JOIN LATERAL (SELECT rate FROM staging.fx_rates f WHERE f.from_currency=o.currency AND f.rate_date<=o.order_date_ist ORDER BY f.rate_date DESC LIMIT 1) fx ON o.currency<>'INR';
CREATE OR REPLACE TABLE reporting.fact_refunds AS
SELECT r.return_id, r.source_system channel, r.order_id, o.customer_id, r.product_sku, o.region, r.return_date,
  r.quantity, r.refund_amount, r.currency, r.refund_amount*COALESCE(fx.rate,1) refund_inr, r.reason
FROM staging.returns r JOIN staging.valid_orders o ON o.source_system=r.source_system AND o.order_id=r.order_id
LEFT JOIN LATERAL (SELECT rate FROM staging.fx_rates f WHERE f.from_currency=r.currency AND f.rate_date<=r.return_date ORDER BY f.rate_date DESC LIMIT 1) fx ON r.currency<>'INR';
-- FY26 targets (INR), revised Q4 US per Revisions sheet applied
CREATE OR REPLACE TABLE reporting.targets_fy26 AS
SELECT * FROM read_csv('data_raw/targets_fy26.csv', header=true);
