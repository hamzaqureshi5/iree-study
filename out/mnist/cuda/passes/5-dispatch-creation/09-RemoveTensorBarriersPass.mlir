// PASS: RemoveTensorBarriers
// WHAT: Deletes the compute_barrier.start and compute_barrier.end markers. 
// WHY: They only controlled how reshapes moved. That work is finished.

// -----// IR Dump After RemoveTensorBarriersPass: iree-dispatch-creation-remove-tensor-barriers ('util.func' operation: @predict) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0) -> (d0)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant dense_resource<__elided__> : tensor<128x10xf32>
    %cst_0 = arith.constant dense_resource<__elided__> : tensor<128xf32>
    %cst_1 = arith.constant dense_resource<__elided__> : tensor<784x128xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x28x28x1xf32>
    %collapsed = tensor.collapse_shape %0 [[0, 1, 2, 3]] : tensor<1x28x28x1xf32> into tensor<784xf32>
    %1 = flow.dispatch.region -> (tensor<128xf32>) {
      %5 = tensor.empty() : tensor<128xf32>
      %cst_2 = arith.constant 0.000000e+00 : f32
      %6 = linalg.fill ins(%cst_2 : f32) outs(%5 : tensor<128xf32>) -> tensor<128xf32>
      %7 = linalg.vecmat ins(%collapsed, %cst_1 : tensor<784xf32>, tensor<784x128xf32>) outs(%6 : tensor<128xf32>) -> tensor<128xf32>
      %8 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%7, %cst_0 : tensor<128xf32>, tensor<128xf32>) outs(%5 : tensor<128xf32>) {
      ^bb0(%in: f32, %in_3: f32, %out: f32):
        %9 = arith.addf %in, %in_3 : f32
        %10 = arith.maximumf %9, %cst_2 : f32
        linalg.yield %10 : f32
      } -> tensor<128xf32>
      flow.return %8 : tensor<128xf32>
    }
    %2 = flow.dispatch.region -> (tensor<10xf32>) {
      %5 = tensor.empty() : tensor<10xf32>
      %cst_2 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
      %cst_3 = arith.constant 0.000000e+00 : f32
      %6 = linalg.fill ins(%cst_3 : f32) outs(%5 : tensor<10xf32>) -> tensor<10xf32>
      %7 = linalg.vecmat ins(%1, %cst : tensor<128xf32>, tensor<128x10xf32>) outs(%6 : tensor<10xf32>) -> tensor<10xf32>
      %8 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%7, %cst_2 : tensor<10xf32>, tensor<10xf32>) outs(%5 : tensor<10xf32>) {
      ^bb0(%in: f32, %in_4: f32, %out: f32):
        %9 = arith.addf %in, %in_4 : f32
        linalg.yield %9 : f32
      } -> tensor<10xf32>
      flow.return %8 : tensor<10xf32>
    }
    %expanded = tensor.expand_shape %2 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %3 = flow.dispatch.region -> (tensor<1x10xf32>) {
      %5 = tensor.empty() : tensor<1x10xf32>
      %6 = linalg.softmax dimension(1) ins(%expanded : tensor<1x10xf32>) outs(%5 : tensor<1x10xf32>) -> tensor<1x10xf32>
      flow.return %6 : tensor<1x10xf32>
    }
    %4 = hal.tensor.export %3 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %4 : !hal.buffer_view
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
