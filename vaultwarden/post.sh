#!/usr/bin/env /bin/bash

. .env

if [ "$ADMIN_TOKEN" = "this_will_be_generated_in_post_script" ]; then
	docker exec -it vaultwarden /vaultwarden hash --preset owasp
fi
