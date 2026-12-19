#!/bin/bash
set -euo pipefail

# Only App Store signed builds are delivered to TestFlight
if [ ! -d "${CI_APP_STORE_SIGNED_APP_PATH:-}" ]; then
  exit 0
fi

cd "$(dirname "$0")/.."

if [ -n "${CI_PULL_REQUEST_NUMBER:-}" ]; then
  SOURCE="PR #${CI_PULL_REQUEST_NUMBER}"
else
  SOURCE="${CI_BRANCH:-unknown}"
fi

COMMIT_URL="https://github.com/yu-fukunaga/youdoyou-intelligence/commit/${CI_COMMIT:0:7}"

# Write the TestFlight "What to Test" notes
mkdir -p TestFlight
for LOCALE in en-US ja; do
  printf '%s\n%s\n' "${SOURCE}" "${COMMIT_URL}" > "TestFlight/WhatToTest.${LOCALE}.txt"
done
cat TestFlight/WhatToTest.en-US.txt
