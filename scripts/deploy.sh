#!/usr/bin/env bash
#
# Test-first deploy: build locally, push the (uncommitted) change to the live
# server with rsync/scp, restart the service, and run a smoke test.
#
# The commit is intentionally NOT made here. Only after the smoke test passes
# do you commit the already-tested change from the live server:
#
#     scripts/commit-remote.sh "your message"
#
# All settings below can be overridden via environment variables.
set -euo pipefail

REMOTE="${REMOTE:-contabo2}"                                # ssh host alias
REMOTE_DIR="${REMOTE_DIR:-/var/www/spring-products}"        # app directory on the server
SERVICE="${SERVICE:-app_spring_products}"                   # systemd unit name
CONTEXT_PATH="${CONTEXT_PATH:-/spring}"                     # servlet context path
PUBLIC_URL="${PUBLIC_URL:-https://arkenidar.com}"           # public base URL ('' to skip)
JAR_NAME="${JAR_NAME:-spring-products-0.0.1-SNAPSHOT.jar}"  # name of the built jar
WAIT_SECONDS="${WAIT_SECONDS:-10}"                          # startup grace period
SKIP_BUILD="${SKIP_BUILD:-0}"                               # set to 1 to reuse the last jar

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}"

step() { printf '\n==> %s\n' "$*"; }

if [ "${SKIP_BUILD}" != "1" ]; then
  step "Build (compile + tests)"
  mvn -q package
else
  step "Skipping build (SKIP_BUILD=1)"
fi

step "Sync source (uncommitted) to ${REMOTE}:${REMOTE_DIR}"
rsync -av --delete \
  --exclude='.git' \
  --exclude='.idea' \
  --exclude='target' \
  --exclude='.env' \
  ./ "${REMOTE}:${REMOTE_DIR}/"

step "Upload built jar"
scp "target/${JAR_NAME}" "${REMOTE}:${REMOTE_DIR}/target/${JAR_NAME}"

step "Restart ${SERVICE} and wait ${WAIT_SECONDS}s"
ssh "${REMOTE}" "systemctl restart '${SERVICE}' && sleep ${WAIT_SECONDS} && systemctl is-active '${SERVICE}'"

step "Smoke test"
ssh "${REMOTE}" "curl -sf 'http://127.0.0.1:8080${CONTEXT_PATH}/list' >/dev/null" \
  && echo "OK  internal: http://127.0.0.1:8080${CONTEXT_PATH}/list"

if [ -n "${PUBLIC_URL}" ]; then
  curl -sf "${PUBLIC_URL}${CONTEXT_PATH}/list" >/dev/null \
    && echo "OK  public:   ${PUBLIC_URL}${CONTEXT_PATH}/list"
fi

printf '\nAll good. Commit the tested change from the live server:\n  scripts/commit-remote.sh "your message"\n'
