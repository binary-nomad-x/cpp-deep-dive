#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: scripts/new.sh <dir> <name>" >&2
  echo "Creates src/<dir>/<name>.cpp from templates/exercise.cpp." >&2
  echo "Example: scripts/new.sh dsa/arrays two-sum" >&2
  exit 2
}

if [[ $# -lt 2 ]]; then usage; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TEMPLATE="${ROOT_DIR}/templates/exercise.cpp"

DIR_NAME="$1"
FILE_NAME="$2"

# Normalize: strip leading src/ if provided, strip .cpp if provided.
DIR_NAME="${DIR_NAME#src/}"
DIR_NAME="${DIR_NAME#src\\}"
FILE_NAME="${FILE_NAME%.cpp}"

DEST_DIR="${ROOT_DIR}/src/${DIR_NAME}"
DEST_FILE="${DEST_DIR}/${FILE_NAME}.cpp"

if [[ ! -f "${TEMPLATE}" ]]; then
  echo "error: template not found: ${TEMPLATE}" >&2
  exit 1
fi

if [[ -e "${DEST_FILE}" ]]; then
  echo "error: file already exists: ${DEST_FILE}" >&2
  exit 1
fi

mkdir -p "${DEST_DIR}"
cp "${TEMPLATE}" "${DEST_FILE}"
echo "Created ${DEST_FILE}" >&2
echo "Next: reconfigure/build (cmake --preset dev && cmake --build --preset dev --target <target>)" >&2
