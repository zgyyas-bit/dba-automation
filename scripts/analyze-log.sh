#!/usr/bin/env bash

logfile="${1:-logs/database.log}"
reportfile="reports/errors.txt"

if [ ! -f "$logfile" ]; then
    echo "Fel: Loggfilen $logfile finns inte." >&2
    exit 1
fi

if [[ ! -r "$logfile" ]]; then
	echo "Fel: Loggfilen $logfile är inte läsbar." >&2
	exit 1
fi

mkdir -p reports || {
	echo "Fel: Rapportkatalogen kunde inte skapas." >&2
	exit 1
}

tempfile=$(mktemp reports/errors.XXXXXX) || {
    echo "Fel: Temporär rapportfil kunde inte skapas." >&2
    exit 1
}


grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$logfile" > "$tempfile"
status=$?

if [[ "$status" -gt 1 ]]; then
    echo "Fel: Logganalysen misslyckades." >&2
    rm -f "$tempfile"
    exit 1
fi

count=$(wc -l < "$tempfile") || {
    echo "Fel: Kunde inte räkna felmeddelanden." >&2
    rm -f "$tempfile"
    exit 1
}

mv -T "$tempfile" "$reportfile" || {
    echo "Fel: Rapporten kunde inte sparas." >&2
    rm -f "$tempfile"
    exit 1
}

echo "Antal felmeddelanden: $count"
