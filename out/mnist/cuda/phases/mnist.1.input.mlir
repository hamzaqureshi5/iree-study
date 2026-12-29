#map = affine_map<(d0, d1) -> (d1)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
#map2 = affine_map<(d0, d1) -> (d0)>
module {
  util.global private @"__iree_flow___sm_node17__model.layer-1.kernel" = dense_resource<__elided__> : tensor<784x128xf32>
  util.global private @"__iree_flow___sm_node18__model.layer-1.bias" = dense_resource<__elided__> : tensor<128xf32>
  util.global private @"__iree_flow___sm_node24__model.layer-2.kernel" = dense_resource<__elided__> : tensor<128x10xf32>
  util.global private @"__iree_flow___sm_node25__model.layer-2.bias" = dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
  util.func public @predict(%arg0: tensor<1x28x28x1xf32>) -> tensor<1x10xf32> attributes {iree.reflection = {abi = "sip", abiv = 1 : i32, sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant 0xFF800000 : f32
    %cst_0 = arith.constant 0.000000e+00 : f32
    %__iree_flow___sm_node25__model.layer-2.bias = util.global.load @"__iree_flow___sm_node25__model.layer-2.bias" : tensor<10xf32>
    %__iree_flow___sm_node24__model.layer-2.kernel = util.global.load @"__iree_flow___sm_node24__model.layer-2.kernel" : tensor<128x10xf32>
    %__iree_flow___sm_node18__model.layer-1.bias = util.global.load @"__iree_flow___sm_node18__model.layer-1.bias" : tensor<128xf32>
    %__iree_flow___sm_node17__model.layer-1.kernel = util.global.load @"__iree_flow___sm_node17__model.layer-1.kernel" : tensor<784x128xf32>
    %collapsed = tensor.collapse_shape %arg0 [[0, 1, 2, 3]] : tensor<1x28x28x1xf32> into tensor<784xf32>
    %0 = tensor.empty() : tensor<128xf32>
    %1 = linalg.fill ins(%cst_0 : f32) outs(%0 : tensor<128xf32>) -> tensor<128xf32>
    %2 = linalg.vecmat ins(%collapsed, %__iree_flow___sm_node17__model.layer-1.kernel : tensor<784xf32>, tensor<784x128xf32>) outs(%1 : tensor<128xf32>) -> tensor<128xf32>
    %expanded = tensor.expand_shape %2 [[0, 1]] output_shape [1, 128] : tensor<128xf32> into tensor<1x128xf32>
    %3 = tensor.empty() : tensor<1x128xf32>
    %4 = linalg.generic {indexing_maps = [#map, #map1], iterator_types = ["parallel", "parallel"]} ins(%__iree_flow___sm_node18__model.layer-1.bias : tensor<128xf32>) outs(%3 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x128xf32>
    %5 = tensor.empty() : tensor<1x128xf32>
    %6 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded, %4 : tensor<1x128xf32>, tensor<1x128xf32>) outs(%5 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %32 = arith.addf %in, %in_3 : f32
      linalg.yield %32 : f32
    } -> tensor<1x128xf32>
    %7 = tensor.empty() : tensor<1x128xf32>
    %8 = linalg.generic {indexing_maps = [#map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%6 : tensor<1x128xf32>) outs(%7 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %out: f32):
      %32 = arith.maximumf %in, %cst_0 : f32
      linalg.yield %32 : f32
    } -> tensor<1x128xf32>
    %collapsed_1 = tensor.collapse_shape %8 [[0, 1]] : tensor<1x128xf32> into tensor<128xf32>
    %9 = tensor.empty() : tensor<10xf32>
    %10 = linalg.fill ins(%cst_0 : f32) outs(%9 : tensor<10xf32>) -> tensor<10xf32>
    %11 = linalg.vecmat ins(%collapsed_1, %__iree_flow___sm_node24__model.layer-2.kernel : tensor<128xf32>, tensor<128x10xf32>) outs(%10 : tensor<10xf32>) -> tensor<10xf32>
    %expanded_2 = tensor.expand_shape %11 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %12 = tensor.empty() : tensor<1x10xf32>
    %13 = linalg.generic {indexing_maps = [#map, #map1], iterator_types = ["parallel", "parallel"]} ins(%__iree_flow___sm_node25__model.layer-2.bias : tensor<10xf32>) outs(%12 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %14 = tensor.empty() : tensor<1x10xf32>
    %15 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded_2, %13 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%14 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %32 = arith.addf %in, %in_3 : f32
      linalg.yield %32 : f32
    } -> tensor<1x10xf32>
    %16 = tensor.empty() : tensor<1xf32>
    %17 = linalg.fill ins(%cst : f32) outs(%16 : tensor<1xf32>) -> tensor<1xf32>
    %18 = linalg.generic {indexing_maps = [#map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%15 : tensor<1x10xf32>) outs(%17 : tensor<1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %32 = arith.maximumf %out, %in : f32
      linalg.yield %32 : f32
    } -> tensor<1xf32>
    %19 = tensor.empty() : tensor<1x10xf32>
    %20 = linalg.generic {indexing_maps = [#map2, #map1], iterator_types = ["parallel", "parallel"]} ins(%18 : tensor<1xf32>) outs(%19 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %21 = tensor.empty() : tensor<1x10xf32>
    %22 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%15, %20 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%21 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %32 = arith.subf %in, %in_3 : f32
      linalg.yield %32 : f32
    } -> tensor<1x10xf32>
    %23 = tensor.empty() : tensor<1x10xf32>
    %24 = linalg.generic {indexing_maps = [#map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%22 : tensor<1x10xf32>) outs(%23 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      %32 = math.exp %in : f32
      linalg.yield %32 : f32
    } -> tensor<1x10xf32>
    %25 = tensor.empty() : tensor<1xf32>
    %26 = linalg.fill ins(%cst_0 : f32) outs(%25 : tensor<1xf32>) -> tensor<1xf32>
    %27 = linalg.generic {indexing_maps = [#map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%24 : tensor<1x10xf32>) outs(%26 : tensor<1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %32 = arith.addf %out, %in : f32
      linalg.yield %32 : f32
    } -> tensor<1xf32>
    %28 = tensor.empty() : tensor<1x10xf32>
    %29 = linalg.generic {indexing_maps = [#map2, #map1], iterator_types = ["parallel", "parallel"]} ins(%27 : tensor<1xf32>) outs(%28 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %30 = tensor.empty() : tensor<1x10xf32>
    %31 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%24, %29 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%30 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %32 = arith.divf %in, %in_3 : f32
      linalg.yield %32 : f32
    } -> tensor<1x10xf32>
    util.return %31 : tensor<1x10xf32>
  }
}
