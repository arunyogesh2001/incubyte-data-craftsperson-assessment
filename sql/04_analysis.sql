-- CFO Q1/Q2: Net Revenue = Net Sales (order date) - Refunds (return date), by FY/region/channel
CREATE OR REPLACE TABLE reporting.monthly_net_revenue AS
WITH sales AS (SELECT date_trunc('month',order_date)::DATE m, region, channel, sum(net_sales_inr) net_sales,
  count(DISTINCT (channel,order_id)) orders FROM reporting.fact_sales GROUP BY ALL),
ref AS (SELECT date_trunc('month',return_date)::DATE m, region, channel, sum(refund_inr) refunds FROM reporting.fact_refunds GROUP BY ALL)
SELECT COALESCE(s.m,r.m) month_start, COALESCE(s.region,r.region) region, COALESCE(s.channel,r.channel) channel,
  COALESCE(s.net_sales,0) net_sales_inr, COALESCE(r.refunds,0) refunds_inr,
  COALESCE(s.net_sales,0)-COALESCE(r.refunds,0) net_revenue_inr, COALESCE(s.orders,0) orders
FROM sales s FULL JOIN ref r ON s.m=r.m AND s.region=r.region AND s.channel=r.channel;
