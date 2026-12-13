# Install and run GeoDINO v0.1.0

[Project overview](README.md) · [中文说明](README_zh-CN.md)

Use the native offline package first. It contains the model, Python, tokenizer and inference libraries. You do not need the research code, a Conda environment, `pip install`, or a separate CUDA toolkit. You do need a working NVIDIA driver and standard Linux system libraries.

## 1. Check your machine

Open a terminal on the machine that will run inference:

```bash
uname -m
cat /etc/os-release
nvidia-smi
df -h .
```

- Architecture: `x86_64`. ARM/aarch64 is not supported by this binary.
- Validated operating system: Ubuntu 22.04.5 LTS. Other distributions/versions have not been tested.
- Validated GPU: NVIDIA GeForce RTX 4090 D. Other GPU models have not been tested. Native Windows, macOS and CPU inference are not supported configurations for this release.
- `nvidia-smi` must show your GPU and driver successfully. If it fails, fix the driver before installing GeoDINO. Ubuntu provides an [official NVIDIA driver installation guide](https://ubuntu.com/server/docs/how-to/graphics/install-nvidia-drivers/); contact your administrator on shared servers.
- Keep at least 20 GiB of free disk space for the roughly 3.87 GiB download, extracted runtime and outputs.

The bundled CUDA runtime is 11.7. The CUDA version shown by `nvidia-smi` can be newer; it does not need to display exactly 11.7. Driver/runtime compatibility is described in [NVIDIA's compatibility documentation](https://docs.nvidia.com/deploy/cuda-compatibility/latest/minor-version-compatibility.html). Your GPU must also be supported by the bundled PyTorch and operators, so a working `nvidia-smi` alone is not a guarantee for an untested GPU.

## 2. Download all release parts

Open [release v0.1.0](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.0) and download these four files into the same directory:

```text
geodino-v0.1.0-linux-x86_64.tar.gz.part00
geodino-v0.1.0-linux-x86_64.tar.gz.part01
geodino-v0.1.0-linux-x86_64.tar.gz.part02
SHA256SUMS
```

The first two parts are 1,610,612,736 bytes each; the last is 939,112,196 bytes. Download the binary parts from **Assets**. GitHub's automatically generated **Source code** ZIP/tar files contain the paper homepage and examples, not the runnable model.

For a terminal download with resume support, use Bash and `curl`:

```bash
mkdir -p geodino-downloads
cd geodino-downloads
release_url="https://github.com/jilinxia0825/Geo-DINO/releases/download/v0.1.0"
for name in geodino-v0.1.0-linux-x86_64.tar.gz.part00 \
            geodino-v0.1.0-linux-x86_64.tar.gz.part01 \
            geodino-v0.1.0-linux-x86_64.tar.gz.part02 SHA256SUMS
do
  curl --fail --location --retry 3 --continue-at - \
    --output "$name" "$release_url/$name" || break
done
```

Run the same download command again to resume an interrupted download. On slow networks, downloading the parts separately in a browser is also supported. You can download on another machine and transfer all four files to the offline inference machine.

## 3. Verify and extract

In the download directory:

```bash
sha256sum -c SHA256SUMS
```

Continue only after **all three parts report `OK`**. If a part fails, download that part again and repeat verification.

```bash
cat geodino-v0.1.0-linux-x86_64.tar.gz.part00 \
    geodino-v0.1.0-linux-x86_64.tar.gz.part01 \
    geodino-v0.1.0-linux-x86_64.tar.gz.part02 | tar -xz
cd geodino-linux-x86_64
./geodino --version
./geodino --help
```

The version command should print `0.1.0`. Extract to a writable directory with executable-file support. The first launch relocates the bundled runtime into that directory. Keep it in place afterwards; if you want to move the installation, extract a fresh copy at the final location. Do not activate or modify the bundled Python environment.

## 4. Run the included example

From the extracted `geodino-linux-x86_64` directory:

```bash
./geodino --image examples/car.png --prompt "car ." --output output/car
```

The program prints a small JSON summary and saves:

```text
output/car/prediction.png
output/car/prediction.json
```

The tested car example returns 475 detections at the defaults. Open the PNG to inspect boxes and the JSON for coordinates and confidence scores. Example results are in `examples/expected/`. Each command loads a new model; allow time for imports, model loading and the first GPU forward pass. Nothing is downloaded during inference.

## 5. Select a GPU

The default device is `cuda:0`, the first visible GPU. To use physical GPU 1:

```bash
CUDA_VISIBLE_DEVICES=1 ./geodino --device cuda:0 \
  --image examples/car.png --prompt "car ." --output output/car_gpu1
```

`CUDA_VISIBLE_DEVICES=1` exposes physical GPU 1 as local `cuda:0`; do not combine it with `--device cuda:1`. Select a GPU with available memory using `nvidia-smi`. The validation suite observed roughly 1.35 GiB allocated and 2.30 GiB reserved GPU memory on its inputs; this is not a universal minimum. Reserve additional headroom for your inputs and other workloads.

## 6. Use your own image and prompts

Use an absolute path when your image is outside the extracted directory:

```bash
./geodino --image "/absolute/path/my_image.png" \
  --prompt "ship . car ." --score-thr 0.3 --output output/my_image
```

Separate English category phrases with periods. The 500 raw-box limit is shared across all requested categories, then confidence filtering and class-aware envelope NMS are applied. A final count below 500 is expected. The limit is fixed in v0.1.0; this release has no `--max-per-image` override.

If multiple phrases are synonyms of the same object type, merge them explicitly:

```bash
./geodino --image examples/plane.png \
  --prompt "plane . airplane . aircraft . fixed wing aircraft ." \
  --merge-label plane --output output/plane
```

Do not use `--merge-label` for unrelated classes such as `ship . car .`. Input text must fit within 256 BERT tokens. Use ordinary 8-bit RGB PNG/JPEG images; TIFF must also be ordinary 8-bit RGB. Multispectral/16-bit imagery requires conversion to RGB first. Large images are resized to a pixel budget of 1,638,400 and are not automatically tiled.

## 7. Understand the output

`prediction.json` includes the image dimensions, prompt, thresholds, detection count and `instances` array. Each instance contains `category`, `score`, `label` and `bbox`.

`bbox` is `[x1, y1, x2, y2, x3, y3, x4, y4]`: four vertices around an oriented box in original-image pixel coordinates. The values are not longitude/latitude. `label` indexes the prompt phrases; `category` uses the merged name if requested. No detections is a valid result: the program still saves the PNG and an empty `instances` array.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| `nvidia-smi` fails / CUDA unavailable | Install or repair the NVIDIA driver with your administrator; check that a GPU is accessible in the current session. |
| `Exec format error` | Check `uname -m`; use x86_64 Linux, not ARM, Windows or macOS. |
| Permission denied | Extract into a writable directory on a filesystem that allows executables; `chmod +x geodino` repairs a lost launcher execute bit. A `noexec` mount requires a different installation location. |
| Checksum failure / unexpected end of archive | One or more parts are missing or incomplete. Re-download the failed part, verify all three, then extract again. |
| Model weights/runtime missing | Keep the entire extracted directory together. Download all three binary assets; the GitHub Source code ZIP is insufficient. |
| `libGL.so.1`, GLib or OpenMP library missing | Install the standard Ubuntu libraries listed below, then retry. |
| CUDA out of memory | Select an emptier GPU or start with a smaller RGB image. A very low `--memory-fraction` also causes allocation failures; the default is 0.8. |
| `no kernel image` / unsupported GPU | This GPU may be incompatible with the bundled operators; report the GPU and driver information. Other architectures have not been validated. |
| Nothing detected | Verify image quality and category spelling, try a lower score threshold, and inspect the original resolution. Prompt wording and image scale affect detection. |
| Works before moving the directory | Extract a fresh copy in its final location; first-launch runtime relocation binds that copy to its installation directory. |

If a standard system library is missing on Ubuntu, an administrator can install it with:

```bash
sudo apt-get update
sudo apt-get install -y libgl1 libglib2.0-0 libgomp1
```

When reporting a problem, include the exact command, complete error, `uname -m`, OS version, `nvidia-smi` output and `./geodino --version`. Do not include private images unless you want to share them.

## Optional Docker packaging

The included `Dockerfile` is optional and has not been build/run tested on the validation host. It requires Docker and NVIDIA Container Toolkit already configured on your machine. Build from the **extracted binary directory**, never the private development project:

```bash
docker build -t geodino:0.1.0 .
docker run --rm --gpus all \
  -v "$PWD/examples:/input:ro" -v "$PWD/output:/output" \
  geodino:0.1.0 --image /input/car.png --prompt "car ." --output /output/car
```

The native package above is the tested installation route. See [VALIDATION.md](VALIDATION.md) for the precise test scope and [LICENSE](LICENSE) for noncommercial terms.
