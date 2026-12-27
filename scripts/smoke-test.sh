#!/usr/bin/env bash
#
# Smoke test the live deployment (read-only GET checks). Safe to run at any
# time — standalone, or as part of scripts/deploy.sh.
#
# Customize via environment variables (see docs/deployment.md).
set -euo pipefail

REMOTE="${REMOTE:-contabo2}"
CONTEXT_PATH="${CONTEXT_PATH:-/spring}"
PUBLIC_URL="${PUBLIC_URL:-https://arkenidar.com}"

echo "==> Smoke test"

ssh "${REMOTE}" "curl -sf 'http://127.0.0.1:8080${CONTEXT_PATH}/list' >/dev/null" \
  && echo "OK  internal: http://127.0.0.1:8080${CONTEXT_PATH}/list"

if [ -n "${PUBLIC_URL}" ]; then
  curl -sf "${PUBLIC_URL}${CONTEXT_PATH}/list" >/dev/null \
    && echo "OK  public:   ${PUBLIC_URL}${CONTEXT_PATH}/list"
fi
