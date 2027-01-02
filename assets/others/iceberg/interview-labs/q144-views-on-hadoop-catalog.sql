-- Question 144: What are Iceberg views?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q144-views-on-hadoop-catalog.sql
-- Expected to fail: the Hadoop catalog has no view support

CREATE NAMESPACE demo.vw;
CREATE TABLE demo.vw.t (id BIGINT, v STRING) USING iceberg;
CREATE VIEW demo.vw.v1 AS SELECT id FROM demo.vw.t;
