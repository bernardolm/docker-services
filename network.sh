#!/usr/bin/env /bin/bash

gateway=172.42.0.1
name=docker-services
subnet=172.42.0.0/24

if [ "$1" = "prune" ]; then
	echo "> deleting old networks"
	docker network prune -f
fi

if $(docker network inspect $name >/dev/null 2>&1); then
	echo "> network $name already created using subnet $subnet"
else
	docker network create \
		--attachable \
		--driver=bridge \
		--gateway=$gateway \
		--subnet=$subnet \
		--ipv6=false \
		$name
	echo "> network $name created using subnet $subnet"
fi
