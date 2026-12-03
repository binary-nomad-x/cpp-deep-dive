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
SRC_DIR="${ROOT_DIR}/src"
BUILD_DIR="${ROOT_DIR}/build/dev"
BIN_DIR="${BUILD_DIR}/bin"

INPUT_FILE="$1"
shift || true

# Resolve input to an absolute path (spaces-safe).
if [[ "${INPUT_FILE}" = /* ]] || [[ "${INPUT_FILE}" =~ ^[A-Za-z]:[\\/] ]]; then
  ABS_FILE="${INPUT_FILE}"
else
  ABS_FILE="$(cd "$(pwd)" && pwd)/${INPUT_FILE}"
fi
# Normalize separators and resolve .. / . without requiring realpath.
ABS_FILE="$(python3 -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$ABS_FILE" 2>/dev/null || python -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$ABS_FILE" 2>/dev/null || echo "$ABS_FILE")"
SRC_DIR_NORM="$(python3 -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$SRC_DIR" 2>/dev/null || python -c 'import os,sys; print(os.path.normpath(os.path.abspath(sys.argv[1])))' "$SRC_DIR" 2>/dev/null || echo "$SRC_DIR")"

case "${ABS_FILE}" in
  "${SRC_DIR_NORM}"/*|"${SRC_DIR_NORM}"\\*)
    ;;
  *)
    echo "error: file must be under src/: ${ABS_FILE}" >&2
    exit 1
    ;;
esac

# Compute relative path from src.
REL_PATH="${ABS_FILE#${SRC_DIR_NORM}/}"
REL_PATH="${REL_PATH#${SRC_DIR_NORM}\\}"
REL_PATH="${REL_PATH//\\//}"

# Target name algorithm (must match cmake/AutoTargets.cmake and docs/conventions.md):
#   relative path from scan root (src), strip extension, replace every non [A-Za-z0-9] with '_',
#   collapse repeated '_', trim leading/trailing '_'.
BASE_NO_EXT="${REL_PATH%.*}"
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
if [[ -f "${EXE}.exe" ]]; then
  EXE="${EXE}.exe"
fi

if [[ ! -f "${EXE}" ]]; then
  echo "error: built executable not found: ${EXE}(.exe)" >&2
  exit 1
fi

echo "[run] ${EXE}" >&2
"${EXE}" "$@"
