// One tiny neural-network layer: output = relu(input x weights + bias)
func.func @main(%input: tensor<1x4xf32>) -> tensor<1x2xf32> {
  %weights = arith.constant dense<[[1.0, -1.0], [2.0, -2.0], [3.0, -3.0], [4.0, -4.0]]> : tensor<4x2xf32>
  %bias = arith.constant dense<[[0.5, 0.5]]> : tensor<1x2xf32>
  %zero = arith.constant 0.0 : f32

  // input x weights
  %empty = tensor.empty() : tensor<1x2xf32>
  %init = linalg.fill ins(%zero : f32) outs(%empty : tensor<1x2xf32>) -> tensor<1x2xf32>
  %mul = linalg.matmul ins(%input, %weights : tensor<1x4xf32>, tensor<4x2xf32>)
                       outs(%init : tensor<1x2xf32>) -> tensor<1x2xf32>

  // + bias
  %add = arith.addf %mul, %bias : tensor<1x2xf32>

  // relu: max(x, 0)
  %zeros = arith.constant dense<0.0> : tensor<1x2xf32>
  %relu = arith.maximumf %add, %zeros : tensor<1x2xf32>
  return %relu : tensor<1x2xf32>
}
