#!/usr/bin/env bash
# Launch YOLO training.
#
# Models: pass any Ultralytics model name (e.g. yolo26n.pt). If a file of that
#   name exists in ./models/ it is used directly; otherwise the name is passed
#   through to Ultralytics, which downloads the official weights once.
# Datasets: --data points to a dataset config in ./configs/ that references a
#   local dataset under ./datasets/. Nothing is fetched from the internet.
#
# Defaults can be overridden via .env or CLI flags:
#   --model <name|path>  --data <config.yaml>  --epochs <n>
#   --batch <n|-1>  --imgsz <n>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

# Load .env if present.
if [[ -f "${PROJECT_ROOT}/.env" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "${PROJECT_ROOT}/.env"
    set +a
fi

MODEL="${MODEL:-yolo26n.pt}"
DATA="${DATA:-configs/coco.yaml}"
EPOCHS="${EPOCHS:-100}"
BATCH="${BATCH_SIZE:-16}"
IMGSZ="${IMGSZ:-640}"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --model)  MODEL="$2";  shift 2 ;;
        --data)   DATA="$2";   shift 2 ;;
        --epochs) EPOCHS="$2"; shift 2 ;;
        --batch)  BATCH="$2";  shift 2 ;;
        --imgsz)  IMGSZ="$2";  shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

# Prefer a locally supplied model in ./models/ over an Ultralytics download.
if [[ -f "models/${MODEL}" ]]; then
    MODEL="models/${MODEL}"
    echo "==> Using local model: ${MODEL}"
fi

if [[ ! -f "${DATA}" ]]; then
    echo "Dataset config not found: ${DATA}" >&2
    echo "Add a config under ./configs/ pointing to a dataset in ./datasets/." >&2
    exit 1
fi

# Use GPU if available; -1 lets Ultralytics auto-pick the batch size on GPU.
if python3 -c "import torch; exit(0 if torch.cuda.is_available() else 1)" 2>/dev/null; then
    DEVICE=0
    BATCH=-1
    echo "==> CUDA detected: training on GPU, batch=auto"
else
    DEVICE=cpu
    echo "==> No CUDA: training on CPU, batch=${BATCH}"
fi

echo "==> Training: model=${MODEL} data=${DATA} epochs=${EPOCHS} batch=${BATCH} imgsz=${IMGSZ} device=${DEVICE}"

yolo detect train \
    model="${MODEL}" \
    data="${DATA}" \
    epochs="${EPOCHS}" \
    batch="${BATCH}" \
    imgsz="${IMGSZ}" \
    device="${DEVICE}" \
    project="runs" \
    name="train"
