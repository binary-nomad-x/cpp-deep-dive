#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: scripts/new.sh [<src-prefix>] <dir> <name>" >&2
  echo "Creates src/<dir>/<name>.cpp from templates/exercise.cpp." >&2
  echo "" >&2
  echo "Positional forms:" >&2
  echo "  scripts/new.sh dsa/arrays two-sum                # creates src/dsa/arrays/two-sum.cpp" >&2
  echo "  scripts/new.sh src/dsa/arrays two-sum          # same, with explicit src/ prefix" >&2
  echo "" >&2
  echo "Optional flags:" >&2
  echo "  --run              configure, build, and run the new target immediately" >&2
  echo "  --project          create a mini-project folder instead of a single file" >&2
  echo "" >&2
  echo "Examples:" >&2
  echo "  scripts/new.sh dsa/arrays two-sum" >&2
  echo "  scripts/new.sh --project projects/mini-redis" >&2
  exit 2
}

# ---- parse arguments ----
PROJECT_MODE=0
RUN_MODE=0

args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --run)   RUN_MODE=1; shift ;;
    --project) PROJECT_MODE=1; shift ;;
    *)       args+=("$1"); shift ;;
  esac
done

if [[ ${#args[@]} -lt 2 ]]; then usage; fi

DIR_NAME="${args[0]}"
FILE_NAME="${args[1]}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="${ROOT_DIR}/templates/exercise.cpp"
SRC_DIR="${ROOT_DIR}/src"

# Normalize DIR_NAME: strip leading src/ if provided
DIR_NAME="${DIR_NAME#src/}"
DIR_NAME="${DIR_NAME#src\\}"

# If the dir name looks like an absolute path, extract just the dir component
if [[ "${DIR_NAME}" = /* ]]; then
  REL_PATH="${DIR_NAME#/}"
  if [[ "${REL_PATH}" = src/* ]]; then
    DIR_NAME="${REL_PATH#src/}"
  fi
fi
if [[ "${DIR_NAME}" =~ ^[A-Za-z]:[\\/] ]]; then
  REL_PATH="${DIR_NAME#[A-Za-z]:[\\/]}"
  if [[ "${REL_PATH}" = src/* ]]; then
    DIR_NAME="${REL_PATH#src/}"
  fi
fi

DEST_DIR="${SRC_DIR}/${DIR_NAME}"
DEST_FILE="${DEST_DIR}/${FILE_NAME}.cpp"

# If .cpp suffix was included, strip it for the filename
FILE_NAME="${FILE_NAME%.cpp}"

# If --project mode, adjust the expected structure
if [[ ${PROJECT_MODE} -eq 1 ]]; then
  DIR_NAME="${FILE_NAME}"
  DEST_DIR="${SRC_DIR}/${DIR_NAME}"
  DEST_FILE=""
fi

# Validate template exists
if [[ ! -f "${TEMPLATE}" ]]; then
  echo "error: template not found: ${TEMPLATE}" >&2
  exit 1
fi

# Validate dest dir doesn't already exist (for single file) or file doesn't exist
if [[ ${PROJECT_MODE} -eq 0 ]]; then
  if [[ -e "${DEST_FILE}" ]]; then
    echo "error: file already exists: ${DEST_FILE}" >&2
    exit 1
  fi
  mkdir -p "${DEST_DIR}"
  cp "${TEMPLATE}" "${DEST_FILE}"
  CREATED="${DEST_FILE}"
else
  # Project mode: create folder with README, main.cpp, helpers
  if [[ -d "${DEST_DIR}" ]]; then
    echo "error: directory already exists: ${DEST_DIR}" >&2
    exit 1
  fi
  mkdir -p "${DEST_DIR}"

  # Create main.cpp from template
  cp "${TEMPLATE}" "${DEST_DIR}/main.cpp"

  # Create README.md
  cat > "${DEST_DIR}/README.md" <<'EOF'
# <Project Name>

## Goal
<!-- Describe the goal of this project -->

## Milestones
<!-- List milestones -->

## Architecture
<!-- Brief architecture notes -->

## How to run
```bash
cmake --preset dev
cmake --build --preset dev --target <target>
```
EOF

  # Create helpers.hpp (empty starter)
  touch "${DEST_DIR}/helpers.hpp"

  # Create helpers.cpp (empty starter)
  touch "${DEST_DIR}/helpers.cpp"

  # Create tests/ directory (optional simple smoke tests)
  mkdir -p "${DEST_DIR}/tests"

  CREATED="${DEST_DIR}/"
fi

# Compute target name (must match cmake/AutoTargets.cmake and docs/conventions.md):
#   relative path from scan root (src), strip extension, replace every non [A-Za-z0-9] with '_',
#   collapse repeated '_', trim leading/trailing '_'.
if [[ ${PROJECT_MODE} -eq 0 ]]; then
  REL_PATH="${DIR_NAME}/${FILE_NAME}.cpp"
  BASE_NO_EXT="${REL_PATH%.cpp}"
  BASE_NO_EXT="${BASE_NO_EXT%.cc}"
  BASE_NO_EXT="${BASE_NO_EXT%.cxx}"
  TARGET_NAME="$(printf '%s' "$BASE_NO_EXT" | sed -E 's/[^A-Za-z0-9]/_/g; s/_+/_/g; s/^_+//; s/_+$//')"
  if [[ -z "${TARGET_NAME}" ]]; then TARGET_NAME="target"; fi
else
  REL_PATH="${DIR_NAME}"
  BASE_NO_EXT="${REL_PATH}"
  TARGET_NAME="$(printf '%s' "$BASE_NO_EXT" | sed -E 's/[^A-Za-z0-9]/_/g; s/_+/_/g; s/^_+//; s/_+$//')"
  if [[ -z "${TARGET_NAME}" ]]; then TARGET_NAME="target"; fi
fi

# Output results
echo "Created ${CREATED}" >&2
echo "Target name: ${TARGET_NAME}" >&2
echo "" >&2
echo "Next steps:" >&2
echo "  1. Reconfigure: cmake --preset dev" >&2
echo "  2. Build target:   cmake --build --preset dev --target ${TARGET_NAME}" >&2
if [[ ${RUN_MODE} -eq 1 || ${PROJECT_MODE} -eq 1 ]]; then
  echo "  3. Run:           ./build/dev/bin/${TARGET_NAME}" >&2
fi
if [[ ${PROJECT_MODE} -eq 0 && ${RUN_MODE} -eq 1 ]]; then
  echo "  4. Run directly:  scripts/run.sh src/${DIR_NAME}/${FILE_NAME}.cpp" >&2
fi