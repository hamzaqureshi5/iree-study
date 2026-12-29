#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d1)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
#map2 = affine_map<(d0, d1) -> (d0)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.global private @"__iree_flow___sm_node17__model.layer-1.kernel" = dense_resource<__elided__> : tensor<784x128xf32>
  util.global private @"__iree_flow___sm_node18__model.layer-1.bias" = dense_resource<__elided__> : tensor<128xf32>
  util.global private @"__iree_flow___sm_node24__model.layer-2.kernel" = dense_resource<__elided__> : tensor<128x10xf32>
  util.global private @"__iree_flow___sm_node25__model.layer-2.bias" = dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant 0.000000e+00 : f32
    %cst_0 = arith.constant 0xFF800000 : f32
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x28x28x1xf32>
    %__iree_flow___sm_node25__model.layer-2.bias = util.global.load @"__iree_flow___sm_node25__model.layer-2.bias" : tensor<10xf32>
    %__iree_flow___sm_node24__model.layer-2.kernel = util.global.load @"__iree_flow___sm_node24__model.layer-2.kernel" : tensor<128x10xf32>
    %__iree_flow___sm_node18__model.layer-1.bias = util.global.load @"__iree_flow___sm_node18__model.layer-1.bias" : tensor<128xf32>
    %__iree_flow___sm_node17__model.layer-1.kernel = util.global.load @"__iree_flow___sm_node17__model.layer-1.kernel" : tensor<784x128xf32>
    %collapsed = tensor.collapse_shape %0 [[0, 1, 2, 3]] : tensor<1x28x28x1xf32> into tensor<784xf32>
    %1 = tensor.empty() : tensor<128xf32>
    %2 = linalg.fill ins(%cst : f32) outs(%1 : tensor<128xf32>) -> tensor<128xf32>
    %3 = linalg.vecmat ins(%collapsed, %__iree_flow___sm_node17__model.layer-1.kernel : tensor<784xf32>, tensor<784x128xf32>) outs(%2 : tensor<128xf32>) -> tensor<128xf32>
    %expanded = tensor.expand_shape %3 [[0, 1]] output_shape [1, 128] : tensor<128xf32> into tensor<1x128xf32>
    %4 = tensor.empty() : tensor<1x128xf32>
    %5 = linalg.generic {indexing_maps = [#map, #map1], iterator_types = ["parallel", "parallel"]} ins(%__iree_flow___sm_node18__model.layer-1.bias : tensor<128xf32>) outs(%4 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x128xf32>
    %6 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded, %5 : tensor<1x128xf32>, tensor<1x128xf32>) outs(%4 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.addf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x128xf32>
    %7 = linalg.generic {indexing_maps = [#map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%6 : tensor<1x128xf32>) outs(%4 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = arith.maximumf %in, %cst : f32
      linalg.yield %25 : f32
    } -> tensor<1x128xf32>
    %collapsed_1 = tensor.collapse_shape %7 [[0, 1]] : tensor<1x128xf32> into tensor<128xf32>
    %8 = tensor.empty() : tensor<10xf32>
    %9 = linalg.fill ins(%cst : f32) outs(%8 : tensor<10xf32>) -> tensor<10xf32>
    %10 = linalg.vecmat ins(%collapsed_1, %__iree_flow___sm_node24__model.layer-2.kernel : tensor<128xf32>, tensor<128x10xf32>) outs(%9 : tensor<10xf32>) -> tensor<10xf32>
    %expanded_2 = tensor.expand_shape %10 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %11 = tensor.empty() : tensor<1x10xf32>
    %12 = linalg.generic {indexing_maps = [#map, #map1], iterator_types = ["parallel", "parallel"]} ins(%__iree_flow___sm_node25__model.layer-2.bias : tensor<10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %13 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded_2, %12 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.addf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %14 = tensor.empty() : tensor<1xf32>
    %15 = linalg.fill ins(%cst_0 : f32) outs(%14 : tensor<1xf32>) -> tensor<1xf32>
    %16 = linalg.generic {indexing_maps = [#map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%13 : tensor<1x10xf32>) outs(%15 : tensor<1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = arith.maximumf %out, %in : f32
      linalg.yield %25 : f32
    } -> tensor<1xf32>
    %17 = linalg.generic {indexing_maps = [#map2, #map1], iterator_types = ["parallel", "parallel"]} ins(%16 : tensor<1xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %18 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%13, %17 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.subf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %19 = linalg.generic {indexing_maps = [#map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%18 : tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = math.exp %in : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %20 = linalg.fill ins(%cst : f32) outs(%14 : tensor<1xf32>) -> tensor<1xf32>
    %21 = linalg.generic {indexing_maps = [#map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%19 : tensor<1x10xf32>) outs(%20 : tensor<1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = arith.addf %out, %in : f32
      linalg.yield %25 : f32
    } -> tensor<1xf32>
    %22 = linalg.generic {indexing_maps = [#map2, #map1], iterator_types = ["parallel", "parallel"]} ins(%21 : tensor<1xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %23 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%19, %22 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.divf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %24 = hal.tensor.export %23 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %24 : !hal.buffer_view
  }
}
