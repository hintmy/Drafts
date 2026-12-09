#!/usr/bin/env bash
fail() {
    echo "0.00"
    exit 1
}

if [[ $# -ne 1 ]]; then
    fail
fi

LOG_FILE="$1"

if [[ ! -f "$LOG_FILE" || ! -r "$LOG_FILE" ]]; then
    fail
fi

Satisfied=0
Tolerating=0
Frustrated=0
Total=0

while IFS= read -r line || [[ -n "$line" ]]; do

    if [[ -z "${line// }" ]]; then
        continue
    fi

    if [[ "$line" =~ [[:space:]]([0-9]{3})[[:space:]]+rt=([0-9]+(\.[0-9]+)?)$ ]]; then
        status="${BASH_REMATCH[1]}"
        request_time="${BASH_REMATCH[2]}"
    else
        continue
    fi

    ((++Total))

    if (( status >= 500 )); then
        ((++Frustrated))
        continue
    fi

    if awk -v rt="$request_time" 'BEGIN { exit !(rt >= 0.4) }'; then
        ((++Frustrated))
    elif awk -v rt="$request_time" 'BEGIN { exit !(rt >= 0.1) }'; then
        ((++Tolerating))
    else
        ((++Satisfied))
    fi

done < "$LOG_FILE"

if [[ "$Total" -eq 0 ]]; then
    fail
fi

Apdex=($Satisfied+$Tolerating/2)/$Total
printf "%.2f\n" "$Apdex"
