#!/usr/bin/env /bin/sh

set -euo pipefail

services=(
        atuin
        birdnet
        emqx
        homeassistant
        linkwarden
        ollama
        postgres17
        zigbee2mqtt
)

for service_name in "${services[@]}"; do
	service_path="./${service_name}"

	if [ ! -f "${service_path}/compose.yaml" ] && [ ! -f "${service_path}/compose.yml" ]; then
		printf '\n> skipping %s (no compose file)\n' "$service_name" >&2
		continue
	fi

	printf '\n> starting %s\n' "$service_path"
	(
		cd "$service_path"
		make remove start &
	)
done
