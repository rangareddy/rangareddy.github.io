-- Question 78: What are orphan files, and how do you remove them?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q078-orphan-files.sql
-- Part 1 of 2: create the table. Between the parts, copy a data file to orphan.parquet in its data folder and set its modification time back three days (for example touch -t 202611290000 on the copy; the warehouse is /tmp/iceberg-labs)

CREATE NAMESPACE demo.c2;
CREATE TABLE demo.c2.t (id BIGINT) USING iceberg;
INSERT INTO demo.c2.t VALUES (1),(2);
