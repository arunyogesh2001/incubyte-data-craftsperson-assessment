import duckdb, subprocess, pathlib, os
os.chdir(pathlib.Path(__file__).parent.parent)
subprocess.check_call(['python3','run_pipeline.py'])
c=duckdb.connect('brewcraft.duckdb',read_only=True)
def one(s): return c.execute(s).fetchone()[0]
assert one("SELECT count(*) FROM (SELECT channel,order_id,line_id,count(*) n FROM reporting.fact_sales GROUP BY ALL HAVING n>1)")==0, "sales grain duplicate"
assert one("SELECT count(*) FROM reporting.fact_sales WHERE net_sales_inr IS NULL OR quantity<=0")==0
assert one("SELECT count(*) FROM reporting.fact_sales WHERE currency<>'INR' AND (fx_rate IS NULL OR fx_rate<10)")==0, "FX missing/inverted"
assert one("SELECT count(*) FROM reporting.fact_refunds r WHERE NOT EXISTS (SELECT 1 FROM staging.valid_orders o WHERE o.source_system=r.channel AND o.order_id=r.order_id)")==0
assert abs(one("SELECT sum(net_revenue_inr) FROM reporting.monthly_net_revenue WHERE month_start>='2025-04-01'")-21625179)<2
print("ALL TESTS PASSED")
