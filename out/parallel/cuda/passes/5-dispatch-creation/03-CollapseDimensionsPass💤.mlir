// PASS: CollapseDimensions
// WHAT: Merges loops that always move together into one loop, where possible. 
// WHY: Fewer loops are easier to tile and vectorize later.
// NOTE: nothing changed in this model, you can skip this file

// -----// IR Dump After CollapseDimensionsPass: iree-dispatch-creation-collapse-dimensions{max-iterations=10} ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<512x512xf32>, %input1: tensor<512x512xf32>) -> (%output0: tensor<512x512xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<512x512xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<512x512xf32> -> tensor<512x512xf32>
    %2 = hal.tensor.import %arg1 "input1" : !hal.buffer_view -> tensor<512x512xf32>
    %3 = iree_tensor_ext.compute_barrier.start %2 : tensor<512x512xf32> -> tensor<512x512xf32>
    %4 = flow.dispatch.region -> (tensor<512x512xf32>) {
      %7 = tensor.empty() : tensor<512x512xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %8 = linalg.fill ins(%cst : f32) outs(%7 : tensor<512x512xf32>) -> tensor<512x512xf32>
      %9 = linalg.matmul ins(%1, %3 : tensor<512x512xf32>, tensor<512x512xf32>) outs(%8 : tensor<512x512xf32>) -> tensor<512x512xf32>
      flow.return %9 : tensor<512x512xf32>
    }
    %5 = iree_tensor_ext.compute_barrier.end %4 : tensor<512x512xf32> -> tensor<512x512xf32>
    %6 = hal.tensor.export %5 "output0" : tensor<512x512xf32> -> !hal.buffer_view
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
