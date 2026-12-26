#!/usr/bin/env bash

config="${1:-config/database.conf}"
value="${2:-true}"

if [[ "$value" != "true" && "$value" != "false" ]]; then
	echo "Fel: Värdet måste vara true eller false." >&2
	exit 1
fi

if [[ ! -f "$config" ]]; then
	echo "Fel: konfigurationsfilen finns inte." >&2
	exit 1
fi

if [[ ! -r "$config" || ! -w "$config" ]]; then
	echo "Fel: Filen måste vara läsbar och skrivbar." >&2
	exit 1
fi

count=$(grep -c '^backup_enabled=' "$config")
status=$?

if [[ "$status" -gt 1 ]]; then
	echo "Fel: Konfigurationsfilen kunde inte läsas." >&2
	exit 1
fi

if [[ "$count" -ne 1 ]]; then
	echo "Fel: backup_enabled måste förekomma exakt en gång." >&2
	exit 1
fi

grep -Fxq "backup_enabled=$value" "$config"
status=$?

if [[ "$status" -eq 0 ]]; then
    echo "Ingen ändring behövs. backup_enabled är redan $value."
    exit 0
elif [[ "$status" -gt 1 ]]; then
    echo "Fel: Kunde inte kontrollera befintligt värde." >&2
    exit 1
fi

mkdir -p backups || exit 1

sed -i.bak "s/^backup_enabled=.*/backup_enabled=$value/" "$config" || exit 1
mv "$config.bak" backups/database-before-backup.conf || exit 1
grep '^backup_enabled=' "$config"

