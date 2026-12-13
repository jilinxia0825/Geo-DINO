# Third-party notices

The binary runtime incorporates adapted components from:

| Component | Upstream | License or notice |
| --- | --- | --- |
| MMRotate | https://github.com/open-mmlab/mmrotate | Apache-2.0; selected oriented box and detector components |
| RHINO | https://github.com/SIAnalytics/RHINO | CC BY-NC 4.0; selected detector, head and transformer components |
| MMDetection | https://github.com/open-mmlab/mmdetection | Apache-2.0; runtime dependency and adapted offline BERT initialization |
| MMCV | https://github.com/open-mmlab/mmcv | Apache-2.0; includes compiled operators |
| MMEngine | https://github.com/open-mmlab/mmengine | Apache-2.0 |
| GroundingDINO | https://github.com/IDEA-Research/GroundingDINO | Apache-2.0; upstream grounding methodology and adapted implementation |
| BERT base uncased | https://huggingface.co/google-bert/bert-base-uncased | Apache-2.0; tokenizer/configuration resources |

Original copyright notices are retained in the private adapted source. Selected adaptation details: imports narrowed to the inference dependency closure; offline BERT is initialized from a local architecture config and receives the trained language encoder tensors from the complete checkpoint; inference uses a standalone pipeline; training-only hooks and dataset dependencies are not packaged.

Apache-2.0, CC BY-NC 4.0 and BERT license texts are included under `licenses/`. Python, PyTorch, NumPy, Pillow, OpenCV, Transformers and other bundled runtime dependencies retain their respective licenses and copyright notices in the packaged environment. A runtime package inventory accompanies the release. These third-party components are not relicensed by this project's model license.

The DIOR and GLHBridge example images remain subject to their original dataset terms. `examples/manifest.json` identifies the dataset and source filename of each input. Inclusion here does not grant commercial rights or additional dataset permissions.
