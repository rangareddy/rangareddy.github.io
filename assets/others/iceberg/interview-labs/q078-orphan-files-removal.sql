-- Question 78: What are orphan files, and how do you remove them?
-- Verified on Spark 3.5.9 with Iceberg 1.12.0. Run with ./run-sql.sh q078-orphan-files-removal.sql
-- Part 2 of 2

CALL demo.system.remove_orphan_files(table => 'c2.t', older_than => TIMESTAMP '2026-11-30 00:00:00', dry_run => true);
CALL demo.system.remove_orphan_files(table => 'c2.t', older_than => TIMESTAMP '2026-11-30 00:00:00');
