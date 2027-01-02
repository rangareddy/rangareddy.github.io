-- Question 6: Which file formats can an Iceberg table use?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q006-formats-v3-deletes-metrics.sql
-- Also covers questions 62 and 98

CREATE NAMESPACE demo.q;
-- Q6 file formats
CREATE TABLE demo.q.f_orc (id BIGINT, v STRING) USING iceberg TBLPROPERTIES ('write.format.default'='orc');
CREATE TABLE demo.q.f_pq  (id BIGINT, v STRING) USING iceberg;
INSERT INTO demo.q.f_orc VALUES (1,'a'),(2,'b');
INSERT INTO demo.q.f_pq  VALUES (1,'a'),(2,'b');
SELECT 'f_orc' t, file_format, record_count FROM demo.q.f_orc.files UNION ALL SELECT 'f_pq', file_format, record_count FROM demo.q.f_pq.files;
-- Q62 v3 deletion vectors vs v2 position deletes
CREATE TABLE demo.q.v2 (id BIGINT, v STRING) USING iceberg TBLPROPERTIES ('format-version'='2','write.delete.mode'='merge-on-read');
CREATE TABLE demo.q.v3 (id BIGINT, v STRING) USING iceberg TBLPROPERTIES ('format-version'='3','write.delete.mode'='merge-on-read');
INSERT INTO demo.q.v2 SELECT id, 'x' FROM range(10);
INSERT INTO demo.q.v3 SELECT id, 'x' FROM range(10);
DELETE FROM demo.q.v2 WHERE id = 3;
DELETE FROM demo.q.v3 WHERE id = 3;
SELECT 'v2' t, content, file_format, record_count FROM demo.q.v2.delete_files UNION ALL SELECT 'v3', content, file_format, record_count FROM demo.q.v3.delete_files;
-- Q98 metrics
CREATE TABLE demo.q.m_default (id BIGINT, c1 BIGINT, c2 BIGINT) USING iceberg TBLPROPERTIES ('write.metadata.metrics.default'='none');
CREATE TABLE demo.q.m_col (id BIGINT, c1 BIGINT, c2 BIGINT) USING iceberg TBLPROPERTIES ('write.metadata.metrics.default'='none','write.metadata.metrics.column.c2'='full');
INSERT INTO demo.q.m_default SELECT id, id, id FROM range(100);
INSERT INTO demo.q.m_col SELECT id, id, id FROM range(100);
SELECT 'none' t, readable_metrics.c1.lower_bound c1_min, readable_metrics.c1.upper_bound c1_max, readable_metrics.c2.lower_bound c2_min, readable_metrics.c2.upper_bound c2_max FROM demo.q.m_default.files UNION ALL SELECT 'c2 full', readable_metrics.c1.lower_bound, readable_metrics.c1.upper_bound, readable_metrics.c2.lower_bound, readable_metrics.c2.upper_bound FROM demo.q.m_col.files;
