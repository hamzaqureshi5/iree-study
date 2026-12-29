// PASS: CloneProducersIntoDispatchRegions
// WHAT: KEY. Copies cheap values (small constants, tensor.empty, linalg.fill) into the region. 
// WHY: The kernel can then create them itself, so they need not be passed in as inputs.

// -----// IR Dump After CloneProducersIntoDispatchRegionsPass: iree-dispatch-creation-clone-producers-into-dispatch-regions{aggressive=false max-dispatch-binding-size=9223372036854775807} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<64x64xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<64x64xf32> -> tensor<64x64xf32>
    %2 = hal.tensor.import %arg1 "input1" : !hal.buffer_view -> tensor<64x64xf32>
    %3 = iree_tensor_ext.compute_barrier.start %2 : tensor<64x64xf32> -> tensor<64x64xf32>
    %4 = hal.tensor.import %arg2 "input2" : !hal.buffer_view -> tensor<128x64xf32>
    %5 = iree_tensor_ext.compute_barrier.start %4 : tensor<128x64xf32> -> tensor<128x64xf32>
    %6 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %13 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %14 = linalg.fill ins(%cst : f32) outs(%13 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %15 = linalg.matmul ins(%1, %3 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%14 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %15 : tensor<64x64xf32>
    }
    %7 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %13 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %14 = linalg.fill ins(%cst : f32) outs(%13 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %15 = linalg.matmul ins(%3, %1 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%14 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %15 : tensor<64x64xf32>
    }
    %8 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %13 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %14 = linalg.fill ins(%cst : f32) outs(%13 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %15 = linalg.matmul ins(%6, %7 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%14 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %15 : tensor<64x64xf32>
    }
    %9 = iree_tensor_ext.compute_barrier.end %8 : tensor<64x64xf32> -> tensor<64x64xf32>
    %inserted_slice = tensor.insert_slice %6 into %5[32, 0] [64, 64] [1, 1] : tensor<64x64xf32> into tensor<128x64xf32>
    %10 = iree_tensor_ext.compute_barrier.end %inserted_slice : tensor<128x64xf32> -> tensor<128x64xf32>
    %11 = hal.tensor.export %9 "output0" : tensor<64x64xf32> -> !hal.buffer_view
    %12 = hal.tensor.export %10 "output1" : tensor<128x64xf32> -> !hal.buffer_view
    util.return %11, %12 : !hal.buffer_view, !hal.buffer_view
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
