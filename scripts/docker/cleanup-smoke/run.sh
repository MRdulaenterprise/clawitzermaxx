#!/usr/bin/env bash
set -euo pipefail

cd /repo

export CLAWITZERMAXX_STATE_DIR="/tmp/openclaw-test"
export CLAWITZERMAXX_CONFIG_PATH="${CLAWITZERMAXX_STATE_DIR}/openclaw.json"

echo "==> Build"
pnpm build

echo "==> Seed state"
mkdir -p "${CLAWITZERMAXX_STATE_DIR}/credentials"
mkdir -p "${CLAWITZERMAXX_STATE_DIR}/agents/main/sessions"
echo '{}' >"${CLAWITZERMAXX_CONFIG_PATH}"
echo 'creds' >"${CLAWITZERMAXX_STATE_DIR}/credentials/marker.txt"
echo 'session' >"${CLAWITZERMAXX_STATE_DIR}/agents/main/sessions/sessions.json"

echo "==> Reset (config+creds+sessions)"
pnpm openclaw reset --scope config+creds+sessions --yes --non-interactive

test ! -f "${CLAWITZERMAXX_CONFIG_PATH}"
test ! -d "${CLAWITZERMAXX_STATE_DIR}/credentials"
test ! -d "${CLAWITZERMAXX_STATE_DIR}/agents/main/sessions"

echo "==> Recreate minimal config"
mkdir -p "${CLAWITZERMAXX_STATE_DIR}/credentials"
echo '{}' >"${CLAWITZERMAXX_CONFIG_PATH}"

echo "==> Uninstall (state only)"
pnpm openclaw uninstall --state --yes --non-interactive

test ! -d "${CLAWITZERMAXX_STATE_DIR}"

echo "OK"
