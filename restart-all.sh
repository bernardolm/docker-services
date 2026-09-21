#!/usr/bin/env bash

set -euo pipefail

ignore=(
	_base
	# atuin
	casaos
	# emqx
	grafana
	# homeassistant
	homebox
	# linkwarden
	loki
	node-red
	obsidian
	# ollama
	pihole
	# postgres17
	prometheus
	pushgateway
	redis
	# sencho
	siyuan
	vaultwarden
	workadventure
	# zigbee2mqtt
)

while IFS= read -r -d '' compose_file; do
	service_path=$(dirname "$compose_file")
	service_name=$(basename "$service_path")

	if printf '%s\n' "${ignore[@]}" | grep -Fxq "$service_name"; then
		continue
	fi

	printf '\n> starting %s\n' "$service_path"
	(
		cd "$service_path"
		make remove start &
	)
done < <(
  find . -type f \( -name 'compose.yaml' -o -name 'compose.yml' \) -print0 | sort -z
)
