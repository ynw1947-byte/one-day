# SFace model conversion

The app ships with [SFace.mlmodel](../Solo/Services/SFace.mlmodel). You only need this step to reproduce the Core ML model from the pretrained OpenCV Zoo weights.

## Rebuild the model

1. Download `face_recognition_sface_2021dec.onnx` from [OpenCV Zoo](https://github.com/opencv/opencv_zoo/tree/main/models/face_recognition_sface). Use the actual model file. The converter checks its SHA-256 digest.
2. In a Python 3.12 virtual environment, install the dependencies and run the converter from the repository root. **This overwrites the bundled model** at `Solo/Services/SFace.mlmodel`. Use a clean checkout so you can inspect the change.

```sh
python -m pip install coremltools==9.0 numpy==2.3.5 onnx==1.24.0
python Tools/convert_sface.py /path/to/face_recognition_sface_2021dec.onnx
```

[The converter](convert_sface.py) maps the network layers to Core ML and stores weights at half precision. The model consumes a 112 × 112 aligned face crop and returns a 128-dimensional vector. [PeopleScanner](../Solo/Services/PeopleScanner.swift) handles alignment and inference. [PeopleSummary](../Solo/Services/PeopleSummary.swift) handles face selection and grouping.

## Check the conversion

Follow the [weight comparison procedure](../Tests/README.md#optional-model-conversion-check) to compare descriptors on four sample crops. That check runs in ONNX Runtime. Testing Vision and Core ML together requires running the app on a device.

[Model license](../Solo/Services/SFace-LICENSE.txt)
