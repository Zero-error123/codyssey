#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log_dir="${project_dir}/evidence/logs"
log_file="${log_dir}/docker-lab.log"
lab_root="${project_dir}/.lab"
bind_dir="${lab_root}/bind-site"

image_name="codyssey-workshop-web:1.0"
project_label="com.codyssey.project=e1-01"
hello_name="codyssey-e1-hello"
ubuntu_once_name="codyssey-e1-ubuntu-once"
ubuntu_daemon_name="codyssey-e1-ubuntu-daemon"
web_name="codyssey-e1-web-8080"
web_second_name="codyssey-e1-web-8081"
bind_name="codyssey-e1-bind"
volume_first_name="codyssey-e1-volume-before"
volume_second_name="codyssey-e1-volume-after"
volume_name="codyssey-e1-data"

mkdir -p "${log_dir}" "${lab_root}"
exec > >(tee "${log_file}") 2>&1

show() {
  printf '\n$'
  printf ' %q' "$@"
  printf '\n'
  "$@"
}

show_shell() {
  local command_text="$1"
  printf '\n$ %s\n' "${command_text}"
  bash -o pipefail -c "${command_text}"
}

cleanup_transient() {
  local names=(
    "${hello_name}"
    "${ubuntu_once_name}"
    "${ubuntu_daemon_name}"
    "${web_second_name}"
    "${bind_name}"
    "${volume_first_name}"
    "${volume_second_name}"
  )
  local name
  for name in "${names[@]}"; do
    if docker container inspect "${name}" >/dev/null 2>&1; then
      docker rm -f "${name}" >/dev/null 2>&1 || true
    fi
  done
  rm -rf -- "${bind_dir}"
}

port_is_busy() {
  local port="$1"
  lsof -nP -iTCP:"${port}" -sTCP:LISTEN >/dev/null 2>&1
}

wait_for_health() {
  local name="$1"
  local attempt
  for attempt in {1..30}; do
    if [[ "$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{end}}' "${name}")" == "healthy" ]]; then
      return 0
    fi
    sleep 1
  done
  docker inspect "${name}"
  return 1
}

trap cleanup_transient EXIT

printf 'Codyssey E1-01: Docker operation and verification lab\n'
printf 'Generated at: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"

show docker --version
show docker info --format 'Server={{.ServerVersion}} Driver={{.Driver}} OS={{.OperatingSystem}} CPUs={{.NCPU}}'

printf '\n# Remove only containers created by a previous run of this project.\n'
previous_ids="$(docker ps -aq --filter "label=${project_label}")"
if [[ -n "${previous_ids}" ]]; then
  show docker rm -f ${previous_ids}
else
  printf 'No previous project containers found.\n'
fi

for port in 8080 8081 8085; do
  if port_is_busy "${port}"; then
    printf 'Port %s is already in use. Stop that service, then run this script again.\n' "${port}" >&2
    exit 1
  fi
done

printf '\n## 1. Image download and hello-world\n'
show docker pull hello-world
show docker images hello-world \
  --format 'repository={{.Repository}} tag={{.Tag}} id={{.ID}} size={{.Size}}'
show docker run --name "${hello_name}" --label "${project_label}" hello-world
show docker ps -a --filter "name=${hello_name}"
show docker rm "${hello_name}"

printf '\n## 2. Ubuntu foreground container and long-running container\n'
show docker pull ubuntu:24.04
show docker run --name "${ubuntu_once_name}" --label "${project_label}" ubuntu:24.04 sh -lc 'echo "inside ubuntu"; pwd; ls -1 / | head -n 6'
show docker ps -a --filter "name=${ubuntu_once_name}"
show docker logs "${ubuntu_once_name}"
show docker rm "${ubuntu_once_name}"

show docker run -d --name "${ubuntu_daemon_name}" --label "${project_label}" ubuntu:24.04 sleep infinity
show docker exec "${ubuntu_daemon_name}" sh -lc 'echo "docker exec starts an extra process"; ps -o pid,comm'
show docker ps --filter "name=${ubuntu_daemon_name}"
show docker stop "${ubuntu_daemon_name}"
show docker ps -a --filter "name=${ubuntu_daemon_name}"
show docker start "${ubuntu_daemon_name}"
show docker exec "${ubuntu_daemon_name}" sh -lc 'echo "main process is still alive: $(cat /proc/1/comm)"'
show docker rm -f "${ubuntu_daemon_name}"

printf '\n## 3. Custom image build and two port mappings\n'
cd "${project_dir}"
show docker build -t "${image_name}" .
show docker images "${image_name}" \
  --format 'repository={{.Repository}} tag={{.Tag}} id={{.ID}} size={{.Size}}'

show docker run -d --name "${web_name}" --label "${project_label}" -p 8080:80 "${image_name}"
wait_for_health "${web_name}"
show docker inspect --format 'health={{.State.Health.Status}} image={{.Config.Image}}' "${web_name}"
show curl -fsS http://localhost:8080/health
show_shell "curl -fsS http://localhost:8080 | grep -o '<title>[^<]*</title>'"

show docker run -d --name "${web_second_name}" --label "${project_label}" -p 8081:80 "${image_name}"
wait_for_health "${web_second_name}"
show curl -fsS http://localhost:8081/health
show docker ps --filter "label=${project_label}"
show docker logs --tail 10 "${web_name}"
show docker stats --no-stream "${web_name}" "${web_second_name}"
show docker stop "${web_second_name}"
show docker rm "${web_second_name}"

printf '\n## 4. Bind mount: a host file change is visible immediately\n'
mkdir -p "${bind_dir}"
printf '<!doctype html><title>Bind demo</title><h1>BEFORE: host version 1</h1>\n' > "${bind_dir}/index.html"
printf '\n$ docker run -d --name %s --label %s -p 8085:80 -v "$(pwd)/.lab/bind-site:/usr/share/nginx/html:ro" %s\n' \
  "${bind_name}" "${project_label}" "${image_name}"
docker run -d --name "${bind_name}" --label "${project_label}" -p 8085:80 \
  -v "${bind_dir}:/usr/share/nginx/html:ro" "${image_name}"
wait_for_health "${bind_name}"
show_shell "curl -fsS http://localhost:8085 | grep -o '<h1>[^<]*</h1>'"

printf "\n$ printf '...AFTER!: host version 2...' > .lab/bind-site/index.html\n"
# Keep the byte length stable while Docker Desktop propagates the bind-mount event.
printf '<!doctype html><title>Bind demo</title><h1>AFTER!: host version 2</h1>\n' > "${bind_dir}/index.html"
printf '$ sleep 1  # wait for Docker Desktop bind-mount propagation\n'
sleep 1
show_shell "curl -fsS http://localhost:8085 | grep -o '<h1>[^<]*</h1>'"
show docker rm -f "${bind_name}"

printf '\n## 5. Named volume: data survives container replacement\n'
show docker volume create --label "${project_label}" "${volume_name}"
show docker volume inspect "${volume_name}" \
  --format 'volume={{.Name}} label={{index .Labels "com.codyssey.project"}}'

show docker run -d --name "${volume_first_name}" --label "${project_label}" \
  -v "${volume_name}:/data" ubuntu:24.04 sleep infinity
show docker exec "${volume_first_name}" sh -lc 'printf "persistent workshop data\n" > /data/proof.txt && cat /data/proof.txt'
show docker rm -f "${volume_first_name}"

show docker run -d --name "${volume_second_name}" --label "${project_label}" \
  -v "${volume_name}:/data" ubuntu:24.04 sleep infinity
show docker exec "${volume_second_name}" cat /data/proof.txt
show docker volume inspect "${volume_name}" --format 'name={{.Name}} mountpoint={{.Mountpoint}} labels={{json .Labels}}'
show docker rm -f "${volume_second_name}"

printf '\n## 6. Final operation status\n'
show docker ps --filter "label=${project_label}"
show docker ps -a --filter "label=${project_label}"
printf '\nThe web evidence container remains running at http://localhost:8080.\n'
printf 'The named volume %s remains available for inspection.\n' "${volume_name}"
