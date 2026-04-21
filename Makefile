# ---- Config ----
FC := gfortran
CC := gcc
PYTHON ?= python3

# Allow explicit override, then auto-detect Pixi/Conda, then fallback.
ONNXRUNTIME_DIR ?=
ifeq ($(strip $(ONNXRUNTIME_DIR)),)
ifneq ($(strip $(CONDA_PREFIX)),)
ifneq (,$(wildcard $(CONDA_PREFIX)/include/onnxruntime/core/session/onnxruntime_c_api.h))
ONNXRUNTIME_DIR := $(CONDA_PREFIX)
endif
endif
endif

ONNXRUNTIME_DIR ?= /opt/onnxruntime
ONNXRUNTIME_INCLUDE_DIR ?= $(ONNXRUNTIME_DIR)/include
ONNXRUNTIME_LIB_DIR ?= $(ONNXRUNTIME_DIR)/lib

INCLUDES = -I$(ONNXRUNTIME_INCLUDE_DIR) \
	-I$(ONNXRUNTIME_INCLUDE_DIR)/onnxruntime/core/session \
	-I$(MOD_DIR)
LIBS     = -L$(ONNXRUNTIME_LIB_DIR) -lonnxruntime

CFLAGS   = -O2 -fPIC $(INCLUDES)
FFLAGS   = -O2 -J$(MOD_DIR) -I$(MOD_DIR)
LDFLAGS  = $(LIBS)

SRC_DIR  = src
BUILD    ?= build
MOD_DIR  = $(BUILD)/mod
OBJ_DIR  = $(BUILD)/obj
BIN_DIR  = $(BUILD)/bin
TARGET   = $(BIN_DIR)/test_onnx

C_SRCS   = $(SRC_DIR)/onnx_wrapper.c
F_SRCS   = $(SRC_DIR)/onnx_mod.f90 $(SRC_DIR)/main.f90

C_OBJS   = $(OBJ_DIR)/onnx_wrapper.o
F_OBJS   = $(OBJ_DIR)/onnx_mod.o $(OBJ_DIR)/main.o

ONNXRUNTIME_HEADER := $(firstword $(wildcard \
	$(ONNXRUNTIME_INCLUDE_DIR)/onnxruntime_c_api.h \
	$(ONNXRUNTIME_INCLUDE_DIR)/onnxruntime/core/session/onnxruntime_c_api.h))
ONNXRUNTIME_SO := $(firstword $(wildcard \
	$(ONNXRUNTIME_LIB_DIR)/libonnxruntime.so \
	$(ONNXRUNTIME_LIB_DIR)/libonnxruntime.so.*))

# ---- Rules ----
all: check-onnxruntime $(TARGET)

check-onnxruntime:
	@if [ -z "$(ONNXRUNTIME_HEADER)" ]; then \
		echo "Could not find onnxruntime_c_api.h."; \
		echo "Set ONNXRUNTIME_DIR or ONNXRUNTIME_INCLUDE_DIR."; \
		exit 1; \
	fi
	@if [ -z "$(ONNXRUNTIME_SO)" ]; then \
		echo "Could not find libonnxruntime.so in $(ONNXRUNTIME_LIB_DIR)."; \
		echo "Set ONNXRUNTIME_DIR or ONNXRUNTIME_LIB_DIR."; \
		exit 1; \
	fi

$(MOD_DIR) $(OBJ_DIR) $(BIN_DIR):
	mkdir -p $@

$(OBJ_DIR)/onnx_wrapper.o: $(C_SRCS) | $(OBJ_DIR) $(MOD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(OBJ_DIR)/onnx_mod.o: $(SRC_DIR)/onnx_mod.f90 | $(OBJ_DIR) $(MOD_DIR)
	$(FC) $(FFLAGS) -c $< -o $@

$(OBJ_DIR)/main.o: $(SRC_DIR)/main.f90 $(OBJ_DIR)/onnx_mod.o | $(OBJ_DIR) $(MOD_DIR)
	$(FC) $(FFLAGS) -c $< -o $@

$(TARGET): $(C_OBJS) $(F_OBJS) | $(BIN_DIR)
	$(FC) $^ -o $@ $(LDFLAGS)

run-fortran: $(TARGET)
	@echo "Running Fortran test..."
	LD_LIBRARY_PATH="$(ONNXRUNTIME_LIB_DIR):$${LD_LIBRARY_PATH}" ./$(TARGET)
	@echo ""

run-python:
	@echo "Running Python test (truth)"
	$(PYTHON) script/main.py
	@echo ""

run: run-fortran run-python

clean:
	rm -rf $(BUILD) *.mod *.smod

print-config:
	@echo "ONNXRUNTIME_DIR=$(ONNXRUNTIME_DIR)"
	@echo "ONNXRUNTIME_INCLUDE_DIR=$(ONNXRUNTIME_INCLUDE_DIR)"
	@echo "ONNXRUNTIME_LIB_DIR=$(ONNXRUNTIME_LIB_DIR)"

.PHONY: all run run-fortran run-python clean check-onnxruntime print-config