#!/usr/bin/env /bin/bash

set -e

ssl_source=/tmp/ssl/gcp-cloud-sql

if ([ -d $ssl_source ] && [ ! -z "$(ls -A $ssl_source)" ]); then
	ssl_dest="$HOME/ssl"

	if [ ! -d "$ssl_dest" ] || [[ "$(find $ssl_dest -maxdepth 1 -type f | wc -l)" -lt 3 ]]; then
		mkdir -p -m 777 "$ssl_dest"

		for f in $ssl_source/*; do
			d="$ssl_dest/$(basename $f)"
			cat "$f" >"$d"
			chmod 0600 "$d"
		done
	fi
fi

exec "$@"
