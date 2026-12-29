// PASS: BubbleUpExpandShapes
// WHAT: Moves expand_shape up and collapse_shape down, past the compute operations. 
// WHY: A reshape between two operations blocks fusion. After this they are directly connected.

// -----// IR Dump After BubbleUpExpandShapesPass: iree-dispatch-creation-bubble-up-expand-shapes{enable-reshape-movement-across-reductions=false} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %cst = arith.constant 5.000000e-01 : f32
    %cst_0 = arith.constant 0.000000e+00 : f32
    %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<1x4xf32> -> tensor<1x4xf32>
    %2 = tensor.empty() : tensor<1x2xf32>
    %3 = linalg.fill ins(%cst_0 : f32) outs(%2 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %4 = linalg.matmul ins(%1, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%3 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %5 = tensor.empty() : tensor<1x2xf32>
    %6 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%4 : tensor<1x2xf32>) outs(%5 : tensor<1x2xf32>) {
    ^bb0(%in: f32, %out: f32):
      %9 = arith.addf %in, %cst : f32
      %10 = arith.maximumf %9, %cst_0 : f32
      linalg.yield %10 : f32
    } -> tensor<1x2xf32>
    %collapsed = tensor.collapse_shape %6 [[0, 1]] : tensor<1x2xf32> into tensor<2xf32>
    %7 = iree_tensor_ext.compute_barrier.end %collapsed : tensor<2xf32> -> tensor<2xf32>
    %expanded = tensor.expand_shape %7 [[0, 1]] output_shape [1, 2] : tensor<2xf32> into tensor<1x2xf32>
    %8 = hal.tensor.export %expanded "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %8 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: move the reshape out of the way, so two operations can be fused.
//
// CONCEPT:
//   A reshape (expand_shape, collapse_shape) changes only the shape, not the data.
//   But when it sits between two operations, their loops no longer match, so they cannot be fused.
//   The order can be swapped safely, so the reshape is moved away from the compute operations.
//
// BEFORE:
//   %m = linalg.matmul ...                  -> tensor<1x2xf32>
//   %c = tensor.collapse_shape %m           -> tensor<2xf32>      // reshape is in between
//   %r = linalg.generic ins(%c) {add, relu} -> tensor<2xf32>
//
// AFTER:
//   %m = linalg.matmul ...                  -> tensor<1x2xf32>
//   %r = linalg.generic ins(%m) {add, relu} -> tensor<1x2xf32>    // directly connected
//   %c = tensor.collapse_shape %r           -> tensor<2xf32>      // reshape moved down
//
// WHAT CHANGED:
//   1. collapse_shape moved from before the add/relu to after it.
//   2. The add/relu now works on 1x2 instead of 2. The values are the same.
//   3. matmul and add/relu are now directly connected, so they can be fused.
//
// WHY IT CHANGED:
//   - A reshape between two operations stops them from being fused.
//   - With the reshape out of the way, matmul and add/relu can go into one kernel.
