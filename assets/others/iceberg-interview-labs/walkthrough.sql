-- Walkthrough
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh walkthrough.sql
-- End-to-end walkthrough: create, update, evolve, delete, roll back, compact, expire

CREATE NAMESPACE IF NOT EXISTS demo.shop;
DROP TABLE IF EXISTS demo.shop.orders PURGE;
CREATE TABLE demo.shop.orders (order_id BIGINT, customer_id BIGINT, amount DECIMAL(10,2), status STRING, order_ts TIMESTAMP) USING iceberg PARTITIONED BY (days(order_ts));
INSERT INTO demo.shop.orders SELECT id, id % 100, CAST(id % 500 AS DECIMAL(10,2)), 'NEW', TIMESTAMP '2026-11-01 00:00:00' + make_interval(0, 0, 0, CAST(id % 5 AS INT)) FROM range(1000);
ALTER TABLE demo.shop.orders CREATE TAG initial_load;
SELECT count(*) AS rows, count(DISTINCT order_ts) AS days FROM demo.shop.orders;
UPDATE demo.shop.orders SET status = 'PAID' WHERE customer_id < 10;
SELECT status, count(*) FROM demo.shop.orders GROUP BY status ORDER BY status;
ALTER TABLE demo.shop.orders ADD COLUMN channel STRING;
INSERT INTO demo.shop.orders VALUES (2001, 7, 25.00, 'NEW', TIMESTAMP '2026-11-06 09:00:00', 'web');
SELECT order_id, status, channel FROM demo.shop.orders WHERE order_id IN (1, 2001) ORDER BY order_id;
DELETE FROM demo.shop.orders WHERE amount = 0;
SELECT count(*) AS rows_after_cleanup FROM demo.shop.orders;
ALTER TABLE demo.shop.orders CREATE TAG before_mistake;
DELETE FROM demo.shop.orders WHERE status = 'PAID';
SELECT count(*) AS rows_after_mistake FROM demo.shop.orders;
CALL demo.system.set_current_snapshot(table => 'shop.orders', ref => 'before_mistake');
SELECT count(*) AS rows_after_rollback FROM demo.shop.orders;
SELECT operation, summary['added-records'] AS added, summary['deleted-records'] AS deleted, summary['total-records'] AS total FROM demo.shop.orders.snapshots ORDER BY committed_at;
SELECT is_current_ancestor, count(*) AS snapshots FROM demo.shop.orders.history GROUP BY is_current_ancestor ORDER BY is_current_ancestor;
SELECT count(*) AS rows_at_initial_load FROM demo.shop.orders VERSION AS OF 'initial_load';
SELECT count(*) AS data_files, round(avg(file_size_in_bytes)/1024,1) AS avg_kb FROM demo.shop.orders.files;
CALL demo.system.rewrite_data_files(table => 'shop.orders', options => map('min-input-files','2'));
SELECT count(*) AS data_files_after_compaction FROM demo.shop.orders.files;
CALL demo.system.expire_snapshots(table => 'shop.orders', older_than => TIMESTAMP '2030-01-01 00:00:00', retain_last => 1);
SELECT count(*) AS snapshots_after_expiry FROM demo.shop.orders.snapshots;
