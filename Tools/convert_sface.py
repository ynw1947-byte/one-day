"""Convert OpenCV Zoo face_recognition_sface_2021dec.onnx to Core ML.
Run from the repository root with Python, onnx, numpy and coremltools.
"""
import sys
import hashlib
from pathlib import Path
import onnx
from coremltools.models import datatypes, neural_network, utils
from coremltools.models.neural_network.quantization_utils import _quantize_spec_weights

source = Path(sys.argv[1])
assert hashlib.sha256(source.read_bytes()).hexdigest() == "0ba9fbfa01b5270c96627c4ef784da859931e02f04419c829e83484087c34e79"
graph = onnx.load(source).graph
weights = {x.name: onnx.numpy_helper.to_array(x) for x in graph.initializer}
builder = neural_network.NeuralNetworkBuilder(
    [('face', datatypes.Array(3, 112, 112))], [('embedding', datatypes.Array(128))])
current = 'face'
for node in graph.node:
    op = node.op_type
    name = node.output[0]
    attr = {a.name: onnx.helper.get_attribute_value(a) for a in node.attribute}
    args = [weights[x] for x in node.input[1:]]
    io = dict(name=name, input_name=current, output_name=name)
    if op in ('Sub', 'Mul', 'Dropout'):
        continue
    if op == 'Conv':
        w = args[0]
        out, channels, h, width = w.shape
        top, left, bottom, right = attr['pads']
        builder.add_convolution(name, channels, out, h, width, *attr['strides'],
            'valid', attr['group'], w.transpose(2, 3, 1, 0), None, False,
            input_name=current, output_name=name, padding_top=top,
            padding_bottom=bottom, padding_left=left, padding_right=right)
    elif op == 'BatchNormalization':
        gamma, beta, mean, var = args
        if name == 'fc1':
            scale = gamma / (var + attr['epsilon'])**0.5
            builder.add_inner_product('descriptor', matrix * scale[:, None],
                (bias - mean) * scale + beta, matrix.shape[1], len(scale),
                True, current, 'embedding')
            break
        builder.add_batchnorm(channels=len(gamma), gamma=gamma, beta=beta,
            mean=mean, variance=var, epsilon=attr['epsilon'], **io)
    elif op == 'PRelu':
        builder.add_activation(non_linearity='PRELU', params=args[0].flatten(), **io)
    elif op == 'Flatten':
        builder.add_flatten(mode=0, **io)
    elif op == 'Gemm':
        matrix, bias = args
        continue
    else:
        raise ValueError(op)
    current = name
offset = -127.5 / 128
builder.set_pre_processing_parameters(image_input_names=['face'], image_scale=1/128,
    red_bias=offset, green_bias=offset, blue_bias=offset)
builder.spec.description.metadata.license = "Apache-2.0 (see SFace-LICENSE.txt)"
spec = _quantize_spec_weights(builder.spec, nbits=16, quantization_mode='_linear_quantization')
utils.save_spec(spec, 'Solo/Services/SFace.mlmodel')
