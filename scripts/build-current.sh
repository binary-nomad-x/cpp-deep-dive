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

# ---- resolve input file path (spaces-safe, no Python dependency) ----
# Accept: absolute path, path with or without src/ prefix, relative path
# Reject: paths outside src/

ABS_FILE=""
if [[ "${INPUT_FILE}" = /* ]] || [[ "${INPUT_FILE}" =~ ^[A-Za-z]:[\\/] ]]; then
  ABS_FILE="${INPUT_FILE}"
else
  if [[ "${INPUT_FILE}" = src/* ]]; then
    ABS_FILE="${PWD}/${INPUT_FILE#src/}"
  elif [[ "${INPUT_FILE}" =~ ^src[\\/] ]]; then
    ABS_FILE="${PWD}/${INPUT_FILE#src\\}"
  else
    ABS_FILE="${PWD}/${INPUT_FILE}"
  fi
fi

ABS_FILE="${ABS_FILE//\\//}"
NEW_ABS=""
prev_char=""
for ((i=0; i<${#ABS_FILE}; i++)); do
    char="${ABS_FILE:$i:1}"
    if [[ "$char" == "/" && "$prev_char" == "/" ]]; then
        continue
    fi
    NEW_ABS+="$char"
    prev_char="$char"
done
ABS_FILE="$NEW_ABS"
if [[ "${ABS_FILE}" == */ ]] && [[ "${ABS_FILE}" != "/" ]]; then ABS_FILE="${ABS_FILE%/}"; fi

SRC_DIR_ABS="$(cd "${SRC_DIR}" && pwd)"

if [[ ! "${ABS_FILE}" =~ ^"${SRC_DIR_ABS}"(/|$) ]]; then
  echo "error: file must be under src/: ${ABS_FILE}" >&2
  exit 1
fi

REL_PATH="${ABS_FILE#${SRC_DIR_ABS}/}"
REL_PATH="${REL_PATH//\\//}"

BASE_NO_EXT="${REL_PATH%.cpp}"
BASE_NO_EXT="${BASE_NO_EXT%.cc}"
BASE_NO_EXT="${BASE_NO_EXT%.cxx}"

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
if [[ -f "${EXE}.exe" ]]; then EXE="${EXE}.exe"; DEST="${DEST}.exe"; fi

if [[ ! -f "${EXE}" ]]; then
  echo "error: built executable not found: ${EXE}(.exe)" >&2
  exit 1
fi

cp -f "${EXE}" "${DEST}"
echo "[build-current] copied to ${DEST}" >&2