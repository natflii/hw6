#!/usr/bin/env bash
set -euo pipefail

DB_HOST="team-05-nn"
DB_NAME="idp"
DB_USER="team22"

SRC="/srv/gpfdist/taxi_small.csv"
DST_DIR="/srv/gpfdist/team22"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

run_sql() {
  psql -v ON_ERROR_STOP=1 -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" "$@"
}

mkdir -p "$DST_DIR"
cp "$SRC" "$DST_DIR/taxi_small.csv"
SRC_ROWS=$(( $(wc -l < "$SRC") - 1 ))
echo "Строк в исходном CSV (без заголовка): $SRC_ROWS"

run_sql -f "$ROOT_DIR/sql/01_load.sql"
run_sql -f "$ROOT_DIR/sql/02_analysis.sql"

DB_ROWS=$(run_sql -tA -c "SELECT COUNT(*) FROM team22.team22_taxi")
if [[ "$DB_ROWS" != "$SRC_ROWS" ]]; then
  echo "Число строк не совпадает: CSV $SRC_ROWS, таблица $DB_ROWS"
  exit 1
fi
echo "Число строк совпадает: $DB_ROWS"

run_sql -f "$ROOT_DIR/sql/03_cleanup.sql"
"$ROOT_DIR/scripts/cleanup_csv.sh"
