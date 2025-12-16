#!/usr/bin/env bash
set -euo pipefail

# Move Lighthouse config from app/GraphQL/config to config/
# Usage: run this script from project root or any path; it resolves relative to script location.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

SRC_REL="app/GraphQL/config/lighthouse.php"
DST_REL="config/lighthouse.php"

SRC_PATH="${PROJECT_ROOT}/${SRC_REL}"
DST_PATH="${PROJECT_ROOT}/${DST_REL}"

if [[ ! -f "${SRC_PATH}" ]]; then
  echo "Source not found: ${SRC_PATH}"
  exit 1
fi

mkdir -p "${PROJECT_ROOT}/config"

echo "Moving ${SRC_REL} -> ${DST_REL}"
mv "${SRC_PATH}" "${DST_PATH}"

echo "Clearing caches"
php "${PROJECT_ROOT}/artisan" optimize:clear

echo "Done. Config is now at ${DST_REL}."
