// PASS: ConvertDispatchRegionsToWorkgroups
// WHAT: KEY. Turns flow.dispatch.region into flow.dispatch.workgroups, with explicit readonly 
//       inputs and writeonly outputs. Adds load and store. 
// WHY: A kernel is compiled separately, so it cannot use outside values directly.

// -----// IR Dump After ConvertDispatchRegionsToWorkgroupsPass: iree-dispatch-creation-convert-dispatch-regions-to-workgroups ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = flow.dispatch.workgroups(%0) : (tensor<1x4xf32>) -> tensor<1x2xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>) {
      %3 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
      %4 = tensor.empty() : tensor<1x2xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %cst_0 = arith.constant 5.000000e-01 : f32
      %5 = linalg.fill ins(%cst : f32) outs(%4 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
      %6 = linalg.matmul ins(%3, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%5 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %7 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%6 : tensor<1x2xf32>) outs(%4 : tensor<1x2xf32>) {
      ^bb0(%in: f32, %out: f32):
        %8 = arith.addf %in, %cst_0 : f32
        %9 = arith.maximumf %8, %cst : f32
        linalg.yield %9 : f32
      } -> tensor<1x2xf32>
      iree_tensor_ext.dispatch.tensor.store %7, %arg2, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
      flow.return
    }
    %collapsed = tensor.collapse_shape %1 [[0, 1]] : tensor<1x2xf32> into tensor<2xf32>
    %expanded = tensor.expand_shape %collapsed [[0, 1]] output_shape [1, 2] : tensor<2xf32> into tensor<1x2xf32>
    %2 = hal.tensor.export %expanded "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %2 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (parallel) =====
// IN SHORT: give the kernel clear inputs and outputs.
//
// CONCEPT:
//   A region can still see values around it. A real kernel cannot, because it runs on another device.
//   So the kernel must be isolated: everything it uses comes in as an argument.
//   A workgroup is one part of the kernel's work. Many workgroups can run at the same time.
//
// BEFORE:
//   %r = flow.dispatch.region {
//     %m = linalg.matmul ins(%a, %b)                    // uses outside values directly
//     flow.return %m
//   }
//
// AFTER:
//   %r = flow.dispatch.workgroups(%a, %b) = (%arg0: readonly, %arg1: readonly, %arg2: writeonly) {
//     %x = iree_tensor_ext.dispatch.tensor.load %arg0   // read the inputs
//     %y = iree_tensor_ext.dispatch.tensor.load %arg1
//     %m = linalg.matmul ins(%x, %y)
//     iree_tensor_ext.dispatch.tensor.store %m, %arg2   // write the output
//     flow.return
//   }
//
// WHAT CHANGED:
//   1. %a and %b are now listed as inputs of the kernel.
//   2. Inputs are readonly and the output is writeonly.
//   3. The kernel loads its inputs, computes, and stores the result. It uses nothing from outside.
//
// WHY IT CHANGED:
//   - The kernel will be compiled separately and run on the device.
//   - It cannot see values in the host function, so everything must come in through its arguments.
