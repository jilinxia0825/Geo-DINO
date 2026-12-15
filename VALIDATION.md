# GeoDINO v0.1.1 deployment tests

Reference environment: Ubuntu 22.04 x86_64, NVIDIA RTX 4090 D, Python 3.8.20, PyTorch 1.13.0 / CUDA 11.7, MMCV 2.1.0.

## Results

The standalone and compiled offline runtimes were checked against the original checkpoint's seven saved reference cases. Maximum absolute differences in raw box coordinates, scores and labels were all **0**.

Counts after score filtering at 0.3 and class-aware rotated IoU NMS at 0.5:

| Input | Detections |
| --- | ---: |
| building | 286 |
| car | 479 |
| plane | 16 |
| ship | 145 |
| multi_category | 488 |
| small | 0 |
| wide | 53 |

## Checks passed

- Nine focused tests: rotated overlap, duplicate removal, separate classes, merged synonyms, threshold control, disabled NMS, empty predictions and prompt handling.
- Native CLI inference on all four examples, plus empty results and three invalid-input cases.
- Offline integration with network connections blocked.
- Bundled interpreter and compiled-module imports, without loading the research checkout or its Python environment.
- Source exclusion: 53 compiled project modules; no project Python/C implementation files in the distributed application.
- Unchanged checkpoint tensors and verified weight SHA256.

## Windows

Windows runs the Linux package through WSL2. The launcher includes WSL NVIDIA driver discovery; setup follows Microsoft and NVIDIA's WSL instructions in [INSTALL.md](INSTALL.md#windows--wsl2). A Windows host was not available for a hardware smoke test.
