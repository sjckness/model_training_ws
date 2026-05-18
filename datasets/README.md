# datasets/

Drop your local datasets here — nothing is downloaded from the internet.

Each dataset should follow the YOLO directory layout:

```
datasets/<name>/
  images/train/   images/val/     # .jpg/.png images
  labels/train/   labels/val/     # one .txt per image (YOLO box format)
```

Then create a matching config in `../configs/` (copy
`configs/dataset.template.yaml`) and train with:

```bash
./scripts/train.sh --data configs/<name>.yaml
```

This folder is gitignored except for this file.
