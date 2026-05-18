#!/usr/bin/env bash
# Launch TensorBoard for the training runs in ./runs/.
# Binds to 0.0.0.0 so it is reachable from the host (incl. Windows) browser.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

PORT=6006

echo "==> TensorBoard starting on http://localhost:${PORT}"
echo "==> Open that URL in your browser (publish the port: -p ${PORT}:${PORT})."
exec tensorboard --logdir runs --host 0.0.0.0 --port "${PORT}"
