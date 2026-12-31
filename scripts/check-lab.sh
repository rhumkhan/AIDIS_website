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
# A newly bound Docker port can reset the first request before Next.js listens.
attempt=0
until curl -fsS --max-time 5 "$url/api/health" 2>/dev/null | grep -F '"status":"ok"'; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 30 ]; then
    compose logs --tail 40 web
    exit 1
  fi
  sleep 2
done
for page in / /services /work /contact; do
  curl -fsS --max-time 15 -o /dev/null -w "%{http_code} $page\n" "$url$page"
done
