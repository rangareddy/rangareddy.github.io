-- Question 61: What is row lineage?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q061-row-lineage.sql

CREATE NAMESPACE demo.b5;
CREATE TABLE demo.b5.rl (id BIGINT, v STRING) USING iceberg TBLPROPERTIES ('format-version'='3');
INSERT INTO demo.b5.rl VALUES (1,'a'),(2,'b');
SELECT id, v, _row_id, _last_updated_sequence_number FROM demo.b5.rl ORDER BY id;
UPDATE demo.b5.rl SET v = 'B' WHERE id = 2;
SELECT id, v, _row_id, _last_updated_sequence_number FROM demo.b5.rl ORDER BY id;
