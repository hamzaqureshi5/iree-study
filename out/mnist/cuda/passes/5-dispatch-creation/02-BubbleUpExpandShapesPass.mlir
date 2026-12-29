// PASS: BubbleUpExpandShapes
// WHAT: Moves expand_shape up and collapse_shape down, past the compute operations. 
// WHY: A reshape between two operations blocks fusion. After this they are directly connected.

// -----// IR Dump After BubbleUpExpandShapesPass: iree-dispatch-creation-bubble-up-expand-shapes{enable-reshape-movement-across-reductions=false} ('util.func' operation: @predict) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0) -> (d0)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant dense<[[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]]> : tensor<1x10xf32>
    %cst_0 = arith.constant 0.000000e+00 : f32
    %cst_1 = arith.constant dense_resource<__elided__> : tensor<128x10xf32>
    %cst_2 = arith.constant dense_resource<__elided__> : tensor<128xf32>
    %cst_3 = arith.constant dense_resource<__elided__> : tensor<784x128xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x28x28x1xf32>
    %collapsed = tensor.collapse_shape %0 [[0, 1, 2, 3]] : tensor<1x28x28x1xf32> into tensor<784xf32>
    %1 = iree_tensor_ext.compute_barrier.start %collapsed : tensor<784xf32> -> tensor<784xf32>
    %2 = tensor.empty() : tensor<128xf32>
    %3 = linalg.fill ins(%cst_0 : f32) outs(%2 : tensor<128xf32>) -> tensor<128xf32>
    %4 = linalg.vecmat ins(%1, %cst_3 : tensor<784xf32>, tensor<784x128xf32>) outs(%3 : tensor<128xf32>) -> tensor<128xf32>
    %5 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%4, %cst_2 : tensor<128xf32>, tensor<128xf32>) outs(%2 : tensor<128xf32>) {
    ^bb0(%in: f32, %in_4: f32, %out: f32):
      %15 = arith.addf %in, %in_4 : f32
      %16 = arith.maximumf %15, %cst_0 : f32
      linalg.yield %16 : f32
    } -> tensor<128xf32>
    %6 = tensor.empty() : tensor<10xf32>
    %7 = linalg.fill ins(%cst_0 : f32) outs(%6 : tensor<10xf32>) -> tensor<10xf32>
    %8 = linalg.vecmat ins(%5, %cst_1 : tensor<128xf32>, tensor<128x10xf32>) outs(%7 : tensor<10xf32>) -> tensor<10xf32>
    %9 = tensor.empty() : tensor<1x10xf32>
    %expanded = tensor.expand_shape %8 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %10 = tensor.empty() : tensor<1x10xf32>
    %11 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded, %cst : tensor<1x10xf32>, tensor<1x10xf32>) outs(%10 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_4: f32, %out: f32):
      %15 = arith.addf %in, %in_4 : f32
      linalg.yield %15 : f32
    } -> tensor<1x10xf32>
    %12 = linalg.softmax dimension(1) ins(%11 : tensor<1x10xf32>) outs(%9 : tensor<1x10xf32>) -> tensor<1x10xf32>
    %13 = iree_tensor_ext.compute_barrier.end %12 : tensor<1x10xf32> -> tensor<1x10xf32>
    %14 = hal.tensor.export %13 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %14 : !hal.buffer_view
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
