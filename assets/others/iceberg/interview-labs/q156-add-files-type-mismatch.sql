-- Question 156: Why can add_files return wrong query results, and how do you guard against it?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q156-add-files-type-mismatch.sql

CREATE NAMESPACE demo.af;
-- source files written outside Iceberg, with a column the table does not have and a different type
CREATE TABLE demo.af.target (id BIGINT, amount DECIMAL(10,2), status STRING) USING iceberg;
CREATE TABLE ext_ok  USING parquet LOCATION 'file:///tmp/ext_ok'  AS SELECT id, CAST(id AS DECIMAL(10,2)) AS amount, 'N' AS status FROM range(5);
CREATE TABLE ext_bad USING parquet LOCATION 'file:///tmp/ext_bad' AS SELECT id, CAST(id AS DOUBLE) AS amount, 'N' AS status FROM range(5);
CALL demo.system.add_files(table => 'af.target', source_table => '`parquet`.`/tmp/ext_ok`');
SELECT count(*) FROM demo.af.target;
CALL demo.system.add_files(table => 'af.target', source_table => '`parquet`.`/tmp/ext_bad`');
SELECT count(*) FROM demo.af.target;
SELECT sum(amount) FROM demo.af.target;
SELECT count(*) FROM demo.af.target WHERE amount > 2;
