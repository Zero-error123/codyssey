#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log_dir="${project_dir}/evidence/logs"
log_file="${log_dir}/compose-bonus.log"

mkdir -p "${log_dir}"
cd "${project_dir}"
exec > >(tee "${log_file}") 2>&1

cleanup() {
  HOST_PORT=8082 docker compose down >/dev/null 2>&1 || true
}

trap cleanup EXIT
cleanup

printf 'Codyssey E1-01 bonus: Docker Compose single service\n'

printf '\n$ HOST_PORT=8082 docker compose up -d --build\n'
HOST_PORT=8082 docker compose up -d --build

for attempt in {1..30}; do
  if [[ "$(docker inspect --format '{{.State.Health.Status}}' codyssey-workshop-compose)" == "healthy" ]]; then
    break
  fi
  sleep 1
done

printf '\n$ HOST_PORT=8082 docker compose ps\n'
HOST_PORT=8082 docker compose ps

printf '\n$ curl -fsS http://localhost:8082/health\n'
curl -fsS http://localhost:8082/health

printf '\n$ HOST_PORT=8082 docker compose logs --tail=8\n'
HOST_PORT=8082 docker compose logs --tail=8

printf '\n$ HOST_PORT=8082 docker compose down\n'
HOST_PORT=8082 docker compose down
trap - EXIT
