-- Raw layer: files loaded unchanged (all VARCHAR to preserve source exactly)
CREATE SCHEMA IF NOT EXISTS raw; CREATE SCHEMA IF NOT EXISTS staging; CREATE SCHEMA IF NOT EXISTS reporting;
CREATE OR REPLACE TABLE raw.customers AS SELECT * FROM read_csv('data_raw/customers.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE raw.products AS SELECT * FROM read_csv('data_raw/products.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE raw.orders_web AS SELECT * FROM read_csv('data_raw/orders_web.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE raw.orders_marketplace AS SELECT * FROM read_csv('data_raw/orders_marketplace.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE raw.order_items AS SELECT * FROM read_csv('data_raw/order_items.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE raw.returns AS SELECT * FROM read_csv('data_raw/returns.csv', header=true, all_varchar=true);
CREATE OR REPLACE TABLE raw.fx_rates AS SELECT * FROM read_csv('data_raw/fx_rates.csv', header=true, all_varchar=true);
