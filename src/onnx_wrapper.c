// onnx_wrapper.c
#include <onnxruntime_c_api.h>
#include <stdlib.h>

static const OrtApi* api;
static OrtEnv* env;
static OrtSession* session;

void init_model(const char* model_path) {
    api = OrtGetApiBase()->GetApi(ORT_API_VERSION);
    api->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "test", &env);

    OrtSessionOptions* session_options;
    api->CreateSessionOptions(&session_options);

    api->CreateSession(env, model_path, session_options, &session);
}

void run_model(float* input, float* output) {
    OrtMemoryInfo* memory_info;
    api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &memory_info);

    int64_t input_shape[2] = {1, 8};
    OrtValue* input_tensor;

    api->CreateTensorWithDataAsOrtValue(
        memory_info,
        input,
        8 * sizeof(float),
        input_shape,
        2,
        ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT,
        &input_tensor
    );

    const char* input_names[] = {"input"};
    const char* output_names[] = {"output"};

    OrtValue* output_tensor;

    api->Run(
        session,
        NULL,
        input_names,
        (const OrtValue* const*)&input_tensor,
        1,
        output_names,
        1,
        &output_tensor
    );

    float* out;
    api->GetTensorMutableData(output_tensor, (void**)&out);

    for (int i = 0; i < 4; i++) {
        output[i] = out[i];
    }
}