#!/usr/bin/env bash
#
# Commit the (already smoke-tested) changes ON the live server, push them to
# GitHub, then fast-forward the local repo to match. This is the second half of
# the test-first workflow: nothing is committed before it has been proven live.
#
# Usage: scripts/commit-remote.sh "commit message"
#
# NOTE: avoid single quotes in the commit message.
set -euo pipefail

REMOTE="${REMOTE:-contabo2}"
REMOTE_DIR="${REMOTE_DIR:-/var/www/spring-products}"
BRANCH="${BRANCH:-main}"

MESSAGE="${1:-}"
if [ -z "${MESSAGE}" ]; then
  echo "usage: $0 <commit-message>" >&2
  exit 1
fi

echo "==> Committing and pushing from ${REMOTE}:${REMOTE_DIR}"
ssh "${REMOTE}" "cd '${REMOTE_DIR}' && git add -A && git commit -m '${MESSAGE}' && git push origin '${BRANCH}'"

echo "==> Fast-forwarding the local repo to the remote commit"
git fetch origin
git reset --hard "origin/${BRANCH}"
