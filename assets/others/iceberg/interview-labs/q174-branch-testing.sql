-- Question 174: How do you test pipeline changes against production-sized Iceberg data safely?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q174-branch-testing.sql

CREATE NAMESPACE demo.br;
CREATE TABLE demo.br.orders (order_id BIGINT, amount INT) USING iceberg TBLPROPERTIES ('write.wap.enabled'='true');
INSERT INTO demo.br.orders SELECT id, 10 FROM range(100);
ALTER TABLE demo.br.orders CREATE BRANCH test_run RETAIN 3 DAYS;
-- the changed pipeline writes to the branch only
INSERT INTO demo.br.orders.branch_test_run SELECT id + 1000, 99 FROM range(50);
DELETE FROM demo.br.orders.branch_test_run WHERE order_id < 10;
SELECT 'main' ref, count(*) rows, sum(amount) total FROM demo.br.orders
UNION ALL SELECT 'test_run', count(*), sum(amount) FROM demo.br.orders VERSION AS OF 'test_run';
SELECT name, type FROM demo.br.orders.refs ORDER BY name;
-- discard the experiment
ALTER TABLE demo.br.orders DROP BRANCH test_run;
SELECT name FROM demo.br.orders.refs;
SELECT count(*) AS main_rows FROM demo.br.orders;
