# f90_onnx

Small example project showing how to run ONNX inference from Fortran 90.

Concept:
- Use C to call the ONNX Runtime C API
- Use Fortran90 C bindings to call the C code
- the model is loaded once, then reused for inference

This repository is meant as a starting point if you want to plug an ONNX model
into existing Fortran code without bringing Python into the runtime path.

## Files

```cpp
src/onnx_wrapper.c        // C wrapper around ONNX Runtime
src/onnx_mod.f90          // Fortran interface with iso_c_binding
src/main.f90              // Small Fortran example
script/main.py            // Python reference run
script/modelgen.py        // Generates the test model
model/test_model.onnx
```

## Test model

The example model takes 8 floats and returns 4 floats:

```text
[x0 x1 x2 x3 x4 x5 x6 x7] -> [x0+x1 x2+x3 x4+x5 x6+x7]
```

So for:

```text
1 2 3 4 5 6 7 8
```

the result should be:

```text
3 7 11 15
```

## Build and run

The project uses `pixi` for the environment, but should work on any.

```bash
pixi install
pixi run make clean
pixi run make -j
pixi run make run
```

`make run` launches:

- the Fortran executable
- the Python reference script

Both should print the same output.

## Adapting it

To use your own model:

1. Replace `model/test_model.onnx`.
2. Update tensor names and shapes in `src/onnx_wrapper.c`.
3. Update the Fortran arrays in `src/main.f90`.
4. Rebuild with `pixi run make -j`.

## References

- [ONNX Runtime C API docs](https://onnxruntime.ai/docs/api/c/)