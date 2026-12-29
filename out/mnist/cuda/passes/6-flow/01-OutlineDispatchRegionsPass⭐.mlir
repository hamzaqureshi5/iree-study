// PASS: OutlineDispatchRegions
// WHAT: KEY. Moves each kernel out of the main function into its own flow.executable, and leaves a 
//       flow.dispatch in its place. 
// WHY: Separates device code (the kernel) from host code (the launch), so each kernel can be 
//       compiled on its own.

// -----// IR Dump After OutlineDispatchRegionsPass: iree-flow-outline-dispatch-regions ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0) -> (d0)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  flow.executable private @predict_dispatch_0 {
    flow.executable.export public @predict_dispatch_0 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_0(%arg0: !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>>, %arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>, %arg3: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>) {
        %cst = arith.constant 0.000000e+00 : f32
        %0 = iree_tensor_ext.dispatch.tensor.load %arg0, offsets = [0], sizes = [784], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>> -> tensor<784xf32>
        %1 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0, 0], sizes = [784, 128], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>> -> tensor<784x128xf32>
        %2 = iree_tensor_ext.dispatch.tensor.load %arg2, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %3 = tensor.empty() : tensor<128xf32>
        %4 = linalg.fill ins(%cst : f32) outs(%3 : tensor<128xf32>) -> tensor<128xf32>
        %5 = linalg.vecmat ins(%0, %1 : tensor<784xf32>, tensor<784x128xf32>) outs(%4 : tensor<128xf32>) -> tensor<128xf32>
        %6 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%5, %2 : tensor<128xf32>, tensor<128xf32>) outs(%3 : tensor<128xf32>) {
        ^bb0(%in: f32, %in_0: f32, %out: f32):
          %7 = arith.addf %in, %in_0 : f32
          %8 = arith.maximumf %7, %cst : f32
          linalg.yield %8 : f32
        } -> tensor<128xf32>
        iree_tensor_ext.dispatch.tensor.store %6, %arg3, offsets = [0], sizes = [128], strides = [1] : tensor<128xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
        return
      }
    }
  }
  flow.executable private @predict_dispatch_1 {
    flow.executable.export public @predict_dispatch_1 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_1(%arg0: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>, %arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>) {
        %cst = arith.constant 0.000000e+00 : f32
        %cst_0 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
        %0 = iree_tensor_ext.dispatch.tensor.load %arg0, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %1 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0, 0], sizes = [128, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>> -> tensor<128x10xf32>
        %2 = tensor.empty() : tensor<10xf32>
        %3 = linalg.fill ins(%cst : f32) outs(%2 : tensor<10xf32>) -> tensor<10xf32>
        %4 = linalg.vecmat ins(%0, %1 : tensor<128xf32>, tensor<128x10xf32>) outs(%3 : tensor<10xf32>) -> tensor<10xf32>
        %5 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%4, %cst_0 : tensor<10xf32>, tensor<10xf32>) outs(%2 : tensor<10xf32>) {
        ^bb0(%in: f32, %in_1: f32, %out: f32):
          %6 = arith.addf %in, %in_1 : f32
          linalg.yield %6 : f32
        } -> tensor<10xf32>
        iree_tensor_ext.dispatch.tensor.store %5, %arg2, offsets = [0], sizes = [10], strides = [1] : tensor<10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
        return
      }
    }
  }
  flow.executable private @predict_dispatch_2 {
    flow.executable.export public @predict_dispatch_2 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_2(%arg0: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>>, %arg1: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>) {
        %0 = iree_tensor_ext.dispatch.tensor.load %arg0, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>> -> tensor<1x10xf32>
        %1 = tensor.empty() : tensor<1x10xf32>
        %2 = linalg.softmax dimension(1) ins(%0 : tensor<1x10xf32>) outs(%1 : tensor<1x10xf32>) -> tensor<1x10xf32>
        iree_tensor_ext.dispatch.tensor.store %2, %arg1, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : tensor<1x10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        return
      }
    }
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant dense_resource<__elided__> : tensor<128x10xf32>
    %cst_0 = arith.constant dense_resource<__elided__> : tensor<128xf32>
    %cst_1 = arith.constant dense_resource<__elided__> : tensor<784x128xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x28x28x1xf32>
    %1 = flow.tensor.reshape %0 : tensor<1x28x28x1xf32> -> tensor<784xf32>
    %2 = flow.dispatch @predict_dispatch_0::@predict_dispatch_0(%1, %cst_1, %cst_0) : (tensor<784xf32>, tensor<784x128xf32>, tensor<128xf32>) -> tensor<128xf32>
    %3 = flow.dispatch @predict_dispatch_1::@predict_dispatch_1(%2, %cst) : (tensor<128xf32>, tensor<128x10xf32>) -> tensor<10xf32>
    %4 = flow.tensor.reshape %3 : tensor<10xf32> -> tensor<1x10xf32>
    %5 = flow.dispatch @predict_dispatch_2::@predict_dispatch_2(%4) : (tensor<1x10xf32>) -> tensor<1x10xf32>
    %6 = hal.tensor.export %5 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %6 : !hal.buffer_view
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
