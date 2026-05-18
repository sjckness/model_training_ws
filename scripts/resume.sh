#!/usr/bin/env bash
# Resume the most recently interrupted training run.
# Finds the newest last.pt checkpoint under ./runs/ and resumes from it.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

RUNS_DIR="runs"

# Newest last.pt by modification time.
CHECKPOINT="$(find "${RUNS_DIR}" -type f -name last.pt -printf '%T@ %p\n' 2>/dev/null \
    | sort -rn | head -n1 | cut -d' ' -f2-)"

if [[ -z "${CHECKPOINT}" ]]; then
    echo "error: no last.pt checkpoint found under ./${RUNS_DIR}/ — nothing to resume." >&2
    exit 1
fi

echo "==> Found checkpoint: ${CHECKPOINT}"
echo "==> Resuming training ..."
python -m ultralytics train resume model="${CHECKPOINT}"
