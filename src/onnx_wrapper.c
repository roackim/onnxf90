// onnx_wrapper.c
// C bridge between Fortran and the ONNX Runtime C API.
// Exposes two functions callable via iso_c_binding:
//   load_model(path)          -- load a .onnx model from disk
//   run_model(input, output)  -- run one inference pass

// C API reference: https://onnxruntime.ai/docs/api/c/

#include <onnxruntime_c_api.h> // comes from onnxruntime-cpp
#include <stdio.h>
#include <stdlib.h>

// Global ORT handles; a single model/session is assumed.
static const OrtApi* api;
static OrtEnv*       env;
static OrtSession*   session;

// Check the OrtStatus* returned by every ORT call.
// On error: print file/line and the ORT error message, then abort.
#define ORT_CHECK(expr) \
    do { \
        OrtStatus* _status = (expr); \
        if (_status != NULL) { \
            fprintf(stderr, "ORT error at %s:%d: %s\n", __FILE__, __LINE__, \
                    api->GetErrorMessage(_status)); \
            api->ReleaseStatus(_status); \
            exit(1); \
        } \
    } while (0)

// Load the ONNX model at `model_path` and create a CPU inference session.
// Must be called once before run_model().
void load_model(const char* model_path) {
    // Obtain the versioned API function table.
    api = OrtGetApiBase()->GetApi(ORT_API_VERSION);

    // Create the ORT environment (owns the thread pool, logging, etc.).
    ORT_CHECK(api->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "test", &env));

    // Session options are needed only at creation time; release afterwards.
    OrtSessionOptions* session_options;
    ORT_CHECK(api->CreateSessionOptions(&session_options));
    ORT_CHECK(api->CreateSession(env, model_path, session_options, &session));
    api->ReleaseSessionOptions(session_options);
}

// Run one forward pass.
// input  -- float array of length 8  (shape [1, 8])
// output -- float array of length 4  (shape [1, 4]), filled on return
void run_model(float* input, float* output) {
    // Describe where the tensor data lives (CPU, default arena allocator).
    OrtMemoryInfo* memory_info;
    ORT_CHECK(api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &memory_info));

    // Wrap the caller-owned input buffer in an OrtValue — no copy is made.
    int64_t input_shape[2] = {1, 8};
    OrtValue* input_tensor = NULL;
    ORT_CHECK(api->CreateTensorWithDataAsOrtValue(
        memory_info,
        input,
        8 * sizeof(float),
        input_shape,
        2,
        ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT,
        &input_tensor
    ));
    api->ReleaseMemoryInfo(memory_info);  // no longer needed after tensor creation

    // Node names must match those embedded in the .onnx graph.
    const char* input_names[]  = {"input"};
    const char* output_names[] = {"output"};

    // Execute the graph; ORT allocates output_tensor internally.
    OrtValue* output_tensor = NULL;
    ORT_CHECK(api->Run(
        session,
        NULL,           // use default RunOptions
        input_names,
        (const OrtValue* const*)&input_tensor,
        1,
        output_names,
        1,
        &output_tensor
    ));
    api->ReleaseValue(input_tensor);

    // Get a direct pointer into the output tensor's data buffer and copy out.
    float* out;
    ORT_CHECK(api->GetTensorMutableData(output_tensor, (void**)&out));

    for (int i = 0; i < 4; i++) {
        output[i] = out[i];
    }
    api->ReleaseValue(output_tensor);
}