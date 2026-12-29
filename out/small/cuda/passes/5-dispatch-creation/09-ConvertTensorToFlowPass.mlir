// PASS: ConvertTensorToFlow
// WHAT: Turns tensor operations left outside the kernels (reshape, slice, insert) into flow.tensor 
//       ops. Also tidies the kernel body. 
// WHY: Everything the host does with tensors must be a flow op before the stream phase.

// -----// IR Dump After ConvertTensorToFlowPass: iree-dispatch-creation-convert-tensor-to-flow{max-dispatch-binding-size=9223372036854775807} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = flow.dispatch.workgroups(%0) : (tensor<1x4xf32>) -> tensor<1x2xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>) {
      %cst = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
      %cst_0 = arith.constant 5.000000e-01 : f32
      %cst_1 = arith.constant 0.000000e+00 : f32
      %3 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
      %4 = tensor.empty() : tensor<1x2xf32>
      %5 = linalg.fill ins(%cst_1 : f32) outs(%4 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %6 = linalg.matmul ins(%3, %cst : tensor<1x4xf32>, tensor<4x2xf32>) outs(%5 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %7 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%6 : tensor<1x2xf32>) outs(%4 : tensor<1x2xf32>) {
      ^bb0(%in: f32, %out: f32):
        %8 = arith.addf %in, %cst_0 : f32
        %9 = arith.maximumf %8, %cst_1 : f32
        linalg.yield %9 : f32
      } -> tensor<1x2xf32>
      iree_tensor_ext.dispatch.tensor.store %7, %arg2, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
      flow.return
    }
    %2 = hal.tensor.export %1 "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %2 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (mnist, branch) =====
// IN SHORT: turn the reshapes and slices outside kernels into flow ops.
//
// CONCEPT:
//   Not every operation becomes a kernel. Some only change the shape, or copy a part of a tensor.
//   The host handles these with flow.tensor ops. A reshape costs nothing, an update is a copy.
//
// BEFORE:
//   %1 = tensor.collapse_shape %0 : tensor<1x28x28x1xf32> into tensor<784xf32>
//   %6 = tensor.insert_slice %3 into %2[32, 0]
//
// AFTER:
//   %1 = flow.tensor.reshape %0 : tensor<1x28x28x1xf32> -> tensor<784xf32>
//   %6 = flow.tensor.update %3, %2[%c32, %c0]
//
// WHAT CHANGED:
//   1. collapse_shape became flow.tensor.reshape: same data, new shape.
//   2. insert_slice became flow.tensor.update: writes %3 into %2, starting at row 32.
//
// WHY IT CHANGED:
//   - These operations run outside the kernels, so the host must handle them.
//   - The stream phase knows how to translate flow ops, but not these tensor ops.
