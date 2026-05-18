# YOLO Training Environment

A Docker framework for training YOLO (Ultralytics) object detection models.
The container ships only the framework — you supply models and datasets
locally. CPU and GPU variants are included.

---

## Quick start

```bash
git clone <repo-url> && cd model_training_ws
docker compose build yolo-gpu
cp configs/dataset.template.yaml configs/mydata.yaml
docker compose run --rm yolo-gpu ./scripts/train.sh --data configs/mydata.yaml
```

Before the last command, edit `configs/mydata.yaml` and place your dataset
under `datasets/` (see [Add a dataset](#4-add-a-dataset)). Swap `yolo-gpu` for
`yolo-cpu` if you have no GPU.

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

## Monitoring with TensorBoard

`scripts/tensorboard.sh` launches TensorBoard against `./runs/`, bound to
`0.0.0.0:6006` so it is reachable from the host browser. Publish the port when
running it:

```bash
docker compose run --rm -p 6006:6006 yolo-gpu ./scripts/tensorboard.sh
```

Then open <http://localhost:6006> in your browser. On Windows with Docker
Desktop / WSL2, `localhost` is forwarded automatically — the same URL works in
your Windows browser while the container runs.

## Resume training

If a run is interrupted, `scripts/resume.sh` finds the newest `last.pt`
checkpoint under `./runs/`, prints the path it picked, and resumes from it:

```bash
docker compose run --rm yolo-gpu ./scripts/resume.sh
```

It exits with an error if no checkpoint is found.

## Troubleshooting

**Windows / WSL2**

- Run the project from inside the WSL2 filesystem (e.g. `~/projects/...`), not
  a `/mnt/c/...` path — bind mounts on `/mnt/c` are slow and can break file
  permissions.
- GPU training needs an up-to-date NVIDIA driver on Windows plus the NVIDIA
  Container Toolkit; WSL2 exposes the GPU through it. Verify with
  `docker compose run --rm yolo-gpu nvidia-smi`.
- If TensorBoard is unreachable, confirm you passed `-p 6006:6006` and that no
  other process holds port 6006.
- Bind-mounted files are owned by UID 1000 inside the container (`trainer`);
  matching your host user UID 1000 keeps `runs/` writable from both sides.

**Low VRAM (out-of-memory errors)**

- Lower the batch size: `--batch 8` or `--batch 4`.
- Reduce image size: `--imgsz 416` (default is 640).
- Train with mixed precision to cut memory use — append `amp=True` to the
  `yolo` command in `scripts/train.sh` (Ultralytics enables AMP by default;
  keep it on for low-VRAM GPUs).
- Prefer a smaller model variant, e.g. `yolo26n.pt` over `yolo26s/m`.

Example low-VRAM run:

```bash
docker compose run --rm yolo-gpu ./scripts/train.sh \
  --data configs/mydata.yaml --batch 4 --imgsz 416
```

---

## Folder layout

```
configs/    dataset config files (.yaml)
datasets/   your datasets        (you add these)
models/     your model weights   (you add these)
runs/       training outputs     (created automatically)
scripts/    train.sh        training launcher
            resume.sh       resume an interrupted run
            tensorboard.sh  launch TensorBoard
```
