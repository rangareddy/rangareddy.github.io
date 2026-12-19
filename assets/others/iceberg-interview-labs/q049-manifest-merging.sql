-- Question 49: What is the difference between a fast append and a merge append?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q049-manifest-merging.sql

CREATE NAMESPACE demo.b5;
CREATE TABLE demo.b5.ma (id BIGINT) USING iceberg TBLPROPERTIES ('commit.manifest.min-count-to-merge'='3');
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
SELECT 'min-count-to-merge=3' AS t, count(*) AS manifests FROM demo.b5.ma.manifests UNION ALL SELECT 'default (100)', count(*) FROM demo.b5.fa.manifests;
