# Incubyte Data Craftsperson Assessment — Arun Yogesh M

Two assessments received 31 Dec 2026: **DA (Brewcraft)** and **DE (member pipeline)**.
AI tools were used intentionally as instructed; see `docs/ai_log.md` for what was kept, corrected and checked.

## DA — Brewcraft (DuckDB SQL)
Rebuild from clean database:
```bash
pip install duckdb
python3 run_pipeline.py
```
Scripts: `sql/01_raw.sql` (raw unchanged) → `02_staging.sql` (cleaning, every fix documented) →
`03_reporting.sql` (fact_sales line grain, fact_refunds, dims) → `04_analysis.sql` (CFO answers).
Join key: `(source_system, order_id)` — order IDs overlap across web/marketplace, never join on order_id alone.
Outputs in `outputs/`, data-quality log in `docs/data_quality_log.md`, CFO memo in `docs/cfo_memo.md`,
code review in `docs/code_review.md`, Power BI DAX/RLS/Power Query in `powerbi/`.

## DE — Member pipeline
`de_assessment/` — Snowflake DDL + runnable DuckDB/Python equivalent, JSON flattening, validations, tests.
Note: DE source files (DE_Assessment_file.pdf, AUS.xlsx, USA.csv, IND.csv) were named in the email but
no links/attachments were present, so a clearly-labelled synthetic sample matching the described schema is used.
