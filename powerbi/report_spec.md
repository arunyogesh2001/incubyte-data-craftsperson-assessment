# Power BI report (build in Power BI Desktop from outputs/*.csv; .pbix requires Windows Power BI Desktop)
Model: dim_date (marked date table, Apr-Mar FY) -> fact_sales[order_date], fact_refunds[return_date] (role-playing, inactive 2nd),
dim_region/dim_customer/dim_product -> both facts, targets_fy26 on region+month_start.
Page 1 CFO: KPI cards Net Revenue/Orders/AOV/Return Rate/YoY/Target Attainment; monthly Net Revenue vs Target by region; region table.
Page 2: channel YoY, category/product return rate, defective-reason trend.
DAX: measures.dax. RLS: rls_roles.dax. Targets: power_query_targets.m.
