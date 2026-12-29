// PASS: ElementwiseOpFusion
// WHAT: KEY. Merges loops that work element by element (such as add and relu) into one 
//       linalg.generic. 
// WHY: One loop needs no temporary tensor between the two operations.

// -----// IR Dump After ElementwiseOpFusionPass: iree-dispatch-creation-elementwise-op-fusion{fuse-broadcast-ops=false fuse-multi-reduction=true fuse-truncate-ops=false intra-dispatch=false max-dispatch-binding-size=9223372036854775807} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0) -> (d0)>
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
    %collapsed = tensor.collapse_shape %4 [[0, 1]] : tensor<1x2xf32> into tensor<2xf32>
    %5 = tensor.empty() : tensor<2xf32>
    %6 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel"]} ins(%collapsed : tensor<2xf32>) outs(%5 : tensor<2xf32>) {
    ^bb0(%in: f32, %out: f32):
      %9 = arith.addf %in, %cst : f32
      %10 = arith.maximumf %9, %cst_0 : f32
      linalg.yield %10 : f32
    } -> tensor<2xf32>
    %7 = iree_tensor_ext.compute_barrier.end %6 : tensor<2xf32> -> tensor<2xf32>
    %expanded = tensor.expand_shape %7 [[0, 1]] output_shape [1, 2] : tensor<2xf32> into tensor<1x2xf32>
    %8 = hal.tensor.export %expanded "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %8 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (mnist) =====
// IN SHORT: two small loops become one loop.
//
// CONCEPT:
//   An elementwise operation computes each output value from the input values at the same position.
//   Two such operations in a row can share one loop: compute both steps for a value, then move on.
//   This is called fusion. It saves the temporary tensor between them.
//
// BEFORE:
//   %a = linalg.generic ins(%x, %bias) { arith.addf }        // loop 1: add
//   %b = linalg.generic ins(%a)        { arith.maximumf }    // loop 2: relu
//
// AFTER:
//   %b = linalg.generic ins(%x, %bias) { arith.addf, arith.maximumf }    // one loop
//
// WHAT CHANGED:
//   1. The add loop and the relu loop became one loop.
//   2. %a is gone: each value is added and then goes straight into relu.
//
// WHY IT CHANGED:
//   - Two loops need memory for %a between them, and go over the data twice.
//   - One loop needs no extra memory and goes over the data once.
