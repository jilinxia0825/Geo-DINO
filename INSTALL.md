# Install GeoDINO

[English overview](README.md) · [中文说明](README_zh-CN.md)

The package includes Python, model weights, tokenizer and inference libraries. You need an x86_64 Linux environment, an NVIDIA GPU with a working driver, and 20 GiB of free disk space.

## Windows / WSL2

Use WSL2 to run the Linux package on Windows 11 or an up-to-date Windows 10 system.

1. Install or update the **Windows NVIDIA graphics driver**.
2. Open **PowerShell as Administrator** and run:

   ```powershell
   wsl --install -d Ubuntu-22.04
   wsl --update
   ```

3. Restart if requested. Open **Ubuntu** and finish creating your Linux username and password. Check in PowerShell that Ubuntu uses WSL version 2:

   ```powershell
   wsl --list --verbose
   ```

   If it shows version 1, run `wsl --set-version Ubuntu-22.04 2`.

4. In the **Ubuntu terminal**, install the standard system libraries and check the GPU:

   ```bash
   sudo apt-get update
   sudo apt-get install -y libgl1 libglib2.0-0 libgomp1
   nvidia-smi
   ```

   If the command is not found, try `/usr/lib/wsl/lib/nvidia-smi`. WSL uses the Windows NVIDIA driver; do not install a Linux NVIDIA display driver inside WSL.

5. If you download through a Windows browser, open a folder in the Ubuntu home directory from the **Ubuntu terminal**.

   ```bash
   mkdir -p ~/geodino-downloads
   cd ~/geodino-downloads
   explorer.exe .
   ```

   Copy the four [release files](#download-and-extract) into this folder in File Explorer. Return to the same Ubuntu terminal to verify and extract them.

Official setup references: [Microsoft CUDA in WSL](https://learn.microsoft.com/en-us/windows/ai/directml/gpu-cuda-in-wsl) and [NVIDIA WSL guide](https://docs.nvidia.com/cuda/wsl-user-guide/index.html).

## Linux

Ubuntu 22.04 x86_64 is the reference environment. Check that `nvidia-smi` displays your GPU. No separate CUDA toolkit, Python or Conda installation is required.

## Download and extract

Download these four files from [v0.1.1](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.1) into one folder:

```text
geodino-v0.1.1-linux-x86_64.tar.gz.part00
geodino-v0.1.1-linux-x86_64.tar.gz.part01
geodino-v0.1.1-linux-x86_64.tar.gz.part02
SHA256SUMS
```

Alternatively, download from a Linux or WSL terminal:

```bash
mkdir -p ~/geodino-downloads
cd ~/geodino-downloads
release_url="https://github.com/jilinxia0825/Geo-DINO/releases/download/v0.1.1"
for name in geodino-v0.1.1-linux-x86_64.tar.gz.part00 \
            geodino-v0.1.1-linux-x86_64.tar.gz.part01 \
            geodino-v0.1.1-linux-x86_64.tar.gz.part02 SHA256SUMS
do
  curl --fail --location --retry 3 --continue-at - \
    --output "$name" "$release_url/$name" || break
done
```

In the folder containing all four files, verify the download.

```bash
sha256sum -c SHA256SUMS
```

Once all three parts report `OK`, extract the package and check the version.

```bash
cat geodino-v0.1.1-linux-x86_64.tar.gz.part00 \
    geodino-v0.1.1-linux-x86_64.tar.gz.part01 \
    geodino-v0.1.1-linux-x86_64.tar.gz.part02 | tar -xz
cd geodino-linux-x86_64
./geodino --version
```

The version should print `0.1.1`. To move the installation after first launch, extract a fresh copy at the new location.

GitHub's automatic “Source code” archives contain this homepage and examples. Download the three binary parts above to get the runnable model.

## Run inference

```bash
./geodino --image examples/car.png --prompt "car ." --output output/car
```

Open `output/car/prediction.png` for the overlay and `prediction.json` for categories, scores and four-corner coordinates. In WSL, run `explorer.exe .` and open `output/car` in File Explorer.

To detect ships in a Windows image at `C:\Images\scene.png`, use its WSL path.

```bash
./geodino --image "/mnt/c/Images/scene.png" --prompt "ship ." --output output/scene
```

Use `--image "/path/to/image.png"` for your own image. English category phrases are separated by periods, for example `"car . building ."`. For synonyms of one category, add `--merge-label`:

```bash
./geodino --image examples/ship.png \
  --prompt "ship . vessel ." --merge-label ship --output output/ship
```

Only merge phrases that refer to the same category. For example, do not merge `ship . car .`.

| Option | Purpose | Default |
| --- | --- | --- |
| `--score-thr` | Minimum confidence score | `0.3` |
| `--nms-iou` | Per-category rotated-box IoU threshold; `0` disables NMS | `0.5` |
| `--device` | Select an accessible GPU, for example `cuda:1` | `cuda:0` |

Use PNG, JPEG or 8-bit RGB TIFF inputs. For very large scenes, crop into smaller images before inference when small objects matter; this release resizes the whole image and does not automatically tile it.

## Troubleshooting

| Problem | Action |
| --- | --- |
| Checksum fails or extraction ends early | Download the failed part again, then verify and extract. |
| GPU unavailable in WSL | Update the Windows NVIDIA driver and WSL; confirm Ubuntu uses WSL2. |
| `libGL.so.1`, GLib or OpenMP library missing | On Ubuntu, run the library installation command below. |
| CUDA out of memory | Choose a free GPU with `--device` or try a smaller image. |
| No detections | Check category spelling and try a lower `--score-thr`. |
| Failure after moving the installation | Extract a fresh copy at the destination. |

For missing Ubuntu system libraries:

```bash
sudo apt-get update
sudo apt-get install -y libgl1 libglib2.0-0 libgomp1
```

For help, open an issue with your command, error message, GPU model and `./geodino --version`.
