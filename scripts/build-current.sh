#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: scripts/build-current.sh <file.cpp>" >&2
  echo "Builds the target for the given source file and copies it to build/dev/current(.exe)." >&2
  exit 2
}

if [[ $# -lt 1 ]]; then usage; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC_DIR="${ROOT_DIR}/src"
BUILD_DIR="${ROOT_DIR}/build/dev"
BIN_DIR="${BUILD_DIR}/bin"

INPUT_FILE="$1"

if [[ "${INPUT_FILE}" = /* ]] || [[ "${INPUT_FILE}" =~ ^[A-Za-z]:[\\/] ]]; then
  ABS_FILE="${INPUT_FILE}"
else
  ABS_FILE="$(cd "$(pwd)" && pwd)/${INPUT_FILE}"
fi
ABS_FILE="$(python3 -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$ABS_FILE" 2>/dev/null || python -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$ABS_FILE" 2>/dev/null || echo "$ABS_FILE")"
SRC_DIR_NORM="$(python3 -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$SRC_DIR" 2>/dev/null || python -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$SRC_DIR" 2>/dev/null || echo "$SRC_DIR")"

case "${ABS_FILE}" in
  "${SRC_DIR_NORM}"/*|"${SRC_DIR_NORM}"\\*) ;;
  *)
    echo "error: file must be under src/: ${ABS_FILE}" >&2
    exit 1
    ;;
esac

REL_PATH="${ABS_FILE#${SRC_DIR_NORM}/}"
REL_PATH="${REL_PATH#${SRC_DIR_NORM}\\}"
REL_PATH="${REL_PATH//\\//}"
BASE_NO_EXT="${REL_PATH%.*}"
TARGET_NAME="$(printf '%s' "$BASE_NO_EXT" | sed -E 's/[^A-Za-z0-9]/_/g; s/_+/_/g; s/^_+//; s/_+$//')"
if [[ -z "${TARGET_NAME}" ]]; then TARGET_NAME="target"; fi

if [[ ! -f "${BUILD_DIR}/CMakeCache.txt" ]]; then
  echo "[build-current] configuring dev preset..." >&2
  (cd "${ROOT_DIR}" && cmake --preset dev)
fi

echo "[build-current] building target: ${TARGET_NAME}" >&2
(cd "${ROOT_DIR}" && cmake --build --preset dev --target "${TARGET_NAME}")

EXE="${BIN_DIR}/${TARGET_NAME}"
DEST="${BUILD_DIR}/current"
if [[ -f "${EXE}.exe" ]]; then
  EXE="${EXE}.exe"
  DEST="${DEST}.exe"
fi

if [[ ! -f "${EXE}" ]]; then
  echo "error: built executable not found: ${EXE}(.exe)" >&2
  exit 1
fi

cp -f "${EXE}" "${DEST}"
echo "[build-current] copied to ${DEST}" >&2
