-- Question 157: Which legacy Hive data types cause trouble in a migration?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q157-char-padding.sql

CREATE TABLE ch_src (id INT, code CHAR(5), name VARCHAR(5)) USING parquet LOCATION 'file:///tmp/ch_src';
INSERT INTO ch_src VALUES (1, 'ab', 'ab');
CREATE NAMESPACE demo.ct;
CREATE TABLE demo.ct.t (id INT, code STRING, name STRING) USING iceberg;
INSERT INTO demo.ct.t VALUES (2, 'ab', 'ab');
CALL demo.system.add_files(table => 'ct.t', source_table => '`parquet`.`/tmp/ch_src`');
SELECT id, length(code) AS code_len, concat('[', code, ']') AS code_txt FROM demo.ct.t ORDER BY id;
SELECT count(*) AS matches_ab FROM demo.ct.t WHERE code = 'ab';
SELECT count(*) AS matches_padded FROM demo.ct.t WHERE code = 'ab   ';
