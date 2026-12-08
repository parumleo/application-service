#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <alb-dns> [request-count] [output-csv]" >&2
  exit 2
fi

DNS="$1"
COUNT="${2:-30}"
OUTPUT="${3:-results/service-requests.csv}"
mkdir -p "$(dirname "$OUTPUT")"
printf 'attempt,http_status,node,elapsed_seconds\n' > "$OUTPUT"

for (( n=1; n<=COUNT; n++ )); do
  headers=$(mktemp)
  response=$(mktemp)
  status_time=$(curl -sS --connect-timeout 4 --max-time 12 -D "$headers" -o "$response" \
    -w '%{http_code},%{time_total}' "http://${DNS}/api/summary" || true)
  node=$(awk 'tolower($1)=="x-service-node:" {gsub(/\r/, "", $2); print $2}' "$headers" | tail -1)
  status="${status_time%%,*}"
  duration="${status_time#*,}"
  if [[ -z "$status" || "$status" == "$status_time" ]]; then
    status="000"
    duration="0"
  fi
  printf '%s,%s,%s,%s\n' "$n" "$status" "${node:-unknown}" "$duration" | tee -a "$OUTPUT"
  rm -f "$headers" "$response"
done

awk -F, 'NR>1 {total++; if($2=="200") ok++; else failed++} END {printf "Requests=%d OK=%d Non200=%d\n", total, ok, failed}' "$OUTPUT"
