// PASS: OutlineDispatchRegions
// WHAT: KEY. Moves each kernel out of the main function into its own flow.executable, and leaves a 
//       flow.dispatch in its place. 
// WHY: Separates device code (the kernel) from host code (the launch), so each kernel can be 
//       compiled on its own.

// -----// IR Dump After OutlineDispatchRegionsPass: iree-flow-outline-dispatch-regions ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  flow.executable private @main_dispatch_0 {
    flow.executable.export public @main_dispatch_0 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0(%arg0: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>, %arg1: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>) {
        %cst = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
        %cst_0 = arith.constant 5.000000e-01 : f32
        %cst_1 = arith.constant 0.000000e+00 : f32
        %0 = iree_tensor_ext.dispatch.tensor.load %arg0, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
        %1 = tensor.empty() : tensor<1x2xf32>
        %2 = linalg.fill ins(%cst_1 : f32) outs(%1 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %3 = linalg.matmul ins(%0, %cst : tensor<1x4xf32>, tensor<4x2xf32>) outs(%2 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %4 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%3 : tensor<1x2xf32>) outs(%1 : tensor<1x2xf32>) {
        ^bb0(%in: f32, %out: f32):
          %5 = arith.addf %in, %cst_0 : f32
          %6 = arith.maximumf %5, %cst_1 : f32
          linalg.yield %6 : f32
        } -> tensor<1x2xf32>
        iree_tensor_ext.dispatch.tensor.store %4, %arg1, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = flow.dispatch @main_dispatch_0::@main_dispatch_0(%0) : (tensor<1x4xf32>) -> tensor<1x2xf32>
    %2 = hal.tensor.export %1 "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %2 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: move the kernel out of the main function.
//
// CONCEPT:
//   A program has two kinds of code: host code (decides what to run) and device code (does the math).
//   Until now they were mixed in one function. Outlining separates them:
//   the kernel becomes an executable, and the host keeps only a launch by name.
//
// BEFORE:
//   util.func @main {
//     %r = flow.dispatch.workgroups(%in) { matmul, add, relu }    // kernel is inside @main
//   }
//
// AFTER:
//   flow.executable @main_dispatch_0 {
//     func.func @main_dispatch_0 { matmul, add, relu }            // the kernel (device code)
//   }
//   util.func @main {
//     %r = flow.dispatch @main_dispatch_0(%in)                    // only the launch (host code)
//   }
//
// WHAT CHANGED:
//   1. The kernel body moved out of @main into its own flow.executable.
//   2. @main keeps only a flow.dispatch, which launches the kernel by name.
//
// WHY IT CHANGED:
//   - The kernel runs on the device and @main runs on the host, so they are compiled differently.
//   - Separate functions make this possible.
