# GeoDINO 本地推理模型

[English](README.md) · [完整安装与排错指南（英文）](INSTALL.md) · [下载 v0.1.0](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.0)

论文：**Open-Vocabulary Oriented Object Detection in Remote Sensing Imagery via Consistency-Guided Incomplete Annotation Handling**。

输入遥感 RGB 影像和英文类别提示词，输出带旋转框的检测图与 JSON 结果。发布包包含编译后的模型实现、权重、Python、分词器和推理依赖，可以在本地离线运行。训练和模型实现源码保持私有。作者列表、完整引用和 arXiv 链接将在提供后补充。

![GeoDINO 检测示例](assets/examples.jpg)

## 一、先检查环境

当前验证环境为 **Ubuntu 22.04.5 x86_64 + NVIDIA RTX 4090 D**。其他 GPU 尚未验证，Windows、macOS、ARM 和 CPU 推理不属于本版支持配置。

```bash
uname -m
nvidia-smi
df -h .
```

`uname -m` 应输出 `x86_64`；`nvidia-smi` 应正常显示 GPU 和驱动。建议至少准备 **20 GiB 空闲磁盘**，用于约 3.87 GiB 下载文件、解压后的环境和检测结果。

**不需要安装 Python、Conda、MMCV，也不需要另外安装 CUDA Toolkit。** 需要已正常工作的 NVIDIA 驱动和常规 Ubuntu 系统库。发布包内 CUDA 运行时为 11.7，`nvidia-smi` 显示的 CUDA 版本可以更高；详见 [NVIDIA 兼容性说明](https://docs.nvidia.com/deploy/cuda-compatibility/latest/minor-version-compatibility.html)。

## 二、下载全部分卷

打开 [v0.1.0 的 Release 页面](https://github.com/jilinxia0825/Geo-DINO/releases/tag/v0.1.0)，在 **Assets** 中下载以下四个文件，放在同一个目录：

```text
geodino-v0.1.0-linux-x86_64.tar.gz.part00
geodino-v0.1.0-linux-x86_64.tar.gz.part01
geodino-v0.1.0-linux-x86_64.tar.gz.part02
SHA256SUMS
```

不要只下载 GitHub 自动生成的 **Source code** ZIP：其中是论文主页和示例，不包含可运行模型。支持断点续传的终端下载命令见 [INSTALL.md](INSTALL.md#2-download-all-release-parts)。也可以在联网电脑下载后，将四个文件一起复制到离线机器。

## 三、校验并解压

在存放下载文件的目录运行：

```bash
sha256sum -c SHA256SUMS
```

**确认三个分卷全部显示 `OK` 后**，再执行：

```bash
cat geodino-v0.1.0-linux-x86_64.tar.gz.part00 \
    geodino-v0.1.0-linux-x86_64.tar.gz.part01 \
    geodino-v0.1.0-linux-x86_64.tar.gz.part02 | tar -xz
cd geodino-linux-x86_64
./geodino --version
./geodino --help
```

版本应输出 `0.1.0`。首次启动会自动整理随包环境，请解压到可写、允许执行程序的目录。首次启动后保持整个目录位置不变；如需移动安装位置，请在新位置重新解压原始分卷。

## 四、先跑自带示例

```bash
./geodino --image examples/car.png --prompt "car ." --output output/car
```

成功后会生成：

```text
output/car/prediction.png
output/car/prediction.json
```

测试环境中，该车辆示例在默认参数下得到 475 个检测框。首次运行需要导入依赖、加载模型和执行首次 GPU 计算，请耐心等待。每次命令都会重新加载模型，推理过程不需要联网。

## 五、换成自己的影像

```bash
./geodino --image "/absolute/path/my_image.png" \
  --prompt "ship . car ." --score-thr 0.3 --output output/my_image
```

提示词使用英文，不同类别之间以英文句点分隔。需要把多个同义词合并为一个类别时：

```bash
./geodino --image examples/plane.png \
  --prompt "plane . airplane . aircraft . fixed wing aircraft ." \
  --merge-label plane --output output/plane
```

`--merge-label` 只用于同一类别的同义词，不要用于 `ship . car .` 这种不同类别。

**模型内部设置为 `test_cfg.max_per_img=500`：每张影像的所有提示类别合计最多 500 个原始候选框。** 之后按置信度和 NMS 过滤，因此最终结果可能少于 500；不是每类各 500。本版上限固定，没有 `--max-per-image` 参数。

支持普通 8 位 RGB PNG/JPEG；TIFF 也必须是普通 8 位 RGB。16 位、多光谱和浮点栅格应先转为合适的 RGB 图像。提示词最多 256 个 BERT token。大图会按 1,638,400 像素预算缩放，**未提供自动切片**，整幅缩小可能漏掉小目标。

## 六、选择 GPU 和理解参数

默认使用第一张可见 GPU，即 `cuda:0`。例如使用物理 GPU 1：

```bash
CUDA_VISIBLE_DEVICES=1 ./geodino --device cuda:0 \
  --image examples/car.png --prompt "car ." --output output/car_gpu1
```

设置 `CUDA_VISIBLE_DEVICES=1` 后，该物理 GPU 在进程内编号为 `cuda:0`。用 `nvidia-smi` 检查空闲显存。测试样例峰值约为 1.35 GiB 已分配、2.30 GiB 保留显存，这些是实测值，不是所有输入和硬件的统一最低要求。

| 参数 | 默认值 | 作用 |
| --- | --- | --- |
| `--score-thr` | `0.3` | 保留分数不低于阈值的候选框 |
| `--nms-iou` | `0.5` | 按类别使用旋转框外接水平矩形的 IoU 去重；`0` 关闭 |
| `--merge-label` | 不合并 | 将所有提示短语当成同类的同义词，并在去重前合并 |
| `--device` | `cuda:0` | 选择当前进程可见的 GPU |
| `--memory-fraction` | `0.8` | 进程可用显存占总显存的比例上限，不会预占全部额度 |

JSON 中 `bbox` 为原图像素坐标 `[x1,y1,x2,y2,x3,y3,x4,y4]`，沿旋转框周边排列，不是经纬度。`score` 为模型分数，`label` 对应提示词序号，`category` 是类别名或指定的合并名称。没有检测到目标时也会正常保存图片和空结果 JSON。

## 七、常见问题

| 问题 | 处理方式 |
| --- | --- |
| 下载或解压失败 | 检查三个分卷是否齐全，重新下载校验失败的分卷；全部 `OK` 后重新解压 |
| 找不到权重或运行环境 | 保持整个解压目录完整，不要只复制启动程序；确认下载的是二进制分卷 |
| `nvidia-smi` 失败或 CUDA 不可用 | 先修复驱动、GPU 访问权限；共享服务器联系管理员 |
| `Permission denied` | 使用允许执行且可写的目录；执行位丢失时运行 `chmod +x geodino` |
| `Exec format error` | 检查是否为 x86_64 Linux，本包不能在 ARM/Windows/macOS 原生运行 |
| 缺少 `libGL.so.1` 等系统库 | Ubuntu 可由管理员安装 `libgl1 libglib2.0-0 libgomp1`，具体命令见 INSTALL.md |
| 显存不足 | 选择空闲 GPU、先用较小影像测试；过低的 `--memory-fraction` 也会导致显存分配失败 |
| 移动目录后不能运行 | 在最终安装目录重新解压原始分卷，不要移动已完成首次环境整理的副本 |
| 没有检测结果 | 检查英文类别和影像质量，可适当降低置信度阈值；大图缩放也可能影响小目标 |

更完整的下载命令、排错信息和可选 Docker 操作见 [INSTALL.md](INSTALL.md)。Dockerfile 已提供，但未完成镜像构建/运行测试；优先使用经过测试的原生离线包。

## 测试与许可

原工程、独立工程、编译版和离线运行包在七种场景中的原始检测框、分数、类别完全一致，并通过了真实下载分卷重组解压后的验收。公开示例均由该发布包重新推理生成。详细证据见 [VALIDATION.md](VALIDATION.md)。这些测试不等于重新跑过论文的完整 mAP 评测，也不能将示例图当成零样本性能证明。

模型权重和自有运行时贡献采用 [CC BY-NC 4.0](LICENSE)，用于非商用使用，包括科研。第三方代码和数据集影像保留各自许可，详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。编译分发不保证模型结构或权重无法被分析。
