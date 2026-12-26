-- Question 28: How do you choose a partitioning scheme?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q028-partition-scheme.sql

CREATE NAMESPACE demo.pt;
CREATE TABLE demo.pt.by_day  (id BIGINT, ts TIMESTAMP, v STRING) USING iceberg PARTITIONED BY (days(ts));
CREATE TABLE demo.pt.by_hour (id BIGINT, ts TIMESTAMP, v STRING) USING iceberg PARTITIONED BY (hours(ts));
CREATE VIEW src AS SELECT id, TIMESTAMP '2026-11-01 00:00:00' + make_interval(0,0,0,0,0,0,CAST(id*129 AS DECIMAL(18,6))) AS ts, 'x' AS v FROM range(20000);
INSERT INTO demo.pt.by_day  SELECT * FROM src;
INSERT INTO demo.pt.by_hour SELECT * FROM src;
SELECT min(ts), max(ts) FROM src;
SELECT 'by_day' t, count(*) files, count(DISTINCT partition) partitions, round(avg(file_size_in_bytes)/1024,1) avg_kb FROM demo.pt.by_day.files
UNION ALL SELECT 'by_hour', count(*), count(DISTINCT partition), round(avg(file_size_in_bytes)/1024,1) FROM demo.pt.by_hour.files;
