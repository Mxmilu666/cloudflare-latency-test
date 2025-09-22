#!/usr/bin/env bash
# cloudflare-latency-test
# https://github.com/Mxmilu666/cloudflare-latency-test
#
echo "cloudflare-latency-test"
echo "GitHub: https://github.com/Mxmilu666/cloudflare-latency-test"
echo "-----------------------------------------"
SERVER_LIST_URL="https://raw.githubusercontent.com/Mxmilu666/cloudflare-latency-test/main/server_list.json"
CF_DATA_URL="https://raw.githubusercontent.com/Mxmilu666/cloudflare-latency-test/main/cf_colo.json"

TMP_DIR=$(mktemp -d)
SERVER_FILE="$TMP_DIR/server_list.json"
CF_FILE="$TMP_DIR/cf.json"

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

download() {
  url="$1"
  out="$2"
  curl -sL "$url" -o "$out"
}

fetch_trace() {
  target="$1"
  # returns content on stdout and prints time_connect on last line
  curl -sS --max-time 5 -w "\n%{time_connect}" "https://$target/cdn-cgi/trace" 2>&1
}

echo "[*] Downloading server list..."
download "$SERVER_LIST_URL" "$SERVER_FILE"

echo "[*] Downloading colo data..."
download "$CF_DATA_URL" "$CF_FILE"

if [[ ! -s "$SERVER_FILE" ]]; then
  echo "[!] No servers found."
  exit 1
fi

echo "[*] Testing latency..."
printf "%-12s %-30s %-12s %-20s\n" "PLANS" "URL" "LATENCY(ms)" "COLO"

obj=""
total_latency_ms=0
count_latency=0
while IFS= read -r line; do
  [[ "$line" =~ ^[[:space:]]*\[ ]] && continue
  [[ "$line" =~ ^[[:space:]]*\] ]] && continue
  [[ "$line" =~ ^[[:space:]]*$ ]] && continue

  if [[ "$line" =~ ^[[:space:]]*\{ ]]; then
    obj="$line"
  else
    obj="$obj $line"
  fi

  if [[ "$line" =~ \} ]]; then
    url=$(echo "$obj" | sed -n 's/.*"url"[[:space:]]*:[[:space:]]*"\([^\"]*\)".*/\1/p')
    plan=$(echo "$obj" | sed -n 's/.*"type"[[:space:]]*:[[:space:]]*"\([^\"]*\)".*/\1/p')

    [[ -z "$url" ]] && obj="" && continue

    trace_output_and_err=$(fetch_trace "$url")
    curl_ret=$?
    if [ $curl_ret -ne 0 ]; then
      content=""
      latency_s="-1"
      failure_flag=1
    else
      content=$(echo "$trace_output_and_err" | head -n -1)
      latency_s=$(echo "$trace_output_and_err" | tail -n1)
      failure_flag=0
    fi

    if [[ "$latency_s" == "-1" || "$latency_s" == "timeout" ]]; then
      latency="TIMEOUT"
      colo_display="ERROR"
    else
      # convert seconds to milliseconds and format with two decimals
      latency=$(awk -v t="$latency_s" 'BEGIN{printf "%.2f", t*1000}')
    fi

    if [ "$failure_flag" -eq 1 ]; then
      printf "%-12s %-30s %-12s %-20s\n" "$plan" "$url" "$latency" "$colo_display"
    else
      colo=$(echo "$content" | grep "^colo=" | cut -d= -f2)
      [[ -z "$colo" ]] && colo="unknown"

      city=$(grep -o "\"$colo\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$CF_FILE" | sed -E "s/\"$colo\"[[:space:]]*:[[:space:]]*\"(.*)\"/\1/")
      [[ -z "$city" ]] && city="Unknown"

      printf "%-12s %-30s %-12s %-20s\n" "$plan" "$url" "$latency" "$colo($city)"
    fi

    # accumulate numeric latencies for average calculation (floating point)
    if [[ "$latency" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
      total_latency_ms=$(awk -v a="$total_latency_ms" -v b="$latency" 'BEGIN{printf "%.6f", (a + b)}')
      count_latency=$((count_latency + 1))
    fi

    obj=""
  fi
done < "$SERVER_FILE"

# Print average latency if we have any successful samples
if [ "$count_latency" -gt 0 ]; then
  # compute average as float and format to two decimals
  avg_latency=$(awk -v total="$total_latency_ms" -v n="$count_latency" 'BEGIN{printf "%.2f", total / n}')
  printf "Average latency (ms) over %d nodes: %s\n" "$count_latency" "$avg_latency"
else
  echo ""
  echo "No successful latency measurements to calculate average."
fi