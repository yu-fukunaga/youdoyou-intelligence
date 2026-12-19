#!/bin/bash
case "${CONFIGURATION}" in
  "Debug")
    PLIST_SOURCE="${PROJECT_DIR}/env/plists/GoogleService-Info-emu.plist"
    ;;
  "Test")
    PLIST_SOURCE="${PROJECT_DIR}/env/plists/GoogleService-Info-dev.plist"
    ;;
  "Release")
    PLIST_SOURCE="${PROJECT_DIR}/env/plists/GoogleService-Info-prod.plist"
    ;;
esac

cp "${PLIST_SOURCE}" "${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
