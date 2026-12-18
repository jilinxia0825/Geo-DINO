# GeoDINO

[English](README.md) · [安装说明](INSTALL.md) · [下载模型](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.1)

**Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**

论文接收后，我们将在本仓库公开 GeoDINO 源码。

GeoDINO 根据英文类别提示词，在遥感影像中检测目标并输出旋转框。发布包已包含 Python、推理依赖和模型权重，解压后即可在本地离线推理。

**欢迎使用自己的影像尝试 GeoDINO！**

## 检测示例

![GeoDINO 定向目标检测示例](assets/examples.jpg)

上图展示建筑、汽车、飞机和船舶检测，影像选自 DIOR 和 GLHBridge。图片来源与提示词见 [examples/manifest.json](examples/manifest.json)。

## 安装与运行

需要 **Linux x86_64 或 Windows WSL2**、NVIDIA 显卡及可用驱动，预留 20 GiB 磁盘空间。无需另外安装 Python、Conda 或 CUDA Toolkit。

### Windows 先配置 WSL2

在管理员 PowerShell 中运行：

```powershell
wsl --install -d Ubuntu-22.04
```

按提示重启，打开 Ubuntu 设置用户名和密码。确认 Windows 已安装 NVIDIA 驱动，然后在 **Ubuntu 终端**中运行以下命令。

```bash
nvidia-smi
mkdir -p ~/geodino-downloads
cd ~/geodino-downloads
explorer.exe .
```

看到显卡信息后，把下方四个文件放进弹出的文件夹。保留这个 Ubuntu 终端，后续命令都在这里运行。遇到问题可查阅 [WSL2 安装说明](INSTALL.md#windows--wsl2)。

### 下载并解压

从 [Releases](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.1) 下载 `part00`、`part01`、`part02` 和 `SHA256SUMS`，在存放这四个文件的目录执行校验。

```bash
sha256sum -c SHA256SUMS
```

三个分卷都显示 `OK` 后，解压并运行汽车检测示例。

```bash
cat geodino-v0.1.1-linux-x86_64.tar.gz.part* | tar -xz
cd geodino-linux-x86_64
./geodino --image examples/car.png --prompt "car ." --output output/car
```

打开 `output/car/prediction.png` 查看旋转框，`prediction.json` 记录类别、置信度和坐标。在 WSL2 中运行 `explorer.exe .`，即可从资源管理器进入 `output/car`。

## 使用自己的影像

支持 PNG、JPEG 和 8 位 RGB TIFF。用句点分隔英文类别。Windows 路径 `C:\Images\scene.png` 在 WSL2 中写作 `/mnt/c/Images/scene.png`。

```bash
./geodino --image "/path/to/your_image.png" \
  --prompt "ship . car ." --output output/my_image
```

多个提示词指向同一类别时，可使用 `--merge-label` 统一类别并去重：

```bash
./geodino --image examples/plane.png \
  --prompt "plane . airplane . aircraft . fixed wing aircraft ." \
  --merge-label plane --output output/plane
```

默认置信度阈值为 **0.3**，按类别使用**旋转框 IoU** 做 NMS，阈值为 **0.5**。可通过 `--score-thr` 和 `--nms-iou` 调整，完整参数见 `./geodino --help`。

JSON 中的框格式为 `[x1,y1,x2,y2,x3,y3,x4,y4]`，坐标对应原图像素。

## 许可

按 [CC BY-NC 4.0](LICENSE) 提供，用于非商业科研。第三方许可见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
