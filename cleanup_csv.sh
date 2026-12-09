#!/usr/bin/env bash
set -euo pipefail

CSV="/srv/gpfdist/team22/taxi_small.csv"

if [[ -f "$CSV" ]]; then
  rm -- "$CSV"
  echo "Удалена личная копия: $CSV"
else
  echo "Личная копия уже отсутствует: $CSV"
fi
