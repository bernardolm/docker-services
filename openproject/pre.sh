#!/bin/bash

docker compose run --rm --remove-orphans --name openproject-db-updater -t openproject bin/rails db:migrate db:seed RAILS_ENV=production
