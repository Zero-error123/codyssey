#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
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

printf '[service state]\n'
"${compose[@]}" ps

printf '\n[HTTP]\n'
curl -fsSL -o /dev/null -w 'status=%{http_code} final_url=%{url_effective}\n' \
  "http://localhost:${wp_port}/"

printf '\n[Compose DNS and database connection]\n'
"${compose[@]}" exec -T wordpress php -r '
$host = gethostbyname("db");
if ($host === "db") { fwrite(STDERR, "db DNS resolution failed\n"); exit(1); }
echo "db resolves to " . $host . "\n";
$database = @new mysqli(
    getenv("WORDPRESS_DB_HOST"),
    getenv("WORDPRESS_DB_USER"),
    getenv("WORDPRESS_DB_PASSWORD"),
    getenv("WORDPRESS_DB_NAME")
);
if ($database->connect_errno) { fwrite(STDERR, "database connection failed\n"); exit(1); }
$result = $database->query("SELECT 1 AS ok")->fetch_assoc();
echo "wordpress -> db query result: " . $result["ok"] . "\n";
'
