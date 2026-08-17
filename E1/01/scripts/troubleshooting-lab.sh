#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log_dir="${project_dir}/evidence/logs"
log_file="${log_dir}/troubleshooting-port-conflict.log"
conflict_name="codyssey-e1-port-conflict"
alternative_name="codyssey-e1-port-8086"
image_name="codyssey-workshop-web:1.0"
project_label="com.codyssey.project=e1-01"

mkdir -p "${log_dir}"
exec > >(tee "${log_file}") 2>&1

cleanup() {
  docker container rm --force "${conflict_name}" >/dev/null 2>&1 || true
  docker container rm --force "${alternative_name}" >/dev/null 2>&1 || true
}

trap cleanup EXIT
cleanup

printf 'Codyssey E1-01: controlled port-conflict troubleshooting\n'

printf '\n$ docker ps --filter publish=8080\n'
docker ps --filter publish=8080

printf '\n$ docker run --rm --name %s --label %s -p 8080:80 %s\n' \
  "${conflict_name}" "${project_label}" "${image_name}"
set +e
docker run --rm --name "${conflict_name}" --label "${project_label}" \
  -p 8080:80 "${image_name}"
conflict_status=$?
set -e
printf 'exit status: %s (non-zero is expected because port 8080 is occupied)\n' \
  "${conflict_status}"

printf '\n$ docker ps --filter publish=8080 --format "table {{.Names}}\\t{{.Ports}}"\n'
docker ps --filter publish=8080 --format 'table {{.Names}}\t{{.Ports}}'

if lsof -nP -iTCP:8086 -sTCP:LISTEN >/dev/null 2>&1; then
  printf 'Port 8086 is unexpectedly occupied; cannot run the safe alternative.\n' >&2
  exit 1
fi

printf '\n$ docker run -d --name %s --label %s -p 8086:80 %s\n' \
  "${alternative_name}" "${project_label}" "${image_name}"
docker run -d --name "${alternative_name}" --label "${project_label}" \
  -p 8086:80 "${image_name}"

for attempt in {1..30}; do
  if [[ "$(docker inspect --format '{{.State.Health.Status}}' "${alternative_name}")" == "healthy" ]]; then
    break
  fi
  sleep 1
done

printf '\n$ curl -fsS http://localhost:8086/health\n'
curl -fsS http://localhost:8086/health

printf '\n$ docker container rm --force %s\n' "${alternative_name}"
docker container rm --force "${alternative_name}"
