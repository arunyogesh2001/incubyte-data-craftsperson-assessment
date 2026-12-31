# Part D3 — AI Log
AI (Muse) used intentionally as instructed. Candidate directed scope, definitions and decisions; every number below was re-derived from queries, not taken from AI prose.
| Where | Kept | Corrected / checked |
|---|---|---|
|Profiling scripts|Pandas value-counts, anti-joins, header-vs-line reconciliation|Verified counts in DuckDB; AI initially missed marketplace pence headers — caught by reconciliation query|
|SQL model|Layered raw/staging/reporting design|Fixed DuckDB dialect errors by running pipeline; grain/FX tests added|
|FX handling|As-of join design|Checked inverted GBP by range query before inverting; zero-rate carry-forward documented|
|Memo numbers|Structure only|All figures from reporting.monthly_net_revenue output; totals cross-footed region=channel=₹2,16,25,179|
|DAX/RLS|Measure patterns|Checked against Finance definitions (AOV/return-rate denominators)|
