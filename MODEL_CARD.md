# GeoDINO model

Paper: **Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**.

## Inputs and outputs

- Input: an RGB image and English category phrases separated by periods.
- Output: categories, confidence scores, four-corner boxes in original-image pixels, and a rendered PNG.
- Postprocessing: score threshold 0.3 and class-aware rotated IoU NMS at 0.5. Optional synonym merging takes place before NMS.
- Text encoder capacity: 256 BERT tokens including special tokens. The training prompt sampler uses a separate 128-token budget.
- Image preprocessing: the original test configuration's 1,638,400-pixel budget (1280 × 1280), with aspect-preserving resizing and feature-size alignment. Automatic tiling is not included.

## Model weights

The release uses `best_dota20_500_mAP_iter_3000.pth`. All 908 trained state entries are retained, including the language encoder. Training-only metadata was removed. Weight SHA256 and file size are in [model-manifest.json](model-manifest.json).

Runtime v0.1.1 updates postprocessing and WSL driver discovery; model weights are unchanged from v0.1.0. Deployment test results are in [VALIDATION.md](VALIDATION.md).

## Terms

For noncommercial research under [CC BY-NC 4.0](LICENSE). Third-party components and example images retain their respective terms. Model and training source are maintained privately.
