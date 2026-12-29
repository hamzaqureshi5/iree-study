// PASS: FormDispatchRegions
// WHAT: KEY. Picks a main operation (such as matmul) and groups it with operations that can run in 
//       the same kernel. Creates flow.dispatch.region. 
// WHY: This is the main decision in flow: it decides what each kernel contains.

// -----// IR Dump After FormDispatchRegionsPass: iree-dispatch-creation-form-dispatch-regions{aggressive-fusion=false fuse-data-tiled-convolution=false fuse-mmt4d=false fuse-multi-use-producers=true fuse-pad-with-consumers=false fuse-pad-with-producers=false max-dispatch-binding-size=9223372036854775807} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %cst = arith.constant 0.000000e+00 : f32
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<64x64xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<64x64xf32> -> tensor<64x64xf32>
    %2 = hal.tensor.import %arg1 "input1" : !hal.buffer_view -> tensor<64x64xf32>
    %3 = iree_tensor_ext.compute_barrier.start %2 : tensor<64x64xf32> -> tensor<64x64xf32>
    %4 = hal.tensor.import %arg2 "input2" : !hal.buffer_view -> tensor<128x64xf32>
    %5 = iree_tensor_ext.compute_barrier.start %4 : tensor<128x64xf32> -> tensor<128x64xf32>
    %6 = tensor.empty() : tensor<64x64xf32>
    %7 = linalg.fill ins(%cst : f32) outs(%6 : tensor<64x64xf32>) -> tensor<64x64xf32>
    %8 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %15 = linalg.matmul ins(%1, %3 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%7 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %15 : tensor<64x64xf32>
    }
    %9 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %15 = linalg.matmul ins(%3, %1 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%7 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %15 : tensor<64x64xf32>
    }
    %10 = flow.dispatch.region -> (tensor<64x64xf32>) {
      %15 = linalg.matmul ins(%8, %9 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%7 : tensor<64x64xf32>) -> tensor<64x64xf32>
      flow.return %15 : tensor<64x64xf32>
    }
    %11 = iree_tensor_ext.compute_barrier.end %10 : tensor<64x64xf32> -> tensor<64x64xf32>
    %inserted_slice = tensor.insert_slice %8 into %5[32, 0] [64, 64] [1, 1] : tensor<64x64xf32> into tensor<128x64xf32>
    %12 = iree_tensor_ext.compute_barrier.end %inserted_slice : tensor<128x64xf32> -> tensor<128x64xf32>
    %13 = hal.tensor.export %11 "output0" : tensor<64x64xf32> -> !hal.buffer_view
    %14 = hal.tensor.export %12 "output1" : tensor<128x64xf32> -> !hal.buffer_view
    util.return %13, %14 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: choose which operations go into the same kernel.
//
// CONCEPT:
//   A dispatch is one piece of work that the device runs as one kernel.
//   IREE looks for a main operation (the root, such as matmul) and adds neighbours that can share its loops.
//   Bigger kernels mean fewer launches and less memory traffic, but only if the operations fit together.
//
// BEFORE:
//   %m = linalg.matmul ins(%in, %weights)
//   %r = linalg.generic ins(%m) {add, relu}
//
// AFTER:
//   %r = flow.dispatch.region {                   // one kernel holds both
//     %m = linalg.matmul ins(%in, %weights)
//     %g = linalg.generic ins(%m) {add, relu}
//     flow.return %g
//   }
//
// WHAT CHANGED:
//   1. matmul was picked as the main operation.
//   2. add/relu uses its result, so both went into one flow.dispatch.region.
//   3. This region will become one kernel.
//
// WHY IT CHANGED:
//   - Two separate kernels would need two launches, and memory to pass %m between them.
//   - One kernel does both with one launch.
