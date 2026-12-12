-- Question 60: How do you upgrade the format version?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q060-format-upgrade-and-stats.sql
-- Also covers question 193; the last query is expected to fail

CREATE NAMESPACE demo.d1;
CREATE TABLE demo.d1.t (id BIGINT, v STRING) USING iceberg;
INSERT INTO demo.d1.t SELECT id, 'x' FROM range(1000);
INSERT INTO demo.d1.t SELECT id + 1000, 'y' FROM range(1000);
SELECT count(*) AS files_before FROM demo.d1.t.files;
ALTER TABLE demo.d1.t SET TBLPROPERTIES ('format-version'='3');
SELECT count(*) AS files_after FROM demo.d1.t.files;
SELECT count(*) AS snapshots FROM demo.d1.t.snapshots;
SELECT count(*) AS metadata_versions FROM demo.d1.t.metadata_log_entries;
CALL demo.system.compute_table_stats(table => 'd1.t');
SELECT snapshot_id IS NOT NULL AS has_snap, regexp_extract(path, '[.]([a-z]+)$', 1) AS ext, file_size_in_bytes > 0 AS sized FROM demo.d1.t.statistics;
