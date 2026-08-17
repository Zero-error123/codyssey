#!/usr/bin/env bash

set -Eeuo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
log_dir="${project_dir}/evidence/logs"
log_file="${log_dir}/git-and-github.log"

mkdir -p "${log_dir}"
cd "${project_dir}"
exec > >(tee "${log_file}") 2>&1

mask_output() {
  sed -E \
    -e "s#${HOME}#~#g" \
    -e 's#(user\.name=).*#\1<redacted>#I' \
    -e 's#(user\.email=).*#\1<redacted>#I' \
    -e 's#(token|password|oauth)[^=]*=.*#\1=<redacted>#I' \
    -e 's#([[:space:]-]*[Tt]oken:).*#\1 <redacted>#' \
    -e 's#(Logged in to github\.com account )[^ ]+#\1<redacted>#I' \
    -e 's#([[:space:]-]*[Tt]oken scopes:).*#\1 <redacted>#' \
    -e 's#(https?://)[^/@]+(:[^/@]+)?@#\1***@#g'
}

printf 'Codyssey E1-01: Git and GitHub connection check\n'
printf 'Privacy note: email, credentials, and home path are masked.\n'

printf '\n$ git --version\n'
git --version

printf '\n$ git config --global init.defaultBranch main\n'
git config --global init.defaultBranch main

printf '\n$ git config --list --show-origin | (security filter)\n'
git config --list --show-origin | mask_output

printf '\n$ git branch --show-current\n'
git branch --show-current

printf '\n$ git remote -v\n'
git remote -v | mask_output

printf '\n$ git ls-remote --heads origin main\n'
git ls-remote --heads origin main

if command -v gh >/dev/null 2>&1; then
  printf '\n$ gh auth status | (token filter)\n'
  gh auth status 2>&1 | mask_output
  printf '\n$ gh repo view --json nameWithOwner,url,visibility,defaultBranchRef\n'
  gh repo view --json nameWithOwner,url,visibility,defaultBranchRef \
    --jq '{repository: .nameWithOwner, url: .url, visibility: .visibility, defaultBranch: .defaultBranchRef.name}'
else
  printf '\nGitHub CLI is not installed; remote connectivity was checked with git ls-remote.\n'
fi

if command -v code >/dev/null 2>&1; then
  printf '\n$ code --version\n'
  code --version | sed -n '1,3p'
else
  printf '\nVS Code shell command `code` is not installed in PATH.\n'
  printf 'VS Code GitHub login must be verified in the GUI and captured manually.\n'
fi
