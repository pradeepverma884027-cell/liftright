#!/usr/bin/env bash
# Runs every automated test suite in the repo. The server suite needs
# PostgreSQL (see liftright/liftright_server/config/test.yaml); set
# SKIP_SERVER=1 to skip it.
set -euo pipefail
cd "$(dirname "$0")/.."
echo "== Dart core (pose pipeline)"; (cd packages/liftright_core && dart analyze && dart test)
echo "== Tier 2 analysis";           python3 -m unittest discover -s validation/test
echo "== Flutter app";               (cd liftright/liftright_flutter && flutter analyze && flutter test)
if [[ "${SKIP_SERVER:-0}" != 1 ]]; then
  echo "== Serverpod backend";       (cd liftright/liftright_server && dart test)
fi
echo "== PRD report build";          node report/build.mjs
