# GeoDINO v0.1.0 model card

Paper: **Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**.

Authors and paper identifier: pending author-provided publication metadata.

## Intended use

Noncommercial research on English-prompted oriented object detection in remote sensing RGB imagery. This release is for local offline inference. It is not a geospatial raster processor and does not preserve or produce georeferencing.

## Interface

- Input: one 8-bit RGB image and a period-separated English category list.
- Output: predicted categories, confidence scores and four cyclic corner coordinates in original-image pixels; a rendered PNG is also saved.
- Optional explicit synonym merging and class-aware envelope NMS.
- Maximum text length: 256 BERT tokens, including special tokens.
- At most 500 raw predictions across the requested categories.
- Image resizing: pixel budget 1,638,400, 32-pixel alignment where applied; small images may be enlarged to satisfy the detector's feature-point requirement.
- No automatic tiling. Tiny-object recall may decrease when large images are downscaled.

## Checkpoint provenance

The release uses the user-selected `best_dota20_500_mAP_iter_3000.pth` checkpoint. The distributed copy retains all 908 state entries, including language encoder tensors. Full training configuration, local dataset paths, training progress and message history were removed from the checkpoint metadata. Model structure is held in the compiled runtime.

SHA256 values and byte sizes are provided in the release manifests. The model has not been quantized or converted to ONNX/TensorRT.

## Evaluation scope

The included examples and integration tests verify deployment consistency. They do not establish benchmark mAP, dataset independence, zero-shot transfer or general safety for a downstream application. No paper metric is inferred from these demonstrations.

The test host, measured timing/memory, numerical tolerances, relocation test and untested configurations are listed in `VALIDATION.md`. The tested host is Ubuntu 22.04 x86_64 with an NVIDIA RTX 4090 D. Other GPU architectures and operating systems remain unverified.

## Limitations

Detection quality depends on image resolution, viewing conditions, categories and prompt wording. Closely related category phrases can produce duplicate or ambiguous detections; use explicit synonym merging only where appropriate. Confidence is a model score, not a calibrated correctness probability.

Uncommon categories, languages other than English, free-form referring expressions, non-RGB satellite bands and very large rasters have not been validated in this release. CPU execution is not an advertised supported configuration. No application-specific accuracy guarantee is provided.

## Terms

Noncommercial distribution terms are in `LICENSE`. Third-party runtime components and dataset images retain their original terms. Source code is maintained privately. Local execution means compiled model internals and parameters can still be analyzed.
