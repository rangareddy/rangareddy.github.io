-- Question 21: Why does Iceberg not need to list directories?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q021-no-directory-listing.sql

CREATE NAMESPACE demo.ls;
CREATE TABLE demo.ls.orders (order_id BIGINT, amount INT, order_ts TIMESTAMP) USING iceberg PARTITIONED BY (days(order_ts));
INSERT INTO demo.ls.orders SELECT id, CAST(id AS INT), TIMESTAMP '2026-11-01 10:00:00' + make_interval(0,0,0,CAST(id % 3 AS INT),0,0,0) FROM range(30);
SELECT substring_index(file_path, '/', -1) AS file, partition.order_ts_day AS day, record_count AS rows, readable_metrics.amount.lower_bound AS min_amount, readable_metrics.amount.upper_bound AS max_amount FROM demo.ls.orders.files ORDER BY day;
EXPLAIN SELECT * FROM demo.ls.orders WHERE order_ts >= TIMESTAMP '2026-11-02 00:00:00' AND order_ts < TIMESTAMP '2026-11-03 00:00:00' AND amount > 28;
