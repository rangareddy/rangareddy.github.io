-- Question 30: What is a table sort order, and how does it help?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q030-sort-order.sql

CREATE NAMESPACE demo.b5;
CREATE TABLE demo.b5.u (id BIGINT, customer BIGINT, payload STRING) USING iceberg TBLPROPERTIES ('write.distribution-mode'='none','write.target-file-size-bytes'='400000');
CREATE TABLE demo.b5.o (id BIGINT, customer BIGINT, payload STRING) USING iceberg TBLPROPERTIES ('write.target-file-size-bytes'='400000');
ALTER TABLE demo.b5.o WRITE ORDERED BY customer;
CREATE VIEW src AS SELECT id, (id * 7919) % 1000 AS customer, sha2(cast(id AS STRING), 256) AS payload FROM range(40000);
INSERT INTO demo.b5.u SELECT * FROM src;
INSERT INTO demo.b5.o SELECT * FROM src;
SELECT 'unsorted' AS t, count(*) AS files, round(avg(readable_metrics.customer.upper_bound - readable_metrics.customer.lower_bound)) AS avg_range FROM demo.b5.u.files
UNION ALL SELECT 'sorted', count(*), round(avg(readable_metrics.customer.upper_bound - readable_metrics.customer.lower_bound)) FROM demo.b5.o.files;
SELECT substring_index(file_path,'/',-1) AS f, readable_metrics.customer.lower_bound AS lo, readable_metrics.customer.upper_bound AS hi FROM demo.b5.o.files ORDER BY lo;
