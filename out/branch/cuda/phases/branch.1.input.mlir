module {
  util.func public @main(%arg0: tensor<64x64xf32>, %arg1: tensor<64x64xf32>, %arg2: tensor<128x64xf32>) -> (tensor<64x64xf32>, tensor<128x64xf32>) {
    %cst = arith.constant 0.000000e+00 : f32
    %0 = tensor.empty() : tensor<64x64xf32>
    %1 = linalg.fill ins(%cst : f32) outs(%0 : tensor<64x64xf32>) -> tensor<64x64xf32>
    %2 = linalg.matmul ins(%arg0, %arg1 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%1 : tensor<64x64xf32>) -> tensor<64x64xf32>
    %3 = linalg.matmul ins(%arg1, %arg0 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%1 : tensor<64x64xf32>) -> tensor<64x64xf32>
    %4 = linalg.matmul ins(%2, %3 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%1 : tensor<64x64xf32>) -> tensor<64x64xf32>
    %inserted_slice = tensor.insert_slice %2 into %arg2[32, 0] [64, 64] [1, 1] : tensor<64x64xf32> into tensor<128x64xf32>
    util.return %4, %inserted_slice : tensor<64x64xf32>, tensor<128x64xf32>
  }
}
