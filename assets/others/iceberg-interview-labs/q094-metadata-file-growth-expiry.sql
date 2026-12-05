-- Question 94: Commit latency has suddenly increased. What do you investigate?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q094-metadata-file-growth-expiry.sql
-- Part 2 of 2: expire and commit once more (do not wipe the warehouse between the two)

CALL demo.system.expire_snapshots(table => 'ml.t', older_than => TIMESTAMP '2030-01-01 00:00:00', retain_last => 1);
INSERT INTO demo.ml.t VALUES (999);
SELECT count(*) AS snapshots FROM demo.ml.t.snapshots;
