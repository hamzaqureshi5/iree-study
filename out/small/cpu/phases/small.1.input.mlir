module {
  util.func public @main(%arg0: tensor<1x4xf32>) -> tensor<1x2xf32> {
    %cst = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
    %cst_0 = arith.constant dense<5.000000e-01> : tensor<1x2xf32>
    %cst_1 = arith.constant 0.000000e+00 : f32
    %0 = tensor.empty() : tensor<1x2xf32>
    %1 = linalg.fill ins(%cst_1 : f32) outs(%0 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %2 = linalg.matmul ins(%arg0, %cst : tensor<1x4xf32>, tensor<4x2xf32>) outs(%1 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %3 = arith.addf %2, %cst_0 : tensor<1x2xf32>
    %cst_2 = arith.constant dense<0.000000e+00> : tensor<1x2xf32>
    %4 = arith.maximumf %3, %cst_2 : tensor<1x2xf32>
    util.return %4 : tensor<1x2xf32>
  }
}
