#!/usr/bin/env bash
# Runs every automated test suite in the repo. The server suite needs
# PostgreSQL (see liftright/liftright_server/config/test.yaml).
set -euo pipefail
cd "$(dirname "$0")/.."
echo "== JS reference pipeline";  npm test --silent
echo "== Dart core";              (cd packages/liftright_core && dart test)
echo "== Firmware protocol";      g++ -std=c++17 -Wall -Wextra -Werror -Ifirmware/liftright_sensor firmware/test/protocol_test.cpp -o /tmp/lr_fw_test && /tmp/lr_fw_test
echo "== Tier 2 analysis";        python3 -m unittest discover -s validation/test
echo "== Flutter app";            (cd liftright/liftright_flutter && flutter test)
if [[ "${SKIP_SERVER:-0}" != 1 ]]; then
  echo "== Serverpod backend";    (cd liftright/liftright_server && dart test)
fi
