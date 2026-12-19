#!/bin/bash
# Usage: ./run-py.sh script.py
# The Python labs configure their own Spark session. Pass the Iceberg jar with --packages.
set -e
spark-submit \
  --packages org.apache.iceberg:iceberg-spark-runtime-3.5_2.12:1.12.0 \
  "$1"
