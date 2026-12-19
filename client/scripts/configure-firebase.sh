#!/bin/bash
set -euo pipefail

if [ "${CONFIGURATION}" = "Debug" ]; then
  exit 0
fi

PLIST_SOURCE="${PROJECT_DIR}/GoogleService-Info.plist"
PLIST="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}/GoogleService-Info.plist"
APP_INFO_PLIST="${TARGET_BUILD_DIR}/${INFOPLIST_PATH}"

# Move the Firebase config into the app so that it does not stay in the repository
if [ -f "${PLIST_SOURCE}" ]; then
  mv -f "${PLIST_SOURCE}" "${PLIST}"
elif [ ! -f "${PLIST}" ]; then
  echo "error: GoogleService-Info.plist is missing. Run 'make client/firebase-config' first."
  exit 1
fi

# Register the URL scheme for Google Sign-In
REVERSED_CLIENT_ID="$(plutil -extract REVERSED_CLIENT_ID raw "${PLIST}")"
plutil -replace CFBundleURLTypes \
  -json "[{\"CFBundleTypeRole\":\"Editor\",\"CFBundleURLSchemes\":[\"${REVERSED_CLIENT_ID}\"]}]" \
  "${APP_INFO_PLIST}"
