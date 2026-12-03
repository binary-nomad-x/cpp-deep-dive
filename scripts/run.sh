#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: scripts/run.sh <file.cpp> [args...]" >&2
  echo "Builds the auto-discovered target for the given source file and runs it." >&2
  exit 2
}

if [[ $# -lt 1 ]]; then usage; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC_DIR="$(cd "${ROOT_DIR}/src" && pwd)"
BUILD_DIR="${ROOT_DIR}/build/dev"
BIN_DIR="${BUILD_DIR}/bin"

INPUT_FILE="$1"
shift || true

# ---- resolve the file path ----
# We support these normalized forms:
#   src/basics/01.cpp                 (relative, with src/ prefix)
#   basics/01.cpp                     (relative, without src/ prefix - we prepend src/)
#   /full/path/to/src/basics/01.cpp  (absolute, must contain /src/)
# Reject: anything else.

REL_PATH=""  # relative path from src/ (forward slashes)

case "${INPUT_FILE}" in
  src/*)
    # Form: src/basics/01.cpp -> relative part is basics/01.cpp
    REL_PATH="${INPUT_FILE#src/}"
    REL_PATH="${REL_PATH//\\//}"
    ;;
  src\\*)
    # Form: src\basics\01.cpp (Windows backslash)
    REL_PATH="${INPUT_FILE#src\\}"
    REL_PATH="${REL_PATH//\\//}"
    ;;
  *)
    # Not starting with src/
    if [[ "${INPUT_FILE}" = /* ]] || [[ "${INPUT_FILE}" =~ ^[A-Za-z]:[\\/] ]]; then
      # Absolute path - check if it's under src/
      if [[ "${INPUT_FILE}" == *"/src/"* ]] || [[ "${INPUT_FILE}" == *"\\src\\"* ]] || [[ "${INPUT_FILE}" == *"/src" ]]; then
        if [[ "${INPUT_FILE}" == *"/src/"* ]]; then
          REL_PATH="${INPUT_FILE#*/src/}"
        elif [[ "${INPUT_FILE}" == *"\\src\\"* ]]; then
          REL_PATH="${INPUT_FILE#*\\src\\}"
        else
          REL_PATH="${INPUT_FILE#*/src}"
        fi
        REL_PATH="${REL_PATH//\\//}"
      else
        echo "error: absolute path must be under src/: ${INPUT_FILE}" >&2
        exit 1
      fi
    else
      # Relative path without src/ prefix - prepend src/
      REL_PATH="src/${INPUT_FILE}"
      REL_PATH="${REL_PATH//\\//}"
    fi
    ;;
esac

# Verify the resolved path is under src/ by checking the full absolute path
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ABSOLUTE="${REPO_ROOT}/src/${REL_PATH}"
ABSOLUTE="$(echo "${ABSOLUTE}" | sed 's://*:/:g')"
if [[ "${ABSOLUTE}" == */ ]]; then ABSOLUTE="${ABSOLUTE%/}"; fi

SRC_DIR_ABS="${REPO_ROOT}/src"
if [[ "${ABSOLUTE}" != "${SRC_DIR_ABS}"/* ]] && [[ "${ABSOLUTE}" != "${SRC_DIR_ABS}" ]]; then
  echo "error: file must resolve under src/: ${ABSOLUTE}" >&2
  exit 1
fi

# Use REL_PATH as the relative path from src/ for target naming
TARGET_REL="${REL_PATH}"
if [[ "${TARGET_REL}" == src/* ]]; then TARGET_REL="${TARGET_REL#src/}"; fi
TARGET_REL="${TARGET_REL//\\//}"

# Target name algorithm (must match cmake/AutoTargets.cmake and docs/conventions.md):
BASE_NO_EXT="${TARGET_REL%.cpp}"
BASE_NO_EXT="${BASE_NO_EXT%.cc}"
BASE_NO_EXT="${BASE_NO_EXT%.cxx}"

TARGET_NAME="$(printf '%s' "$BASE_NO_EXT" | sed -E 's/[^A-Za-z0-9]/_/g; s/_+/_/g; s/^_+//; s/_+$//')"
if [[ -z "${TARGET_NAME}" ]]; then TARGET_NAME="target"; fi

# Configure if needed.
if [[ ! -f "${BUILD_DIR}/CMakeCache.txt" ]]; then
  echo "[run] configuring dev preset..." >&2
  (cd "${ROOT_DIR}" && cmake --preset dev)
fi

echo "[run] building target: ${TARGET_NAME}" >&2
(cd "${ROOT_DIR}" && cmake --build --preset dev --target "${TARGET_NAME}")

# Locate executable (Windows .exe or Unix).
EXE="${BIN_DIR}/${TARGET_NAME}"
if [[ -f "${EXE}.exe" ]]; then EXE="${EXE}.exe"; fi

if [[ ! -f "${EXE}" ]]; then
  echo "error: built executable not found: ${EXE}(.exe)" >&2
  exit 1
fi

echo "[run] ${EXE}" >&2
"${EXE}" "$@"