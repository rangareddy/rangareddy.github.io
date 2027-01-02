-- Question 71: Does Iceberg support multi-table transactions?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q071-two-table-gap.sql

CREATE NAMESPACE demo.mt;
CREATE TABLE demo.mt.order_headers (order_id BIGINT, customer STRING) USING iceberg;
CREATE TABLE demo.mt.order_lines   (order_id BIGINT, sku STRING, qty INT) USING iceberg;
INSERT INTO demo.mt.order_headers VALUES (1, 'asha');
INSERT INTO demo.mt.order_lines   VALUES (1, 'A-100', 2);
-- the next batch writes headers first, lines second: two commits
INSERT INTO demo.mt.order_headers VALUES (2, 'ravi');
SELECT h.order_id, h.customer, l.sku
FROM demo.mt.order_headers h LEFT JOIN demo.mt.order_lines l ON h.order_id = l.order_id ORDER BY h.order_id;
INSERT INTO demo.mt.order_lines VALUES (2, 'B-200', 1);
SELECT h.order_id, h.customer, l.sku
FROM demo.mt.order_headers h LEFT JOIN demo.mt.order_lines l ON h.order_id = l.order_id ORDER BY h.order_id;
SELECT 'headers' t, snapshot_id, operation FROM demo.mt.order_headers.snapshots
UNION ALL SELECT 'lines', snapshot_id, operation FROM demo.mt.order_lines.snapshots;
