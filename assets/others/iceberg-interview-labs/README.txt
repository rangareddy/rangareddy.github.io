Apache Iceberg interview questions: lab scripts

One script per example that prints output in the post. Each script builds its own tables.
Spark 3.5.9, Iceberg 1.12.0, Java 17. Run SQL with ./run-sql.sh <file>.sql and Python with ./run-py.sh.
The Python scripts are saved with a .py.txt extension so the site can serve them; rename to .py first.

File | Question
----------------------------------------
q002-key-features.sql | 2: What are the key features of Apache Iceberg?
q006-formats-v3-deletes-metrics.sql | 6: Which file formats can an Iceberg table use? (Also covers questions 62 and 98)
q011-manifests-and-snapshots.sql | 11: What is the difference between a manifest and a manifest list? (Also shows which files a copy-on-write UPDATE replaces (question 12))
q021-no-directory-listing.sql | 21: Why does Iceberg not need to list directories?
q024-drop-table-and-snapshot-properties.py.txt | 24: What is the difference between DROP TABLE and DROP TABLE PURGE?
q027-column-bounds.sql | 27: What column statistics does Iceberg keep, and what limits them?
q028-partition-scheme.sql | 28: How do you choose a partitioning scheme?
q029-skew-merge-and-duplicate-keys.sql | 29: One customer produces half of all events. How do you partition? (Also covers questions 52 and 70)
q030-sort-order.sql | 30: What is a table sort order, and how does it help?
q041-timestamp-vs-timestamptz.sql | 41: What is the difference between timestamp and timestamptz, and how do time zones affect partitioning? (Run once with --conf spark.sql.session.timeZone=UTC and once with Asia/Kolkata)
q045-schema-change-during-write.py.txt | 45: What happens if the schema changes while a job is writing?
q047-distribution-and-file-size.sql | 47: What are the write distribution modes? (Also covers question 48. Slow: allow a few minutes)
q049-manifest-merging.sql | 49: What is the difference between a fast append and a merge append?
q060-format-upgrade-and-stats.sql | 60: How do you upgrade the format version? (Also covers question 193; the last query is expected to fail)
q061-row-lineage.sql | 61: What is row lineage?
q066-isolation-levels.py.txt | 66: What isolation levels do row-level operations offer?
q067-commit-retries.py.txt | 67: Twenty jobs append to one table and some fail with CommitFailedException. How do you fix it?
q071-two-table-gap.sql | 71: Does Iceberg support multi-table transactions?
q074-small-files.sql | 74: Why are small files a problem?
q078-orphan-files-removal.sql | 78: What are orphan files, and how do you remove them? (Part 2 of 2)
q078-orphan-files.sql | 78: What are orphan files, and how do you remove them? (Part 1 of 2: create the table. Between the parts, copy a data file to orphan.parquet in its data folder and set its modification time back three days)
q080-metadata-cleanup-and-object-storage-paths.sql | 80: Why do metadata files pile up, and how do you stop it? (Also covers question 103)
q082-compaction-vs-update.py.txt | 82: How do you run compaction alongside active writers, such as continuous streaming upserts?
q094-metadata-file-growth-expiry.sql | 94: Commit latency has suddenly increased. What do you investigate? (Part 2 of 2: expire and commit once more (do not wipe the warehouse between the two))
q094-metadata-file-growth.sql | 94: Commit latency has suddenly increased. What do you investigate? (Part 1 of 2: 150 commits. Then run the next file against the same warehouse)
q108-streaming-read.py.txt | 108: Can you stream from an Iceberg table?
q144-views-on-hadoop-catalog.sql | 144: What are Iceberg views? (Expected to fail: the Hadoop catalog has no view support)
q156-add-files-type-mismatch.sql | 156: Why can add_files return wrong query results, and how do you guard against it?
q157-char-padding.sql | 157: Which legacy Hive data types cause trouble in a migration?
q174-branch-testing.sql | 174: How do you test pipeline changes against production-sized Iceberg data safely?
q182-live-vs-reachable-storage.sql | 182: Storage and compute costs for the lakehouse doubled. Where do you look?
walkthrough.sql | -: Walkthrough (End-to-end walkthrough: create, update, evolve, delete, roll back, compact, expire)
