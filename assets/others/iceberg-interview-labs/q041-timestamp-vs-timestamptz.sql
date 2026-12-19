-- Question 41: What is the difference between timestamp and timestamptz, and how do time zones affect partitioning?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q041-timestamp-vs-timestamptz.sql
-- Run once with --conf spark.sql.session.timeZone=UTC and once with Asia/Kolkata

CREATE NAMESPACE demo.tz;
CREATE TABLE demo.tz.t (id INT, ts_ltz TIMESTAMP, ts_ntz TIMESTAMP_NTZ) USING iceberg PARTITIONED BY (days(ts_ltz));
DESCRIBE demo.tz.t;
INSERT INTO demo.tz.t VALUES (1, TIMESTAMP '2026-11-02 02:00:00', TIMESTAMP_NTZ '2026-11-02 02:00:00');
SELECT partition FROM demo.tz.t.partitions;
SELECT id, ts_ltz, ts_ntz FROM demo.tz.t;
