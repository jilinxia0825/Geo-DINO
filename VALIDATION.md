# GeoDINO v0.1.0 deployment validation

Validation date: 2026-12-13 (Asia/Shanghai).

## Environment

- Ubuntu 22.04.5 LTS, Linux x86_64.
- NVIDIA GeForce RTX 4090 D.
- Python 3.8.20, PyTorch 1.13.0 with CUDA runtime 11.7.
- MMCV 2.1.0, MMEngine 0.10.7, MMDetection 3.3.0.
- Transformers 4.46.3, Tokenizers 0.20.3.
- Other training workloads were active on the GPU; timings are not a dedicated performance benchmark.

## Numerical equivalence

The selected original detector, the standalone Python implementation, the Cython-compiled implementation and the bundled offline runtime were run with the same checkpoint and inputs. All 500 raw predictions per image were compared before thresholding/NMS. Across the seven cases below, the observed maximum absolute difference in boxes, scores and labels was **0** for all three deployment stages. The comparison test accepts `rtol=1e-5, atol=1e-3`; observed results were exactly equal.

| Case | Purpose | Detections after score >= 0.30 and envelope NMS 0.50 |
| --- | --- | ---: |
| DIOR building | Dense building example | 286 |
| GLHBridge car | Dense small objects | 475 |
| GLHBridge plane | Four synonym phrases merged as plane | 16 |
| GLHBridge ship | Two synonym phrases merged as ship | 141 |
| Car + building | Multiple categories remain separate | 483 |
| 96 x 96 input | Minimum-feature upscaling and empty result | 0 |
| 2304 x 768 input | Downscaling and original-coordinate restoration | 53 |

The last two inputs are synthetic resized versions of the car example for deployment testing, not additional evaluation data.

## Offline and source isolation

- Socket connections were disabled during standalone, binary and portable integration tests.
- No tested project module was imported from the original research checkout.
- The binary/portable tests imported project modules only from compiled extensions.
- The portable test used the bundled interpreter in isolated mode and imported no module from the original Conda environment.
- The release excludes the research checkout's editable-install links and uses independent runtime file copies.
- The native launcher successfully produced rendered PNG and JSON outputs for all four public examples; those JSON detections exactly matched the integration-test outputs.
- Blank prompts, out-of-range thresholds and invalid memory fractions returned clear errors with exit status 2.
- Serialization of empty results and synonym/cross-category NMS are covered by six focused unit tests.

## Timing and memory

The seven-case portable integration run measured peak allocated GPU memory of **1,384.3 MiB** and peak reserved memory of **2,358.0 MiB**. These are observations on the tested inputs and hardware, not a universal memory requirement.

After the first forward pass, inference on these inputs took about **1.4–1.7 seconds** with the model already loaded. Independent CLI invocations each loaded a new model; measured model load time was about **7.1–7.3 seconds**, followed by a first forward pass of about **5.1–5.3 seconds**. Interpreter/import startup is additional. These numbers were collected under concurrent GPU training load and should not be used for hardware comparisons.

## Checks and limits

The binary wheel contains 53 native extension modules and no project `.py`, `.pyc`, `.pyx`, `.c` or `.cpp` implementation files. The public documentation/example staging directory is checked for private absolute paths. Checkpoint metadata contains only the model version, while all trained tensors are retained.

The Dockerfile is supplied but **Docker image build/run has not been tested**, because Docker is not installed on the validation host. Native Windows, macOS, CPU inference, other GPU models and a fresh second physical machine are untested. Portable validation demonstrates isolation from the research project and original Python environment on the same host; it is not a cross-machine compatibility claim.

This validation does not reproduce benchmark mAP or the full paper evaluation. Example detection counts are qualitative outputs, not ground-truth accuracy.

## Download archive acceptance

All three actual download parts passed their SHA256 checks, were concatenated and extracted to a fresh directory, and passed the complete seven-case integration suite again. The extracted native launcher produced all four expected example outputs and a real empty-output PNG/JSON at score threshold 1. Invalid-input checks passed. The interpreter import audit and `/proc/self/maps` check found no Python module or native library loaded from the reference Conda environment. Raw boxes, scores and labels remained exactly equal to the original detector.
