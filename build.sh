#!/bin/bash
# Build IREE for CPU and CUDA. Output goes to ~/iree-build
set -e
cd ~/iree

# 1. Get the submodules (only needed the first time)
if [ ! -e third_party/llvm-project/llvm ]; then
  git submodule update --init --depth 1
fi

# 2. Configure
cmake -G Ninja -S . -B ~/iree-build \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_COMPILER=gcc \
  -DCMAKE_CXX_COMPILER=g++ \
  -DIREE_ENABLE_ASSERTIONS=ON \
  -DIREE_ENABLE_SPLIT_DWARF=ON \
  -DIREE_ENABLE_THIN_ARCHIVES=ON \
  -DIREE_TARGET_BACKEND_DEFAULTS=OFF \
  -DIREE_TARGET_BACKEND_LLVM_CPU=ON \
  -DIREE_TARGET_BACKEND_CUDA=ON \
  -DIREE_HAL_DRIVER_DEFAULTS=OFF \
  -DIREE_HAL_DRIVER_LOCAL_SYNC=ON \
  -DIREE_HAL_DRIVER_LOCAL_TASK=ON \
  -DIREE_HAL_DRIVER_CUDA=ON \
  -DIREE_CUDA_LIBDEVICE_PATH=/usr/lib/nvidia-cuda-toolkit/libdevice/libdevice.10.bc \
  -DLLVM_PARALLEL_LINK_JOBS=16

# 3. Build the tools (low priority, 200 jobs)
nice -n 15 ninja -C ~/iree-build -j 200 \
  iree-compile iree-opt iree-run-module iree-benchmark-module iree-dump-module

echo "Done. Tools are in ~/iree-build/tools"
