-- Question 2: What are the key features of Apache Iceberg?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q002-key-features.sql

CREATE NAMESPACE demo.kf;
CREATE TABLE demo.kf.orders (order_id BIGINT, amount DECIMAL(10,2), order_ts TIMESTAMP) USING iceberg PARTITIONED BY (days(order_ts));
INSERT INTO demo.kf.orders VALUES (1, 10.00, TIMESTAMP '2026-11-01 09:00:00'), (2, 20.00, TIMESTAMP '2026-11-02 09:00:00');
ALTER TABLE demo.kf.orders CREATE TAG after_load;
ALTER TABLE demo.kf.orders ADD COLUMN channel STRING;
ALTER TABLE demo.kf.orders RENAME COLUMN amount TO total;
INSERT INTO demo.kf.orders VALUES (3, 30.00, TIMESTAMP '2026-11-03 09:00:00', 'web');
SELECT * FROM demo.kf.orders ORDER BY order_id;
SELECT snapshot_id, operation FROM demo.kf.orders.snapshots ORDER BY committed_at;
SELECT * FROM demo.kf.orders VERSION AS OF 'after_load' ORDER BY order_id;
SELECT count(*) AS rows_on_day2 FROM demo.kf.orders WHERE order_ts >= TIMESTAMP '2026-11-02 00:00:00' AND order_ts < TIMESTAMP '2026-11-03 00:00:00';
SELECT count(*) AS data_files FROM demo.kf.orders.files;
