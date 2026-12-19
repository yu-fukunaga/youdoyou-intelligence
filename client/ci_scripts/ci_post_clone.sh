#!/bin/bash
set -euo pipefail

: "${GOOGLE_SERVICE_INFO_BASE64:?is not set}"

cd "$(dirname "$0")/.."

PLIST="GoogleService-Info.plist"

# Restore the Firebase config from the workflow secret
printf '%s' "${GOOGLE_SERVICE_INFO_BASE64}" | base64 --decode > "${PLIST}"
plutil -lint "${PLIST}"
