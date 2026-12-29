module {
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %cst = arith.constant 0.000000e+00 : f32
    %cst_0 = arith.constant dense<5.000000e-01> : tensor<1x2xf32>
    %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
    %cst_2 = arith.constant dense<0.000000e+00> : tensor<1x2xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = tensor.empty() : tensor<1x2xf32>
    %2 = linalg.fill ins(%cst : f32) outs(%1 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %3 = linalg.matmul ins(%0, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%2 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %4 = arith.addf %3, %cst_0 : tensor<1x2xf32>
    %5 = arith.maximumf %4, %cst_2 : tensor<1x2xf32>
    %6 = hal.tensor.export %5 "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %6 : !hal.buffer_view
  }
}
