MAKEFLAGS += --no-print-directory
.SILENT:
.ONESHELL:
.DEFAULT_GOAL=info
.EXPORT_ALL_VARIABLES:

env_file = .env

ifeq ($(wildcard $(env_file)),)
	$(shell cp $(env_file).sample $(env_file))
endif

-include ../$(env_file) $(env_file)

CURDIR_FOLDER=$(shell basename $(CURDIR))

ifeq ($(CURDIR_FOLDER),docker-services)
	$(error > ERROR! this Makefile must be run from project paths, not here)
	exit 1
endif

WORKDIR_MINDEPTH?=2 # needs be loaded BEFORE WORKDIR_MAXDEPTH!

CONTAINER_NAME_SUFFIX?=$
CONTAINER_NAME?=${CURDIR_FOLDER}
GID=$(shell id -g)
HOSTNAME=$(shell uname -n | cut -d. -f1)
POST_START_SCRIPT="$(CURDIR)/post.sh"
PRE_START_SCRIPT="$(CURDIR)/pre.sh"
UID=$(shell id -u)
WORKDIR_MAXDEPTH=$$(($(WORKDIR_MINDEPTH) + 1))
WORKDIR=${DOCKER_VOLUMES_ROOT_PATH}/${CONTAINER_NAME}

reset:
	@reset
	@$(MAKE) info

info:
	@echo "> managing ${CONTAINER_NAME} from docker containers"
	@echo CONTAINER_NAME_SUFFIX: ${CONTAINER_NAME_SUFFIX}
	@echo CURDIR: ${CURDIR}
	@echo DOCKER_VOLUMES_ROOT_PATH: ${DOCKER_VOLUMES_ROOT_PATH}
	@echo GID: ${GID}
	@echo HOSTNAME: ${HOSTNAME}
	@echo POST_START_SCRIPT: ${POST_START_SCRIPT}
	@echo PRE_START_SCRIPT: ${PRE_START_SCRIPT}
	@echo UID: ${UID}
	@echo WORKDIR_MAXDEPTH: ${WORKDIR_MAXDEPTH}
	@echo WORKDIR_MINDEPTH: ${WORKDIR_MINDEPTH}
	@echo WORKDIR: ${WORKDIR}

stop:
	@echo "> stopping container"
	@docker compose stop

remove: stop
	@echo "> removing container"
	@docker compose rm -f

clear: remove
	@echo "> remember: minimum depth may vary, check the structure in '${WORKDIR}' to clear correct paths"
	@if [ ! -f "${WORKDIR}" ]; then mkdir -p "${WORKDIR}" ; fi
	@sudo chmod -R ugo+rwX "${WORKDIR}"
	@find "${WORKDIR}" -mindepth ${WORKDIR_MINDEPTH} -maxdepth ${WORKDIR_MAXDEPTH} \
		| sort -n | xargs /bin/rm -rfv | wc -l | xargs -I {} echo "> {} items removed"
	@find "${WORKDIR}" -mindepth ${WORKDIR_MINDEPTH} -maxdepth ${WORKDIR_MAXDEPTH}

pre:
	@echo "> checking pre start script... "
	@if [ -f ${PRE_START_SCRIPT} ]; then \
		bash ${PRE_START_SCRIPT} ; \
	else \
		echo "done" ; \
	fi

setup-network:
	@docker network inspect docker-services >/dev/null 2>&1 || \
		docker network create --driver bridge --attachable --subnet 172.30.0.0/24 --gateway 172.30.0.1 docker-services

start: setup-network
	@echo "> starting container"
	@docker compose up -d --remove-orphans
	@echo "> ${CONTAINER_NAME} is up"

post:
	@echo "> checking post start script... "
	@if [ -f ${POST_START_SCRIPT} ]; then \
		bash ${POST_START_SCRIPT} ; \
	else \
		echo "done" ; \
	fi

logs:
	@echo "> you will only be seeing the logs and can exit without worrying..."
	@docker compose logs -n1000 -f

deploy: reset remove pre start post logs

restart: reset remove start logs

destroy: info clear info

destroy-and-deploy: reset clear pre start post logs

watch: reset stop start logs

docker-pristine:
	@docker ps -a -q | xargs -I{} sh -c "docker stop {} ; docker rm {} ;"
	@docker rmi $(shell docker images -q) 2>/dev/null
	@sudo systemctl stop docker.socket
	@sudo systemctl stop docker.service
	@sudo systemctl start docker.service
	@sudo systemctl start docker.socket
	@docker container prune -f
	@docker volume prune -f
	@docker image prune -f
	@docker network prune -f
	@docker system prune -f

fix-permissions:
	@sudo chmod -vR ugo+rwX "${WORKDIR}"
