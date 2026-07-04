#!/usr/bin/env /bin/zsh

command -v sqlite3 || apk update && apk add sqlite
sqlite3 -vfstrace /etc/pihole/pihole-FTL.db -table "PRAGMA table_info(query_storage);"
sqlite3 -vfstrace /etc/pihole/pihole-FTL.db "DELETE from query_storage;"
