# GeoDINO v0.1.0 — offline inference release

Paper: **Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**.

This release provides a Linux x86_64 / NVIDIA GPU package for local image-and-text oriented detection. It includes a native launcher, a compiled model runtime, trained weights, offline tokenizer resources and bundled Python dependencies. The model/training implementation source is not distributed.

## Download assets

Download all three `geodino-v0.1.0-linux-x86_64.tar.gz.part00`, `.part01` and `.part02` files and `SHA256SUMS`. Total compressed size is 4,160,337,668 bytes (about 3.87 GiB). Each part is below GitHub's per-asset limit.

Verify checksums, concatenate the parts and extract using the commands in `README.md`. `release-manifest.json` records the exact sizes and digests. The release includes all trained language encoder parameters; no separate model download is required.

Start with the [English installation guide](https://github.com/jilinxia0825/Geo-DINO/blob/main/INSTALL.md) or [中文使用说明](https://github.com/jilinxia0825/Geo-DINO/blob/main/README_zh-CN.md). Do not install Python, Conda or a separate CUDA toolkit for this package. A working NVIDIA driver is required. The internal `max_per_img` setting is **500 total raw boxes per image across all categories**.

## Included

- One-image English prompt inference, oriented overlays and JSON corner coordinates.
- Multi-category prompts and explicit synonym merging.
- Four reproducible example inputs with expected predictions.
- Noncommercial model license and third-party notices.
- Deployment validation report and runtime dependency inventory.

## Validation and limits

The original, standalone, compiled and bundled-runtime implementations agree exactly on seven integration cases. All four examples also run through the native command-line interface. Details are in `VALIDATION.md`.

Tested on Ubuntu 22.04.5 and NVIDIA RTX 4090 D. Docker, other GPU models, native Windows/macOS, CPU inference and a second physical machine have not been validated. The package does not include automatic large-image tiling.

The paper's author list, complete citation and arXiv link will be added when supplied by the authors. This release does not claim to rerun the paper's benchmark evaluation.
