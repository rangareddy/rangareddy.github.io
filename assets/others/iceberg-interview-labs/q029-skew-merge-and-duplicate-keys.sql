-- Question 29: One customer produces half of all events. How do you partition?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q029-skew-merge-and-duplicate-keys.sql
-- Also covers questions 52 and 70

CREATE NAMESPACE demo.c1;
-- Q29 skew
CREATE TABLE demo.c1.bycust (id BIGINT, customer BIGINT, ts TIMESTAMP) USING iceberg PARTITIONED BY (bucket(8, customer));
CREATE TABLE demo.c1.byid   (id BIGINT, customer BIGINT, ts TIMESTAMP) USING iceberg PARTITIONED BY (bucket(8, id));
CREATE VIEW ev AS SELECT id, CASE WHEN id % 2 = 0 THEN 7 ELSE id % 500 END AS customer, current_timestamp() AS ts FROM range(20000);
INSERT INTO demo.c1.bycust SELECT * FROM ev;
INSERT INTO demo.c1.byid SELECT * FROM ev;
SELECT 'bucket(customer)' AS t, max(record_count) AS biggest, min(record_count) AS smallest FROM demo.c1.bycust.partitions
UNION ALL SELECT 'bucket(id)', max(record_count), min(record_count) FROM demo.c1.byid.partitions;
-- Q52 merge vs delete+insert
CREATE TABLE demo.c1.m (id BIGINT, v STRING) USING iceberg;
INSERT INTO demo.c1.m VALUES (1,'old'),(2,'old');
CREATE TABLE demo.c1.d (id BIGINT, v STRING) USING iceberg;
INSERT INTO demo.c1.d VALUES (1,'old'),(2,'old');
MERGE INTO demo.c1.m t USING (SELECT 1L AS id, 'new' AS v) s ON t.id = s.id WHEN MATCHED THEN UPDATE SET t.v = s.v WHEN NOT MATCHED THEN INSERT *;
DELETE FROM demo.c1.d WHERE id = 1;
INSERT INTO demo.c1.d VALUES (1,'new');
SELECT 'merge' AS how, count(*) AS snapshots_after_load FROM demo.c1.m.snapshots
UNION ALL SELECT 'delete + insert', count(*) FROM demo.c1.d.snapshots;
-- Q70 duplicate keys
CREATE TABLE demo.c1.k (id BIGINT, v STRING) USING iceberg;
INSERT INTO demo.c1.k VALUES (1,'first');
INSERT INTO demo.c1.k VALUES (1,'second');
SELECT id, v FROM demo.c1.k ORDER BY v;
MERGE INTO demo.c1.k t USING (SELECT 2L AS id, 'only' AS v) s ON t.id = s.id WHEN NOT MATCHED THEN INSERT *;
MERGE INTO demo.c1.k t USING (SELECT 2L AS id, 'again' AS v) s ON t.id = s.id WHEN NOT MATCHED THEN INSERT *;
SELECT count(*) AS rows_for_key_2 FROM demo.c1.k WHERE id = 2;
