-- Question 80: Why do metadata files pile up, and how do you stop it?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q080-metadata-cleanup-and-object-storage-paths.sql
-- Also covers question 103

CREATE NAMESPACE demo.c3;
CREATE TABLE demo.c3.keep (id BIGINT) USING iceberg;
CREATE TABLE demo.c3.clean (id BIGINT) USING iceberg TBLPROPERTIES ('write.metadata.delete-after-commit.enabled'='true','write.metadata.previous-versions-max'='3');
INSERT INTO demo.c3.keep VALUES (0);
INSERT INTO demo.c3.clean VALUES (0);
INSERT INTO demo.c3.keep VALUES (1);
INSERT INTO demo.c3.clean VALUES (1);
INSERT INTO demo.c3.keep VALUES (2);
INSERT INTO demo.c3.clean VALUES (2);
INSERT INTO demo.c3.keep VALUES (3);
INSERT INTO demo.c3.clean VALUES (3);
INSERT INTO demo.c3.keep VALUES (4);
INSERT INTO demo.c3.clean VALUES (4);
INSERT INTO demo.c3.keep VALUES (5);
INSERT INTO demo.c3.clean VALUES (5);
INSERT INTO demo.c3.keep VALUES (6);
INSERT INTO demo.c3.clean VALUES (6);
INSERT INTO demo.c3.keep VALUES (7);
INSERT INTO demo.c3.clean VALUES (7);
CREATE TABLE demo.c3.os (id BIGINT) USING iceberg TBLPROPERTIES ('write.object-storage.enabled'='true');
INSERT INTO demo.c3.os VALUES (1);
SELECT file_path FROM demo.c3.os.files;
