#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${project_dir}"

required_files=(
  README.md
  Makefile
  .env.example
  Dockerfile
  compose.yaml
  compose.wordpress.yaml
  nginx/default.conf
  site/index.html
  site/styles.css
  docs/WORDPRESS-COMPOSE.md
  docs/GITHUB-SSH.md
  scripts/init-wordpress-env.sh
  scripts/check-wordpress.sh
  scripts/wordpress-compose-lab.sh
  evidence/logs/cli-and-permissions.log
  evidence/logs/docker-lab.log
  evidence/logs/git-and-github.log
  evidence/logs/github-ssh-push.log
  evidence/logs/troubleshooting-port-conflict.log
  evidence/logs/troubleshooting-docker-engine.log
  evidence/logs/compose-bonus.log
  evidence/logs/wordpress-compose-lab.log
  evidence/screenshots/browser-localhost-8080.png
  evidence/screenshots/vscode-github-connection.png
  evidence/screenshots/wordpress-localhost-8088.png
)

printf 'Checking required files...\n'
for file in "${required_files[@]}"; do
  if [[ ! -s "${file}" ]]; then
    printf 'Missing or empty: %s\n' "${file}" >&2
    exit 1
  fi
  printf '  ok  %s\n' "${file}"
done

printf '\nChecking Compose configuration...\n'
docker compose config --quiet
docker compose --env-file .env.example -f compose.wordpress.yaml config --quiet

printf 'Checking Makefile entry points...\n'
make --silent help >/dev/null

printf 'Checking custom image configuration...\n'
if ! docker image inspect codyssey-workshop-web:1.0 >/dev/null 2>&1; then
  docker build --tag codyssey-workshop-web:1.0 .
fi
docker image inspect codyssey-workshop-web:1.0 \
  --format 'image={{index .RepoTags 0}} healthcheck={{json .Config.Healthcheck.Test}}'

printf 'Checking the running web container...\n'
if docker container inspect codyssey-e1-web-8080 >/dev/null 2>&1; then
  if [[ "$(docker inspect --format '{{.State.Running}}' codyssey-e1-web-8080)" != 'true' ]]; then
    docker start codyssey-e1-web-8080 >/dev/null
  fi
else
  docker run -d \
    --name codyssey-e1-web-8080 \
    --label com.codyssey.project=e1-01 \
    -p 8080:80 \
    codyssey-workshop-web:1.0 >/dev/null
fi

for attempt in {1..30}; do
  if [[ "$(docker inspect --format '{{.State.Health.Status}}' codyssey-e1-web-8080)" == 'healthy' ]]; then
    break
  fi
  sleep 1
done

test "$(docker inspect --format '{{.State.Health.Status}}' codyssey-e1-web-8080)" = 'healthy'
test "$(curl -fsS http://localhost:8080/health)" = "ok"
curl -fsS http://localhost:8080 | grep -q '재현 가능한 작업실'

if [[ -f .env.wordpress ]]; then
  printf 'Checking ignored WordPress environment permissions...\n'
  git check-ignore --quiet .env.wordpress
  if env_mode="$(stat -f '%OLp' .env.wordpress 2>/dev/null)"; then
    :
  else
    env_mode="$(stat -c '%a' .env.wordpress)"
  fi
  test "${env_mode}" = '600'

  wordpress_id="$(docker compose --env-file .env.wordpress -f compose.wordpress.yaml ps -q wordpress)"
  if [[ -n "${wordpress_id}" && "$(docker inspect --format '{{.State.Running}}' "${wordpress_id}")" == 'true' ]]; then
    printf 'Checking the running WordPress multi-container stack...\n'
    ./scripts/check-wordpress.sh
  else
    printf 'WordPress stack is stopped; static Compose validation passed.\n'
  fi
fi

printf 'Checking tracked files for private-key and token signatures...\n'
if rg -n -i -uu \
  -g '!.git/**' \
  -g '!.env.wordpress' \
  '(github_pat_[A-Za-z0-9_]{20,}|gh[pousr]_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY-----)' \
  .; then
  printf 'Potential secret material found.\n' >&2
  exit 1
fi

printf 'Checking Git whitespace errors...\n'
git diff --check -- .

printf '\nAll automated checks passed.\n'
