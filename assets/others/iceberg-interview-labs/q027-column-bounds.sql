-- Question 27: What column statistics does Iceberg keep, and what limits them?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q027-column-bounds.sql

CREATE NAMESPACE demo.b5;
CREATE TABLE demo.b5.s (id BIGINT, name STRING) USING iceberg;
INSERT INTO demo.b5.s VALUES (1, 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'), (2, 'abcdefghijklmnopqrstuvwxyz0123456789');
SELECT readable_metrics.name.lower_bound AS lo, readable_metrics.name.upper_bound AS hi, readable_metrics.id.lower_bound AS id_lo, readable_metrics.id.upper_bound AS id_hi, readable_metrics.name.value_count AS n FROM demo.b5.s.files;
