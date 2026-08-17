SHELL := /bin/bash

WEB_COMPOSE := docker compose -f compose.yaml
WP_ENV := .env.wordpress
WP_COMPOSE := docker compose --env-file $(WP_ENV) -f compose.wordpress.yaml
SSH_HOST ?= github.com
SSH_REMOTE ?= git@$(SSH_HOST):Zero-error123/codyssey.git

.DEFAULT_GOAL := help

.PHONY: help verify labs web-up web-down web-ps web-logs \
	wp-env wp-config wp-up wp-down wp-restart wp-ps wp-logs wp-logs-once \
	wp-open wp-check wp-lab wp-destroy ssh-status ssh-test ssh-use

help: ## Show available commands
	@printf '%s\n' \
	  'Codyssey E1-01 commands' \
	  '' \
	  'Required project:' \
	  '  make verify          Run all automated checks' \
	  '  make labs            Re-run the CLI, Git, Docker, and Compose labs' \
	  '  make web-up          Build and start the custom Nginx service on 8082' \
	  '  make web-down        Stop and remove the custom Nginx Compose service' \
	  '  make web-ps          Show the custom Nginx Compose service' \
	  '  make web-logs        Follow the custom Nginx logs' \
	  '' \
	  'WordPress + MariaDB bonus:' \
	  '  make wp-env          Generate an ignored local environment file' \
	  '  make wp-up           Start WordPress and MariaDB on localhost:8088' \
	  '  make wp-down         Remove containers/network but preserve volumes' \
	  '  make wp-restart      Restart both services' \
	  '  make wp-ps           Show both service states' \
	  '  make wp-logs         Follow WordPress and MariaDB logs' \
	  '  make wp-logs-once    Print the latest 100 log lines' \
	  '  make wp-open         Open WordPress in the macOS default browser' \
	  '  make wp-check        Verify HTTP, DNS, and database connectivity' \
	  '  make wp-lab          Run and record the full multi-container lab' \
	  '  make wp-destroy CONFIRM=destroy' \
	  '                       Delete containers AND persistent WordPress data' \
	  '' \
	  'GitHub SSH bonus:' \
	  '  make ssh-status      Show keys loaded in ssh-agent and the Git remote' \
	  '  make ssh-test        Test authentication to GitHub over SSH' \
	  '  make ssh-use         Change this repository origin from HTTPS to SSH'

verify: ## Run final automated verification
	@./scripts/verify.sh

labs: ## Re-run the required evidence-producing labs
	@./scripts/cli-lab.sh
	@./scripts/git-lab.sh
	@./scripts/docker-lab.sh
	@./scripts/troubleshooting-lab.sh
	@./scripts/compose-lab.sh

web-up: ## Start the custom Nginx Compose service
	@$(WEB_COMPOSE) up -d --build

web-down: ## Stop the custom Nginx Compose service
	@$(WEB_COMPOSE) down

web-ps: ## Show the custom Nginx Compose service
	@$(WEB_COMPOSE) ps

web-logs: ## Follow the custom Nginx service logs
	@$(WEB_COMPOSE) logs --follow

$(WP_ENV):
	@./scripts/init-wordpress-env.sh

wp-env: $(WP_ENV) ## Generate the ignored WordPress environment file
	@printf 'WordPress environment is ready at %s (values are not printed).\n' '$(WP_ENV)'

wp-config: $(WP_ENV) ## Validate the WordPress Compose configuration
	@$(WP_COMPOSE) config --quiet
	@printf 'WordPress Compose configuration is valid.\n'

wp-up: $(WP_ENV) ## Start WordPress and MariaDB
	@$(WP_COMPOSE) up -d

wp-down: $(WP_ENV) ## Stop WordPress but preserve its named volumes
	@$(WP_COMPOSE) down --remove-orphans

wp-restart: $(WP_ENV) ## Restart WordPress and MariaDB
	@$(WP_COMPOSE) restart

wp-ps: $(WP_ENV) ## Show WordPress and MariaDB status
	@$(WP_COMPOSE) ps

wp-logs: $(WP_ENV) ## Follow WordPress and MariaDB logs
	@$(WP_COMPOSE) logs --follow wordpress db

wp-logs-once: $(WP_ENV) ## Print recent WordPress and MariaDB logs
	@$(WP_COMPOSE) logs --tail=100 wordpress db

wp-open: $(WP_ENV) ## Open the local WordPress page on macOS
	@port=$$(sed -n 's/^WP_PORT=//p' '$(WP_ENV)'); open "http://localhost:$$port"

wp-check: $(WP_ENV) ## Check HTTP, service-name DNS, and DB connectivity
	@./scripts/check-wordpress.sh

wp-lab: $(WP_ENV) ## Run the full multi-container and persistence lab
	@./scripts/wordpress-compose-lab.sh

wp-destroy: $(WP_ENV) ## Delete WordPress containers and persistent volumes
	@if [[ "$(CONFIRM)" != 'destroy' ]]; then \
	  printf 'Refusing to delete persistent data. Run: make wp-destroy CONFIRM=destroy\n' >&2; \
	  exit 1; \
	fi
	@$(WP_COMPOSE) down --volumes --remove-orphans

ssh-status: ## Show SSH agent fingerprints and the current Git remote
	@printf '%s\n' '[ssh-agent identities]'
	@ssh-add -l 2>&1 || true
	@printf '%s\n' '[git remote]'
	@git remote -v

ssh-test: ## Test GitHub SSH authentication (GitHub success exits with code 1)
	@output=$$(ssh -T git@$(SSH_HOST) 2>&1); status=$$?; printf '%s\n' "$$output"; \
	  if [[ "$$output" == *'successfully authenticated'* ]]; then exit 0; fi; \
	  exit $$status

ssh-use: ## Change the parent codyssey repository origin to SSH
	@git remote set-url origin '$(SSH_REMOTE)'
	@git remote -v
