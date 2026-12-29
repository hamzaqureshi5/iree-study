// PASS: MaterializeDefaultWorkgroupCountRegion
// WHAT: KEY. Adds the count() region with a placeholder. 
// WHY: The host must know how many workgroups to launch. Codegen fills in the real number after it 
//       chooses the tile size.

// -----// IR Dump After MaterializeDefaultWorkgroupCountRegionPass: iree-dispatch-creation-materialize-default-workgroup-count-region ('util.func' operation: @predict) //----- //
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
    %1 = flow.tensor.reshape %0 : tensor<1x28x28x1xf32> -> tensor<784xf32>
    %2 = flow.dispatch.workgroups(%1, %cst_1, %cst_0) : (tensor<784xf32>, tensor<784x128xf32>, tensor<128xf32>) -> tensor<128xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>>, %arg3: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>, %arg4: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>) {
      %cst_2 = arith.constant 0.000000e+00 : f32
      %7 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0], sizes = [784], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>> -> tensor<784xf32>
      %8 = iree_tensor_ext.dispatch.tensor.load %arg2, offsets = [0, 0], sizes = [784, 128], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>> -> tensor<784x128xf32>
      %9 = iree_tensor_ext.dispatch.tensor.load %arg3, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
      %10 = tensor.empty() : tensor<128xf32>
      %11 = linalg.fill ins(%cst_2 : f32) outs(%10 : tensor<128xf32>) -> tensor<128xf32>
      %12 = linalg.vecmat ins(%7, %8 : tensor<784xf32>, tensor<784x128xf32>) outs(%11 : tensor<128xf32>) -> tensor<128xf32>
      %13 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%12, %9 : tensor<128xf32>, tensor<128xf32>) outs(%10 : tensor<128xf32>) {
      ^bb0(%in: f32, %in_3: f32, %out: f32):
        %14 = arith.addf %in, %in_3 : f32
        %15 = arith.maximumf %14, %cst_2 : f32
        linalg.yield %15 : f32
      } -> tensor<128xf32>
      iree_tensor_ext.dispatch.tensor.store %13, %arg4, offsets = [0], sizes = [128], strides = [1] : tensor<128xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
      flow.return
    } count() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    %3 = flow.dispatch.workgroups(%2, %cst) : (tensor<128xf32>, tensor<128x10xf32>) -> tensor<10xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>>, %arg3: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>) {
      %cst_2 = arith.constant 0.000000e+00 : f32
      %cst_3 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
      %7 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
      %8 = iree_tensor_ext.dispatch.tensor.load %arg2, offsets = [0, 0], sizes = [128, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>> -> tensor<128x10xf32>
      %9 = tensor.empty() : tensor<10xf32>
      %10 = linalg.fill ins(%cst_2 : f32) outs(%9 : tensor<10xf32>) -> tensor<10xf32>
      %11 = linalg.vecmat ins(%7, %8 : tensor<128xf32>, tensor<128x10xf32>) outs(%10 : tensor<10xf32>) -> tensor<10xf32>
      %12 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%11, %cst_3 : tensor<10xf32>, tensor<10xf32>) outs(%9 : tensor<10xf32>) {
      ^bb0(%in: f32, %in_4: f32, %out: f32):
        %13 = arith.addf %in, %in_4 : f32
        linalg.yield %13 : f32
      } -> tensor<10xf32>
      iree_tensor_ext.dispatch.tensor.store %12, %arg3, offsets = [0], sizes = [10], strides = [1] : tensor<10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
      flow.return
    } count() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    %4 = flow.tensor.reshape %3 : tensor<10xf32> -> tensor<1x10xf32>
    %5 = flow.dispatch.workgroups(%4) : (tensor<1x10xf32>) -> tensor<1x10xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>) {
      %7 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>> -> tensor<1x10xf32>
      %8 = tensor.empty() : tensor<1x10xf32>
      %9 = linalg.softmax dimension(1) ins(%7 : tensor<1x10xf32>) outs(%8 : tensor<1x10xf32>) -> tensor<1x10xf32>
      iree_tensor_ext.dispatch.tensor.store %9, %arg2, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : tensor<1x10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
      flow.return
    } count() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    %6 = hal.tensor.export %5 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %6 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (parallel) =====
// IN SHORT: add a place for the number of workgroups.
//
// CONCEPT:
//   The work of a kernel is split into workgroups in a 3D grid: x, y and z.
//   The host must give this number when it launches the kernel.
//   count() is a small function on the host side that calculates it.
//
// BEFORE:
//   %r = flow.dispatch.workgroups(%a, %b) { ... }
//
// AFTER:
//   %r = flow.dispatch.workgroups(%a, %b) { ... }
//     count() -> (index, index, index) {
//       %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()   // placeholder
//       flow.return %x, %y, %z
//     }
//
// WHAT CHANGED:
//   1. A count() region was added. It returns how many workgroups to launch in x, y and z.
//   2. The number is not known yet. Codegen fills it in after choosing the tile size.
//
// WHY IT CHANGED:
//   - The host launches the kernel, so it must know how many workgroups to start.
//   - The number depends on the tile size, which is chosen later, so a placeholder is used now.
