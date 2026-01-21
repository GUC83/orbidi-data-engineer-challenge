#!/usr/bin/env bash
set -euo pipefail
cd /app/dbt
dbt --version
dbt run
dbt test