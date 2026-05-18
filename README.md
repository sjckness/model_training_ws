# YOLO Training Environment

A Docker framework for training YOLO (Ultralytics) object detection models.
The container ships only the framework — you supply models and datasets
locally. CPU and GPU variants are included.

---

## 1. Requirements

- Docker + the Docker Compose plugin (`docker compose`).
- For GPU training: an NVIDIA GPU and the
  [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html).

## 2. Build the image

```bash
docker compose build yolo-cpu   # CPU only
docker compose build yolo-gpu   # NVIDIA GPU (CUDA 12.4 + cuDNN)
```

Use `yolo-cpu` or `yolo-gpu` consistently in the commands below.

## 3. Add a model

The default model is `yolo26n.pt`. To train fully offline, put the weight file
in `models/`:

```
models/yolo26n.pt
```

If the model isn't in `models/`, Ultralytics downloads the official weights
once on first use. Custom or fine-tuned checkpoints go in `models/` too.

## 4. Add a dataset

Put your dataset under `datasets/` in YOLO format:

```
datasets/mydata/
  images/train/   images/val/     # image files
  labels/train/   labels/val/     # one .txt per image, YOLO box format
```

Then describe it in a config file. Copy the template and edit it:

```bash
cp configs/dataset.template.yaml configs/mydata.yaml
```

Set `path`, `train`/`val`, and the `names` (class index → name) to match your
dataset. `configs/coco.yaml` is included as a worked 80-class example.

## 5. Train

```bash
docker compose run --rm yolo-gpu ./scripts/train.sh --data configs/mydata.yaml
```

(Use `yolo-cpu` if you built the CPU image.)

Optional overrides:

```bash
docker compose run --rm yolo-gpu ./scripts/train.sh \
  --model yolo26s.pt \
  --data configs/mydata.yaml \
  --epochs 50 \
  --batch 32 \
  --imgsz 640
```

Defaults: `yolo26n.pt`, 100 epochs, batch 16 (auto on GPU), image size 640.
To set defaults permanently, copy `.env.example` to `.env` and edit it.

## 6. View results

Training output lands in `runs/train/` — metrics, plots, and
`weights/best.pt` + `weights/last.pt`.

Live dashboard with TensorBoard:

```bash
docker compose run --rm -p 6006:6006 yolo-cpu tensorboard --logdir runs --host 0.0.0.0
```

Then open <http://localhost:6006>.

---

## Folder layout

```
configs/    dataset config files (.yaml)
datasets/   your datasets        (you add these)
models/     your model weights   (you add these)
runs/       training outputs     (created automatically)
scripts/    train.sh launcher
```
