# GeoDINO

[中文说明](README_zh-CN.md) · [Installation and troubleshooting](INSTALL.md) · [Download v0.1.0](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.0)

**Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**

GeoDINO detects oriented objects in remote sensing images using English category prompts. This repository provides a local, offline inference release with a compiled runtime and trained weights. The training implementation and model implementation source are maintained privately.

The author list and paper/arXiv link will be added when available. This page documents the initial inference release **v0.1.0**.

## Examples

![GeoDINO oriented detection examples](assets/examples.jpg)

The examples cover buildings, cars, aircraft and ships. Input images are unannotated originals selected from DIOR and GLHBridge. Boxes shown here are predictions from the released checkpoint, not ground-truth annotations. These examples are qualitative demonstrations and do not establish zero-shot performance or benchmark accuracy.

| Input | Dataset | Prompt | Optional merged label |
| --- | --- | --- | --- |
| `examples/building.png` | DIOR | `building .` | `building` |
| `examples/car.png` | GLHBridge | `car .` | `car` |
| `examples/plane.png` | GLHBridge | `plane . airplane . aircraft . fixed wing aircraft .` | `plane` |
| `examples/ship.png` | GLHBridge | `ship . vessel .` | `ship` |

Image provenance and original filenames are in [examples/manifest.json](examples/manifest.json). Dataset images retain their original owners' terms and are not relicensed with the model.

## Download and run locally

| Requirement | Details |
| --- | --- |
| Operating system | Tested on Ubuntu 22.04 x86_64 Linux |
| GPU | NVIDIA GPU with a working driver; validated on RTX 4090 D |
| Disk space | Allow at least 20 GiB for the download, extraction and outputs |
| Runtime | Python, Conda and inference libraries are bundled; no separate CUDA toolkit is needed |

Run `uname -m` (expected: `x86_64`) and `nvidia-smi` before downloading. Follow the complete [installation guide](INSTALL.md) for resumable downloads, GPU selection, permissions and common errors. Native Windows/macOS and other GPU models have not been validated.

Use the **Linux x86_64 offline release** from this repository's [Releases](https://github.com/jilinxia0825/Geo-DINO/releases). Download all parts named `geodino-v0.1.0-linux-x86_64.tar.gz.part*` and `SHA256SUMS` into one directory.

```bash
sha256sum -c SHA256SUMS
cat geodino-v0.1.0-linux-x86_64.tar.gz.part* | tar -xz
cd geodino-linux-x86_64
./geodino --help
./geodino --image examples/car.png --prompt "car ." --output output/car
```

The bundled car example produces **475 detections** on the tested environment with the defaults. Results are saved as `output/car/prediction.png` and `output/car/prediction.json`. Each CLI invocation loads a new model, so the first result can take longer than the forward-pass timing in the report.

The archive includes Python, inference dependencies, tokenizer resources and trained weights. Python, Conda, the research repository and internet access are not required at inference time. A working NVIDIA driver and a compatible Linux system are required. Extract to a writable directory; the first launch sets up the bundled runtime. After that first launch, keep the directory in place, or extract a fresh copy before moving it.

The tested host is Ubuntu 22.04 x86_64 with an NVIDIA GeForce RTX 4090 D. Other GPU models, native Windows and macOS have not been validated. The bundled PyTorch runtime uses CUDA 11.7; a separate CUDA toolkit installation is not required. See [MODEL_CARD.md](MODEL_CARD.md) for input limits and validation scope.

## Prompt examples

Multiple categories are separated by periods:

```bash
./geodino --image examples/car.png \
  --prompt "car . building ." --output output/multiple
```

To treat several phrases as synonyms of one category, request an explicit merged output label:

```bash
./geodino --image examples/plane.png \
  --prompt "plane . airplane . aircraft . fixed wing aircraft ." \
  --merge-label plane --output output/plane

./geodino --image examples/ship.png \
  --prompt "ship . vessel ." --merge-label ship --output output/ship
```

Use `--merge-label` only when all phrases describe the same category. Otherwise each phrase is a separate category. Prompts are limited to 256 BERT tokens, including special tokens. This release accepts English category lists; sentence grounding and translated prompts are not validated.

## Outputs and controls

**The model's internal `test_cfg.max_per_img` is 500. This is the total raw detection limit per image across all prompt categories, before the CLI applies score filtering and NMS.** It is not 500 per category and is fixed in this release.

Each invocation writes:

- `prediction.png`: the input image with oriented detection boxes.
- `prediction.json`: categories, confidence scores, four-corner boxes, timing and parameters.

`bbox` contains `[x1, y1, x2, y2, x3, y3, x4, y4]` in **original-image pixel coordinates**. The four vertices follow the box perimeter. They are not geographic coordinates. `label` indexes the prompt categories and may still distinguish synonyms when `category` has been merged.

```bash
./geodino --image examples/ship.png --prompt "ship ." \
  --score-thr 0.4 --nms-iou 0.5 \
  --device cuda:0 --memory-fraction 0.8 --output output/custom
```

Defaults: score threshold 0.30, class-aware envelope-IoU NMS 0.50 and at most 500 raw detections per image across all categories. NMS uses the axis-aligned envelopes of the oriented boxes. `--nms-iou 0` disables it. With `--merge-label`, synonyms are merged before NMS. `--memory-fraction` limits the fraction of total GPU memory available to this process; it does not reserve that amount.

PNG and JPEG are supported. TIFF inputs must be ordinary 8-bit RGB images. Convert multispectral, floating-point or 16-bit imagery to a suitable RGB visualization first. Large images are resized to a pixel budget of 1,638,400; automatic tiling is not included. Whole-image resizing may reduce small-object recall in large scenes.

## Validation

The release is checked against the selected original checkpoint on the four examples, a multi-category prompt, a small image and a wide image. Checks cover raw box/score/label equivalence, class-aware NMS, empty results, compiled imports, offline operation and runtime relocation. This is inference validation, not a rerun of the paper's benchmark evaluation. Details and measured results are recorded in [VALIDATION.md](VALIDATION.md).

A Dockerfile is included as an optional packaging route. Its build/run status is stated separately in the validation report.

## License and citation

The GeoDINO weights and project-owned runtime contributions are provided under [CC BY-NC 4.0](LICENSE) for noncommercial use, including noncommercial research. Third-party components retain their own licenses; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the bundled `licenses/` directory.

Please cite the paper title above and this repository when using GeoDINO. A complete citation will be added with the author list and paper identifier. Compiled distribution does not guarantee that model structure or weights cannot be inspected or recovered.
