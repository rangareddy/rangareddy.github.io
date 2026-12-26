-- Question 182: Storage and compute costs for the lakehouse doubled. Where do you look?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q182-live-vs-reachable-storage.sql

CREATE NAMESPACE demo.co;
CREATE TABLE demo.co.t (id BIGINT, payload STRING) USING iceberg;
INSERT INTO demo.co.t SELECT id, repeat('x', 400) FROM range(5000);
UPDATE demo.co.t SET payload = repeat('y', 400) WHERE id % 2 = 0;
UPDATE demo.co.t SET payload = repeat('z', 400) WHERE id % 3 = 0;
SELECT 'live' AS what, count(*) AS files, sum(file_size_in_bytes) AS bytes FROM demo.co.t.files
UNION ALL SELECT 'all snapshots', count(DISTINCT file_path), sum(file_size_in_bytes) FROM (SELECT DISTINCT file_path, file_size_in_bytes FROM demo.co.t.all_files);
SELECT count(*) AS snapshots FROM demo.co.t.snapshots;
CALL demo.system.expire_snapshots(table => 'co.t', older_than => TIMESTAMP '2030-01-01 00:00:00', retain_last => 1);
SELECT 'live' AS what, count(*) AS files, sum(file_size_in_bytes) AS bytes FROM demo.co.t.files
UNION ALL SELECT 'all snapshots', count(*), sum(file_size_in_bytes) FROM (SELECT DISTINCT file_path, file_size_in_bytes FROM demo.co.t.all_files);
