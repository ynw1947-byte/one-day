"""Compare original and exported SFace parameters with the same ONNX runtime."""
import sys
from pathlib import Path

import coremltools as ct
import cv2
import numpy as np
import onnx
import onnxruntime as ort


def exported_graph(source):
    spec = ct.utils.load_spec("Solo/Services/SFace.mlmodel")
    layers = {layer.name: layer for layer in spec.neuralNetwork.layers}
    model = onnx.load(source)
    parameters = {p.name: p for p in model.graph.initializer}

    def replace(key, weight):
        parameter = parameters[key]
        if weight.float16Value:
            values = np.frombuffer(weight.float16Value, dtype="<f2").astype(np.float32)
        else:
            values = np.asarray(weight.floatValue, dtype=np.float32)
        if not np.isfinite(values).all():
            raise ValueError(key)
        parameter.CopyFrom(onnx.numpy_helper.from_array(values.reshape(parameter.dims), key))

    for node in model.graph.node:
        name = node.output[0]
        if node.op_type == "Conv":
            replace(node.input[1], layers[name].convolution.weights)
        elif node.op_type == "PRelu":
            replace(node.input[1], layers[name].activation.PReLU.alpha)
        elif node.op_type == "BatchNormalization" and name != "fc1":
            bn = layers[name].batchnorm
            for key, weight in zip(node.input[1:], [bn.gamma, bn.beta, bn.mean, bn.variance]):
                replace(key, weight)
        elif node.op_type == "Gemm":
            linear = layers["descriptor"].innerProduct
            replace(node.input[1], linear.weights)
            replace(node.input[2], linear.bias)

    # The converter folded the final batch normalization into the linear layer.
    assert model.graph.node[-1].output[0] == "fc1"
    del model.graph.node[-1]
    model.graph.output[0].name = "pre_fc1"
    return model.SerializeToString()


def embedding(session, inputs):
    vector = session.run(None, inputs)[0][0]
    assert vector.shape == (128,)
    return vector / np.linalg.norm(vector)


def check(source, detector):
    opts = ort.SessionOptions()
    opts.intra_op_num_threads = 2
    opts.log_severity_level = 3
    original = ort.InferenceSession(source, opts)
    exported = ort.InferenceSession(exported_graph(source), opts)
    detect = cv2.FaceDetectorYN.create(detector, "", (320, 320), 0.65)
    align = cv2.FaceRecognizerSF.create(source, "")
    for name in ["day-05.jpg", "day-14.jpg"]:
        image = cv2.imread(str(Path("Demo/Photos") / name))
        detect.setInputSize((image.shape[1], image.shape[0]))
        faces = detect.detect(image)[1]
        assert faces is not None and len(faces) == 2, name
        for face in faces:
            crop = align.alignCrop(image, face)
            inputs = {"data": cv2.dnn.blobFromImage(crop, swapRB=True)}
            score = embedding(original, inputs) @ embedding(exported, inputs)
            print(f"{name}  cosine similarity {score:.7f}")
            assert score > 0.999


if __name__ == "__main__":
    check(*sys.argv[1:])
