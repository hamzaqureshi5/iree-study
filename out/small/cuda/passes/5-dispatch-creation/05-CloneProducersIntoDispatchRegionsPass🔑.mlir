// PASS: CloneProducersIntoDispatchRegions
// WHAT: KEY. Copies cheap values (small constants, tensor.empty, linalg.fill) into the region. 
// WHY: The kernel can then create them itself, so they need not be passed in as inputs.

// -----// IR Dump After CloneProducersIntoDispatchRegionsPass: iree-dispatch-creation-clone-producers-into-dispatch-regions{aggressive=false max-dispatch-binding-size=9223372036854775807} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<1x4xf32> -> tensor<1x4xf32>
    %2 = flow.dispatch.region -> (tensor<1x2xf32>) {
      %5 = tensor.empty() : tensor<1x2xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %cst_0 = arith.constant 5.000000e-01 : f32
      %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
      %7 = linalg.matmul ins(%1, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%6 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %8 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%7 : tensor<1x2xf32>) outs(%5 : tensor<1x2xf32>) {
      ^bb0(%in: f32, %out: f32):
        %9 = arith.addf %in, %cst_0 : f32
        %10 = arith.maximumf %9, %cst : f32
        linalg.yield %10 : f32
      } -> tensor<1x2xf32>
      flow.return %8 : tensor<1x2xf32>
    }
    %collapsed = tensor.collapse_shape %2 [[0, 1]] : tensor<1x2xf32> into tensor<2xf32>
    %3 = iree_tensor_ext.compute_barrier.end %collapsed : tensor<2xf32> -> tensor<2xf32>
    %expanded = tensor.expand_shape %3 [[0, 1]] output_shape [1, 2] : tensor<2xf32> into tensor<1x2xf32>
    %4 = hal.tensor.export %expanded "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %4 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (parallel) =====
// IN SHORT: copy cheap values into the kernel, so they are not inputs.
//
// CONCEPT:
//   A producer is an operation that creates a value another one uses.
//   Everything a kernel uses from outside becomes an input buffer.
//   For cheap producers, making the value again inside is better than passing a buffer.
//
// BEFORE:
//   %zero = arith.constant 0.0
//   %e = tensor.empty()
//   %f = linalg.fill ins(%zero) outs(%e)
//   %r = flow.dispatch.region {
//     linalg.matmul ins(%a, %b) outs(%f)          // uses %f from outside
//   }
//
// AFTER:
//   %r = flow.dispatch.region {
//     %zero = arith.constant 0.0                  // now created inside
//     %e = tensor.empty()
//     %f = linalg.fill ins(%zero) outs(%e)
//     linalg.matmul ins(%a, %b) outs(%f)
//   }
//
// WHAT CHANGED:
//   1. The constant, the empty tensor and the fill were copied into the region.
//   2. The kernel now creates its own zeros, so %f is not needed as an input.
//   3. The copies outside had no users left, so they were removed.
//
// WHY IT CHANGED:
//   - If the zeros stayed outside, they would need memory and would be passed in as an input.
//   - Creating them inside the kernel costs almost nothing.
