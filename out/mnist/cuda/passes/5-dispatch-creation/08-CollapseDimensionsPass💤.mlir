// PASS: CollapseDimensions
// WHAT: Merges loops that always move together into one loop, where possible. 
// WHY: Fewer loops are easier to tile and vectorize later.
// NOTE: nothing changed in this model, you can skip this file

// -----// IR Dump After CollapseDimensionsPass: iree-dispatch-creation-collapse-dimensions{max-iterations=10} ('util.func' operation: @predict) //----- //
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
    %1 = iree_tensor_ext.compute_barrier.start %collapsed : tensor<784xf32> -> tensor<784xf32>
    %2 = flow.dispatch.region -> (tensor<128xf32>) {
      %7 = tensor.empty() : tensor<128xf32>
      %cst_2 = arith.constant 0.000000e+00 : f32
      %8 = linalg.fill ins(%cst_2 : f32) outs(%7 : tensor<128xf32>) -> tensor<128xf32>
      %9 = linalg.vecmat ins(%1, %cst_1 : tensor<784xf32>, tensor<784x128xf32>) outs(%8 : tensor<128xf32>) -> tensor<128xf32>
      %10 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%9, %cst_0 : tensor<128xf32>, tensor<128xf32>) outs(%7 : tensor<128xf32>) {
      ^bb0(%in: f32, %in_3: f32, %out: f32):
        %11 = arith.addf %in, %in_3 : f32
        %12 = arith.maximumf %11, %cst_2 : f32
        linalg.yield %12 : f32
      } -> tensor<128xf32>
      flow.return %10 : tensor<128xf32>
    }
    %3 = flow.dispatch.region -> (tensor<10xf32>) {
      %7 = tensor.empty() : tensor<10xf32>
      %cst_2 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
      %cst_3 = arith.constant 0.000000e+00 : f32
      %8 = linalg.fill ins(%cst_3 : f32) outs(%7 : tensor<10xf32>) -> tensor<10xf32>
      %9 = linalg.vecmat ins(%2, %cst : tensor<128xf32>, tensor<128x10xf32>) outs(%8 : tensor<10xf32>) -> tensor<10xf32>
      %10 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%9, %cst_2 : tensor<10xf32>, tensor<10xf32>) outs(%7 : tensor<10xf32>) {
      ^bb0(%in: f32, %in_4: f32, %out: f32):
        %11 = arith.addf %in, %in_4 : f32
        linalg.yield %11 : f32
      } -> tensor<10xf32>
      flow.return %10 : tensor<10xf32>
    }
    %expanded = tensor.expand_shape %3 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %4 = flow.dispatch.region -> (tensor<1x10xf32>) {
      %7 = tensor.empty() : tensor<1x10xf32>
      %8 = linalg.softmax dimension(1) ins(%expanded : tensor<1x10xf32>) outs(%7 : tensor<1x10xf32>) -> tensor<1x10xf32>
      flow.return %8 : tensor<1x10xf32>
    }
    %5 = iree_tensor_ext.compute_barrier.end %4 : tensor<1x10xf32> -> tensor<1x10xf32>
    %6 = hal.tensor.export %5 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %6 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (general example, our models do not trigger it) =====
// IN SHORT: several loops become one longer loop.
//
// CONCEPT:
//   A tensor of 8x16 is stored as 128 values in a row.
//   If an operation does not care about rows and columns, two loops can become one over all values.
//
// BEFORE:
//   linalg.generic ins(%x : tensor<8x16xf32>) {add}     // 2 loops: 8 and 16
//
// AFTER:
//   linalg.generic ins(%y : tensor<128xf32>)  {add}     // 1 loop: 8 x 16 = 128
//
// WHAT CHANGED:
//   1. Two loops (8 and 16) became one loop of 128.
//   2. This is possible because the add treats every element the same way.
//
// WHY IT CHANGED:
//   - One long loop is easier to split into tiles and to vectorize than two short ones.
