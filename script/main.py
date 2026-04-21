import numpy as np
import onnxruntime as ort


def main() -> None:
    x = np.array([[1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0]], dtype=np.float32)
    session = ort.InferenceSession("model/test_model.onnx", providers=["CPUExecutionProvider"])
    y = session.run(["output"], {"input": x})[0]

    print("x =", " ".join([str(x) for x in x.astype(np.int32).reshape(-1).tolist()]))
    print("y =", " ".join([str(x) for x in y.astype(np.int32).reshape(-1).tolist()]))


if __name__ == "__main__":
    main()
