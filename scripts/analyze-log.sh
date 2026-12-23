#!/usr/bin/env bash

logfile="${1:-logs/database.log}"
reportfile="reports/errors.txt"

if [ ! -f "$logfile" ]; then
    echo "Fel: Loggfilen $logfile finns inte." >&2
    exit 1
fi

mkdir -p reports

grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$logfile" > "$reportfile"

count=$(wc -l < "$reportfile")
echo "Antal felmedelande: $count"


