import onnx
from onnx import helper, TensorProto
import numpy as np
from pathlib import Path

# Define input/output
input_tensor = helper.make_tensor_value_info('input', TensorProto.FLOAT, [1, 8])
output_tensor = helper.make_tensor_value_info('output', TensorProto.FLOAT, [1, 4])

# Fixed weights for pairwise sums:
# y0 = x0 + x1, y1 = x2 + x3, y2 = x4 + x5, y3 = x6 + x7
W = np.array([
    [1, 0, 0, 0],
    [1, 0, 0, 0],
    [0, 1, 0, 0],
    [0, 1, 0, 0],
    [0, 0, 1, 0],
    [0, 0, 1, 0],
    [0, 0, 0, 1],
    [0, 0, 0, 1],
], dtype=np.float32)

W_initializer = helper.make_tensor('W', TensorProto.FLOAT, W.shape, W.flatten())

# Node: MatMul
matmul_node = helper.make_node('MatMul', ['input', 'W'], ['output'])

# Graph
graph_def = helper.make_graph(
    [matmul_node],
    'test-model',
    [input_tensor],
    [output_tensor],
    [W_initializer]
)

model_def = helper.make_model(
    graph_def,
    producer_name='test',
    opset_imports=[helper.make_opsetid('', 17)]
)

Path('model').mkdir(exist_ok=True)
onnx.save(model_def, 'model/test_model.onnx')
print("Model saved as 'model/test_model.onnx'")