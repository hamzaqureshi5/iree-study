// PASS: RemoveTensorBarriers
// WHAT: Deletes the compute_barrier.start and compute_barrier.end markers. 
// WHY: They only controlled how reshapes moved. That work is finished.

// -----// IR Dump After RemoveTensorBarriersPass: iree-dispatch-creation-remove-tensor-barriers ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<64x64xf32>
    %1 = hal.tensor.import %arg1 "input1" : !hal.buffer_view -> tensor<64x64xf32>
    %2 = hal.tensor.import %arg2 "input2" : !hal.buffer_view -> tensor<128x64xf32>
    %3 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %8 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %9 = linalg.fill ins(%cst : f32) outs(%8 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %10 = linalg.matmul ins(%0, %1 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%9 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %10 : tensor<64x64xf32>
    }
    %4 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %8 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %9 = linalg.fill ins(%cst : f32) outs(%8 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %10 = linalg.matmul ins(%1, %0 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%9 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %10 : tensor<64x64xf32>
    }
    %5 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %8 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %9 = linalg.fill ins(%cst : f32) outs(%8 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %10 = linalg.matmul ins(%3, %4 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%9 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %10 : tensor<64x64xf32>
    }
    %inserted_slice = tensor.insert_slice %3 into %2[32, 0] [64, 64] [1, 1] : tensor<64x64xf32> into tensor<128x64xf32>
    %6 = hal.tensor.export %5 "output0" : tensor<64x64xf32> -> !hal.buffer_view
    %7 = hal.tensor.export %inserted_slice "output1" : tensor<128x64xf32> -> !hal.buffer_view
    util.return %6, %7 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: delete markers that are no longer needed.
//
// CONCEPT:
//   IREE puts markers at the edges of the computation, to control where reshapes may move.
//   They are only notes for the compiler and never compute anything.
//
// BEFORE:
//   %0 = hal.tensor.import %arg0
//   %1 = iree_tensor_ext.compute_barrier.start %0
//   %2 = flow.dispatch.region { ... %1 ... }
//
// AFTER:
//   %0 = hal.tensor.import %arg0
//   %2 = flow.dispatch.region { ... %0 ... }            // marker is gone
//
// WHAT CHANGED:
//   1. The barrier marker was deleted.
//   2. Its user now takes %0 directly. No computation changed.
//
// WHY IT CHANGED:
//   - The markers only controlled how earlier passes could move reshapes.
//   - Those passes are finished, and later passes do not need the markers.
