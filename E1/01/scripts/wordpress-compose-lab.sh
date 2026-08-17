#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log_dir="${project_dir}/evidence/logs"
log_file="${log_dir}/wordpress-compose-lab.log"

mkdir -p "${log_dir}"
cd "${project_dir}"

if [[ ! -f .env.wordpress ]]; then
  ./scripts/init-wordpress-env.sh
fi

compose=(docker compose --env-file .env.wordpress -f compose.wordpress.yaml)
wp_port="$(sed -n 's/^WP_PORT=//p' .env.wordpress)"

if [[ ! "${wp_port}" =~ ^[0-9]+$ ]]; then
  printf 'Invalid WP_PORT in .env.wordpress\n' >&2
  exit 1
fi

exec > >(tee "${log_file}") 2>&1

show() {
  printf '\n$'
  printf ' %q' "$@"
  printf '\n'
  "$@"
}

wait_for_health() {
  local service="$1"
  local container_id status attempt

  for attempt in {1..90}; do
    container_id="$("${compose[@]}" ps -q "${service}")"
    if [[ -n "${container_id}" ]]; then
      status="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "${container_id}")"
      if [[ "${status}" == 'healthy' ]]; then
        return 0
      fi
      if [[ "${status}" == 'exited' || "${status}" == 'dead' ]]; then
        "${compose[@]}" logs --tail=100 "${service}"
        return 1
      fi
    fi
    sleep 1
  done

  "${compose[@]}" ps
  "${compose[@]}" logs --tail=100 "${service}"
  return 1
}

printf 'Codyssey E1-01 bonus: WordPress + MariaDB multi-container lab\n'
printf 'Generated at: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"
printf 'Security note: values from .env.wordpress are never printed.\n'

printf '\n## 1. Validate and start two services\n'
show "${compose[@]}" config --quiet
show "${compose[@]}" config --services
show "${compose[@]}" down --remove-orphans
show "${compose[@]}" up -d
wait_for_health db
wait_for_health wordpress
show "${compose[@]}" ps

printf '\n## 2. Verify HTTP and service-name networking\n'
show curl -fsSL -o /dev/null -w 'status=%{http_code} final_url=%{url_effective}\n' \
  "http://localhost:${wp_port}/"

php_check='
$host = gethostbyname("db");
if ($host === "db") { fwrite(STDERR, "db DNS resolution failed\n"); exit(1); }
echo "service name db resolves to " . $host . "\n";
$database = @new mysqli(getenv("WORDPRESS_DB_HOST"), getenv("WORDPRESS_DB_USER"), getenv("WORDPRESS_DB_PASSWORD"), getenv("WORDPRESS_DB_NAME"));
if ($database->connect_errno) { fwrite(STDERR, "database connection failed\n"); exit(1); }
$row = $database->query("SELECT 1 AS ok")->fetch_assoc();
echo "wordpress -> db query result: " . $row["ok"] . "\n";
'
show "${compose[@]}" exec -T wordpress php -r "${php_check}"

printf '\n## 3. Write a database marker before replacing containers\n'
db_write='mariadb --user="$MARIADB_USER" --password="$MARIADB_PASSWORD" "$MARIADB_DATABASE" --execute="CREATE TABLE IF NOT EXISTS codyssey_proof (id INT PRIMARY KEY, note VARCHAR(100)); INSERT INTO codyssey_proof VALUES (1, '\''survives compose down'\'') ON DUPLICATE KEY UPDATE note=VALUES(note); SELECT id, note FROM codyssey_proof;"'
show "${compose[@]}" exec -T db sh -lc "${db_write}"

printf '\n## 4. Remove containers, preserve volumes, and recreate\n'
show "${compose[@]}" down
show "${compose[@]}" up -d
wait_for_health db
wait_for_health wordpress

printf '\n## 5. Read the same marker after replacement\n'
db_read='mariadb --user="$MARIADB_USER" --password="$MARIADB_PASSWORD" "$MARIADB_DATABASE" --execute="SELECT id, note FROM codyssey_proof;"'
show "${compose[@]}" exec -T db sh -lc "${db_read}"
show "${compose[@]}" ps
show "${compose[@]}" logs --tail=12 wordpress db

printf '\nWordPress remains running at http://localhost:%s for browser setup.\n' "${wp_port}"
printf 'Use `make wp-down` to stop it without deleting data.\n'
