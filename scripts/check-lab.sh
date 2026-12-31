#!/bin/sh
# Disposable Compose project for CI, isolated from local development data.
set -eu
export LAB_PASSWORD="$(openssl rand -hex 24)"
export LAB_SESSION_SECRET="$(openssl rand -hex 32)"
export LAB_PORT="${LAB_PORT:-3100}"
project="aidis-test-$(openssl rand -hex 6)"
compose() { docker compose -p "$project" -f compose.lab.yml "$@"; }
trap 'compose down --volumes --remove-orphans' EXIT
compose up -d --build
url="http://127.0.0.1:$LAB_PORT"
curl -fsS --retry 20 --retry-delay 2 --retry-connrefused --max-time 5 "$url/api/health" | grep -F '"status":"ok"'
for page in / /services /work /contact; do
  curl -fsS --max-time 15 -o /dev/null -w "%{http_code} $page\n" "$url$page"
done
