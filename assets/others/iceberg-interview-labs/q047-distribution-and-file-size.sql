-- Question 47: What are the write distribution modes?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q047-distribution-and-file-size.sql
-- Also covers question 48. Slow: allow a few minutes

CREATE NAMESPACE demo.b5;
CREATE TABLE demo.b5.dn (id BIGINT, ts TIMESTAMP, payload STRING) USING iceberg PARTITIONED BY (days(ts)) TBLPROPERTIES ('write.distribution-mode'='none');
CREATE TABLE demo.b5.dh (id BIGINT, ts TIMESTAMP, payload STRING) USING iceberg PARTITIONED BY (days(ts)) TBLPROPERTIES ('write.distribution-mode'='hash');
CREATE VIEW src AS SELECT /*+ REPARTITION(8) */ id, TIMESTAMP '2026-11-01 00:00:00' + make_interval(0,0,0,CAST(id % 3 AS INT),0,0,0) AS ts, 'p' AS payload FROM range(30000);
INSERT INTO demo.b5.dn SELECT * FROM src;
INSERT INTO demo.b5.dh SELECT * FROM src;
SELECT 'none' AS mode, count(*) AS files, count(DISTINCT partition) AS partitions, round(avg(record_count)) AS avg_rows FROM demo.b5.dn.files
UNION ALL SELECT 'hash', count(*), count(DISTINCT partition), round(avg(record_count)) FROM demo.b5.dh.files;
-- Q48 target file size
CREATE TABLE demo.b5.fs (id BIGINT, payload STRING) USING iceberg TBLPROPERTIES ('write.target-file-size-bytes'='100000');
INSERT INTO demo.b5.fs SELECT /*+ REPARTITION(1) */ id, sha2(cast(id AS STRING), 256) FROM range(20000);
SELECT count(*) AS files, round(avg(file_size_in_bytes)/1000) AS avg_kb, max(file_size_in_bytes) AS max_bytes FROM demo.b5.fs.files;
-- Q49 merge append
CREATE TABLE demo.b5.ma (id BIGINT) USING iceberg TBLPROPERTIES ('commit.manifest.min-count-to-merge'='5');
CREATE TABLE demo.b5.fa (id BIGINT) USING iceberg;
INSERT INTO demo.b5.ma VALUES (0);
INSERT INTO demo.b5.fa VALUES (0);
INSERT INTO demo.b5.ma VALUES (1);
INSERT INTO demo.b5.fa VALUES (1);
INSERT INTO demo.b5.ma VALUES (2);
INSERT INTO demo.b5.fa VALUES (2);
INSERT INTO demo.b5.ma VALUES (3);
INSERT INTO demo.b5.fa VALUES (3);
INSERT INTO demo.b5.ma VALUES (4);
INSERT INTO demo.b5.fa VALUES (4);
INSERT INTO demo.b5.ma VALUES (5);
INSERT INTO demo.b5.fa VALUES (5);
INSERT INTO demo.b5.ma VALUES (6);
INSERT INTO demo.b5.fa VALUES (6);
INSERT INTO demo.b5.ma VALUES (7);
INSERT INTO demo.b5.fa VALUES (7);
INSERT INTO demo.b5.ma VALUES (8);
INSERT INTO demo.b5.fa VALUES (8);
INSERT INTO demo.b5.ma VALUES (9);
INSERT INTO demo.b5.fa VALUES (9);
INSERT INTO demo.b5.ma VALUES (10);
INSERT INTO demo.b5.fa VALUES (10);
INSERT INTO demo.b5.ma VALUES (11);
INSERT INTO demo.b5.fa VALUES (11);
SELECT 'min-count-to-merge=5' AS t, count(*) AS manifests FROM demo.b5.ma.manifests UNION ALL SELECT 'default (100)', count(*) FROM demo.b5.fa.manifests;
