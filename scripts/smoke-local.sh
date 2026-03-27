#!/usr/bin/env bash
# Quick local check: serve static Storybook (.www) and verify HTTP 200.
# Run from repo root: ./scripts/smoke-local.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WWW="$ROOT/design-system/.www"
PORT="${PORT:-9876}"

if [[ ! -f "$WWW/index.html" ]]; then
  echo "Missing $WWW — run build first (see AIRGAP.md or scripts/airgap-build.sh)." >&2
  exit 1
fi

cleanup() {
  if [[ -n "${HTTP_PID:-}" ]]; then
    kill "$HTTP_PID" 2>/dev/null || true
    wait "$HTTP_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$WWW" &
HTTP_PID=$!
sleep 1

base="http://127.0.0.1:${PORT}"
for path in /index.html /iframe.html; do
  code=$(curl -sS -o /dev/null -w "%{http_code}" "${base}${path}")
  echo "GET ${path} -> ${code}"
  [[ "$code" == "200" ]] || exit 1
done

echo "OK — static Storybook responds. Open ${base}/ in a browser."
