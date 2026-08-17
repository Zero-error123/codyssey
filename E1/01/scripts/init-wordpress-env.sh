#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
env_file="${project_dir}/.env.wordpress"

if [[ -f "${env_file}" ]]; then
  printf '.env.wordpress already exists; keeping the existing local values.\n'
  exit 0
fi

umask 077
db_password="$(openssl rand -hex 24)"
root_password="$(openssl rand -hex 24)"

{
  printf 'WP_PORT=8088\n'
  printf 'WP_DB_NAME=wordpress\n'
  printf 'WP_DB_USER=wordpress\n'
  printf 'WP_DB_PASSWORD=%s\n' "${db_password}"
  printf 'WP_DB_ROOT_PASSWORD=%s\n' "${root_password}"
} > "${env_file}"

chmod 600 "${env_file}"
printf 'Created .env.wordpress with mode 600. Secret values were not printed.\n'
