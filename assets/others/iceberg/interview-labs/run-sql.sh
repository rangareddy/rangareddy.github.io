#!/bin/bash
# Usage: ./run-sql.sh file.sql
# Starts spark-sql with a local Hadoop catalog named demo, then runs the file.
# Needs Spark 3.5.x, Java 17 and network access for --packages the first time.
set -e
spark-sql \
  --packages org.apache.iceberg:iceberg-spark-runtime-3.5_2.12:1.12.0 \
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
  --conf spark.sql.catalog.demo=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.demo.type=hadoop \
  --conf spark.sql.catalog.demo.warehouse=file:///tmp/iceberg-labs \
  --conf spark.sql.session.timeZone=UTC \
  --conf spark.sql.shuffle.partitions=4 \
  -f "$1"
