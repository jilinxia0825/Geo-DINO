# GeoDINO

[中文说明](README_zh-CN.md) · [Installation](INSTALL.md) · [Download](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.1)

**Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**

We will release the GeoDINO source code here once the paper is accepted.

GeoDINO detects oriented objects in remote sensing images using English category prompts. Download the offline package to run inference locally; Python, dependencies and model weights are included.

**You are welcome to try GeoDINO on your own images!**

## Examples

![GeoDINO oriented detection examples](assets/examples.jpg)

Examples of building, car, aircraft and ship detection on DIOR and GLHBridge images. Image sources and prompts are listed in [examples/manifest.json](examples/manifest.json).

## Quick start

Use **Linux x86_64 or Windows with WSL2**, an NVIDIA GPU and a working NVIDIA driver. Allow 20 GiB of disk space. No separate Python, Conda or CUDA toolkit installation is needed. For Windows setup, see [Windows / WSL2](INSTALL.md#windows--wsl2).

Download `part00`, `part01`, `part02` and `SHA256SUMS` from [Releases](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.1) into one folder. Verify the files in that folder using a Linux or WSL terminal.

```bash
sha256sum -c SHA256SUMS
```

Once all three parts report `OK`, extract the package and run the car example.

```bash
cat geodino-v0.1.1-linux-x86_64.tar.gz.part* | tar -xz
cd geodino-linux-x86_64
./geodino --image examples/car.png --prompt "car ." --output output/car
```

Results are saved as `output/car/prediction.png` and `output/car/prediction.json`.

## Try your own image

Use a PNG, JPEG or 8-bit RGB TIFF. Separate English category names with periods:

```bash
./geodino --image "/path/to/your_image.png" \
  --prompt "ship . car ." --output output/my_image
```

For synonyms of one category, use `--merge-label` to combine their detections and remove duplicates:

```bash
./geodino --image examples/plane.png \
  --prompt "plane . airplane . aircraft . fixed wing aircraft ." \
  --merge-label plane --output output/plane
```

The default score threshold is **0.3**; NMS uses **rotated-box IoU**, separately for each category, at **0.5**. Adjust them with `--score-thr` and `--nms-iou`. Use `./geodino --help` for all options.

The JSON contains categories, scores and oriented boxes as `[x1,y1,x2,y2,x3,y3,x4,y4]` in original-image pixels.

## License

For noncommercial research under [CC BY-NC 4.0](LICENSE). Third-party terms are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
