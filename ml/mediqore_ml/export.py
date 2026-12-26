"""ONNX export with plain probabilities, and the Python/ONNX parity check (M4 FE-1)."""

from __future__ import annotations

import numpy as np
import onnxruntime
from skl2onnx import convert_sklearn
from skl2onnx.common.data_types import FloatTensorType
from sklearn.pipeline import Pipeline

PARITY_TOLERANCE = 1e-4
OPSET = 17


def inference_pipeline(fitted) -> Pipeline:
    """The fitted steps the phone needs: SMOTE only takes part in training."""
    return Pipeline([(name, step) for name, step in fitted.steps if name != "smote"])


def to_onnx(fitted, features: int) -> bytes:
    """Converts the model to ONNX with one float input and the output ``probabilities``."""
    pipeline = inference_pipeline(fitted)
    model = convert_sklearn(
        pipeline,
        initial_types=[("input", FloatTensorType([None, features]))],
        options={id(pipeline): {"zipmap": False}},
        target_opset=OPSET,
    )
    # Only the probabilities are read; the label output would ignore the tuned threshold.
    (label,) = (o for o in model.graph.output if "label" in o.name)
    model.graph.output.remove(label)
    return model.SerializeToString()


def onnx_probabilities(model: bytes, x: np.ndarray) -> np.ndarray:
    session = onnxruntime.InferenceSession(model, providers=["CPUExecutionProvider"])
    return session.run(["probabilities"], {"input": np.asarray(x, dtype=np.float32)})[0]


def parity(fitted, model: bytes, frame) -> float:
    """The largest difference between Python and ONNX over all rows and classes."""
    expected = inference_pipeline(fitted).predict_proba(frame.astype(np.float32))
    return float(np.abs(expected - onnx_probabilities(model, frame.to_numpy())).max())
