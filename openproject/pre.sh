#!/usr/bin/env /bin/sh

question="Essa etapa destruirá todo o banco de dados do openproject. Se você realmente deseja isso, digite '\033[1;31msim\\033[0m':"

read -p "$(echo -e $question) " input
if [[ "$input" == "sim" ]]; then
	echo -e "\nDestruindo banco de dados...\n"

	set -e

	set -a
	source ../.env
	source ./.env
	source ../postgres17/.env
	set +a

	OPENPROJECT_DB_HOST="$(hostname -I | cut -d ' ' -f1)"

	eval "cat <<EOF
$(cat pre.tpl.sql)
EOF" | PGPASSWORD="${POSTGRES_PASSWORD}" \
		psql -bE \
			-d "${OPENPROJECT_DB_NAME}" \
			-h "${OPENPROJECT_DB_HOST}" \
			-p "${OPENPROJECT_DB_PORT}" \
			-U postgres \
			-v ON_ERROR_STOP=1 \
			-v VERBOSITY=verbose

		set +e

else
	echo -e "\nPulando etapa de destruição do banco de dados.\n"
fi

docker compose -f docker-compose-db.yml up --remove-orphans openproject-db
docker rm openproject-db
