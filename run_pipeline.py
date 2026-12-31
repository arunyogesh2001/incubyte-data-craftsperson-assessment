import duckdb, pathlib
con=duckdb.connect('brewcraft.duckdb')
for f in sorted(pathlib.Path('sql').glob('*.sql')):
    print('running',f); con.execute(f.read_text())
for t in ['reporting.fact_sales','reporting.fact_refunds']:
    print(t, con.execute(f'SELECT count(*) FROM {t}').fetchone()[0])
