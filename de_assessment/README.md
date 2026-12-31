# DE Assessment — Member pipeline (AUS/USA/IND)
Deliverables from email: raw/staging/country target DDL, Age + Stale_Member (>90 days since Flight_Date),
latest-record-wins country split, JSON redemption flattening + join design, validations.
**Source files were named in the email (DE_Assessment_file.pdf, AUS.xlsx, USA.csv, IND.csv) but no links/attachments
were present**, so `data/` holds a small synthetic sample matching the described schema (incl. moved-country member,
stale member, bad rows) to prove the pipeline end-to-end. Swap in real files: same column names, rerun.
Snowflake DDL: sql/01_ddl_snowflake.sql. Runnable equivalent: python/pipeline.py (DuckDB), tests: tests/test_pipeline.py.
Design: raw landing (all VARCHAR + load metadata) -> staging typed/deduped with derived Age/Stale_Member ->
latest record per member wins -> per-country targets (members_aus/usa/ind). JSON feed flattened to
redemptions_flat, joined to member profile on member_id (left join, orphan redemptions quarantined).
