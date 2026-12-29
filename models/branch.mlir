// Two independent matmuls (l and r), then one that needs both (j).
// Shows how stream runs independent kernels at the same time.
func.func @main(%a: tensor<64x64xf32>, %b: tensor<64x64xf32>, %t: tensor<128x64xf32>) -> (tensor<64x64xf32>, tensor<128x64xf32>) {
  %z = arith.constant 0.0 : f32
  %e = tensor.empty() : tensor<64x64xf32>
  %f = linalg.fill ins(%z : f32) outs(%e : tensor<64x64xf32>) -> tensor<64x64xf32>
  %l = linalg.matmul ins(%a, %b : tensor<64x64xf32>, tensor<64x64xf32>) outs(%f : tensor<64x64xf32>) -> tensor<64x64xf32>
  %r = linalg.matmul ins(%b, %a : tensor<64x64xf32>, tensor<64x64xf32>) outs(%f : tensor<64x64xf32>) -> tensor<64x64xf32>
  %j = linalg.matmul ins(%l, %r : tensor<64x64xf32>, tensor<64x64xf32>) outs(%f : tensor<64x64xf32>) -> tensor<64x64xf32>
  %u = tensor.insert_slice %l into %t[32, 0] [64, 64] [1, 1] : tensor<64x64xf32> into tensor<128x64xf32>
  return %j, %u : tensor<64x64xf32>, tensor<128x64xf32>
}
