-- Question 11: What is the difference between a manifest and a manifest list?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q011-manifests-and-snapshots.sql
-- Also shows which files a copy-on-write UPDATE replaces (question 12)

CREATE NAMESPACE demo.b5;
CREATE TABLE demo.b5.t (id BIGINT, status STRING) USING iceberg;
INSERT INTO demo.b5.t VALUES (1,'a'),(2,'b');
INSERT INTO demo.b5.t VALUES (3,'c');
SELECT snapshot_id, substring_index(manifest_list,'/',-1) AS manifest_list FROM demo.b5.t.snapshots ORDER BY committed_at;
SELECT substring_index(path,'/',-1) AS manifest, added_snapshot_id, added_data_files_count AS added FROM demo.b5.t.manifests ORDER BY added_snapshot_id;
-- Q12 copy-on-write update: which files change
SELECT substring_index(file_path,'/',-1) AS f, record_count FROM demo.b5.t.files ORDER BY file_path;
UPDATE demo.b5.t SET status = 'z' WHERE id = 3;
SELECT substring_index(file_path,'/',-1) AS f, record_count FROM demo.b5.t.files ORDER BY file_path;
SELECT snapshot_id, operation FROM demo.b5.t.snapshots ORDER BY committed_at;
