MAKEFLAGS += --no-print-directory
.DEFAULT_GOAL=info
.EXPORT_ALL_VARIABLES:
.ONESHELL:
.SILENT:

$(shell touch .env)
-include $(env_file)

CURDIR_FOLDER=$(shell basename $(CURDIR))

ifeq ($(CURDIR_FOLDER),docker-services)
	$(error > ERROR! this Makefile must be run from project paths, not here)
	exit 1
endif

CONTAINER_NAME?=${CURDIR_FOLDER}
POST_START_SCRIPT="$(CURDIR)/post.sh"
PRE_START_SCRIPT="$(CURDIR)/pre.sh"

reset:
	@reset
	@$(MAKE) info

info:
	@echo "> managing ${CONTAINER_NAME} from docker containers"
	@echo CURDIR: ${CURDIR}
	@echo POST_START_SCRIPT: ${POST_START_SCRIPT}
	@echo PRE_START_SCRIPT: ${PRE_START_SCRIPT}

stop:
	@echo "> stopping container"
	@docker compose stop

remove: stop
	@echo "> removing container"
	@docker compose rm -f

pre:
	@echo "> checking pre start script... "
	@if [ -f ${PRE_START_SCRIPT} ]; then \
		bash ${PRE_START_SCRIPT} ; \
	else \
		echo "done" ; \
	fi

setup-network:
	@. ../network.sh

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
