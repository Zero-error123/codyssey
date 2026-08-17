#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log_dir="${project_dir}/evidence/logs"
lab_dir="${project_dir}/.lab/cli"
log_file="${log_dir}/cli-and-permissions.log"

mkdir -p "${log_dir}"

case "${lab_dir}" in
  "${project_dir}"/.lab/cli) ;;
  *)
    printf 'Refusing unsafe lab path: %s\n' "${lab_dir}" >&2
    exit 1
    ;;
esac

if [[ -d "${lab_dir}" ]]; then
  rm -rf -- "${lab_dir}"
fi

mkdir -p "${lab_dir}"
exec > >(tee "${log_file}") 2>&1

mask_output() {
  sed \
    -e "s#${HOME}#~#g" \
    -e "s#${USER:-local-user}#<local-user>#g"
}

show() {
  printf '\n$'
  printf ' %q' "$@"
  printf '\n'
  "$@"
}

printf 'Codyssey E1-01: terminal and permission lab\n'
printf 'Privacy note: the home path and local OS user are masked in this log.\n'

cd "${project_dir}"
printf '\n$ pwd\n'
pwd | mask_output

printf '\n$ ls -la\n'
ls -la | mask_output

printf '\n$ cd .lab/cli\n'
cd "${lab_dir}"
printf '$ pwd\n'
pwd | mask_output

show mkdir -p source/archive

printf "\n$ printf 'terminal practice\\n' > source/original.txt\n"
printf 'terminal practice\n' > source/original.txt

show cp source/original.txt source/copied.txt
show mv source/copied.txt source/renamed.txt
show touch source/empty.txt
show cat source/original.txt

printf '\n$ ls -la source\n'
ls -la source | mask_output

show rm source/empty.txt
show mkdir delete-me
show rmdir delete-me

printf '\n# File permission: 600 (rw-------) -> 644 (rw-r--r--)\n'
show chmod 600 source/original.txt
show stat -f '%Sp %OLp %N' source/original.txt
show chmod 644 source/original.txt
show stat -f '%Sp %OLp %N' source/original.txt

printf '\n# Directory permission: 700 (rwx------) -> 755 (rwxr-xr-x)\n'
show chmod 700 source/archive
show stat -f '%Sp %OLp %N' source/archive
show chmod 755 source/archive
show stat -f '%Sp %OLp %N' source/archive

printf '\n$ cd ../..\n'
cd "${project_dir}"
printf '$ rm -rf .lab/cli\n'
rm -rf -- "${lab_dir}"
printf 'Temporary lab directory removed safely.\n'
