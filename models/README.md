# models/

Drop model weights here to use them without an internet download.

`scripts/train.sh` checks this folder first: if `--model yolo26n.pt` matches a
file at `models/yolo26n.pt`, that file is used. Otherwise the name is passed to
Ultralytics, which downloads the official weights once.

Use it for:
- Pretrained checkpoints you already have (e.g. `yolo26n.pt`, `yolo26s.pt`).
- Resuming from a previous run's `runs/train*/weights/best.pt`.
- Custom or fine-tuned weights.

This folder is gitignored except for this file.
