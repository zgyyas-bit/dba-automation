#!/usr/bin/env bash

config="config/database.conf"
mkdir -p backups || exit 1

sed -i.bak 's/^backup_enabled=.*/backup_enabled=true/' "$config" || exit 1
mv "$config.bak" backups/database-before-backup.conf || exit 1
grep '^backup_enabled=' "$config"

