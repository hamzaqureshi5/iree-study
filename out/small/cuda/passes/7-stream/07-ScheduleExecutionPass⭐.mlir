// PASS: ScheduleExecution
// WHAT: KEY. Groups work into stream.async.execute, a batch that is sent to the device together. 
//       Each batch gives a timepoint, which means "this work is finished". 
// WHY: The host submits once and does not wait between kernels.

// -----// IR Dump After ScheduleExecutionPass: iree-stream-schedule-execution ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  stream.executable private @main_dispatch_0 {
    stream.executable.export public @main_dispatch_0_matmul_1x2x4_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0_matmul_1x2x4_f32(%arg0: !stream.binding, %arg1: !stream.binding) {
        %cst = arith.constant 0.000000e+00 : f32
        %cst_0 = arith.constant 5.000000e-01 : f32
        %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
        %2 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
        %3 = tensor.empty() : tensor<1x2xf32>
        %4 = linalg.fill ins(%cst : f32) outs(%3 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %5 = linalg.matmul ins(%2, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%4 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %6 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%5 : tensor<1x2xf32>) outs(%3 : tensor<1x2xf32>) {
        ^bb0(%in: f32, %out: f32):
          %7 = arith.addf %in, %cst_0 : f32
          %8 = arith.maximumf %7, %cst : f32
          linalg.yield %8 : f32
        } -> tensor<1x2xf32>
        iree_tensor_ext.dispatch.tensor.store %6, %1, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %c0 = arith.constant 0 : index
    %c8 = arith.constant 8 : index
    %c16 = arith.constant 16 : index
    %c4 = arith.constant 4 : index
    %c1 = arith.constant 1 : index
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c4]) type(%element_type_f32) encoding(%dense_row_major)
    %0 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x4xf32> in !stream.resource<external>{%c16}
    %results, %result_timepoint = stream.async.execute on(#hal.device.affinity<@__device_0>) with(%0 as %arg1: !stream.resource<external>{%c16}) -> !stream.resource<external>{%c8} {
      %3 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_1x2x4_f32(%arg1[%c0 to %c16 for %c16]) : (!stream.resource<external>{%c16}) -> !stream.resource<external>{%c8}
      stream.yield %3 : !stream.resource<external>{%c8}
    } => !stream.timepoint
    %1 = stream.timepoint.await %result_timepoint => %results : !stream.resource<external>{%c8}
    %2 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %1 : tensor<1x2xf32> in !stream.resource<external>{%c8} -> !hal.buffer_view
    util.return %2 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: put the kernels into one batch.
//
// CONCEPT:
//   Host and device work at the same time (asynchronously). The host submits work and can continue.
//   Submitting has a cost, so work is collected in a batch: an execute region.
//   A timepoint is a marker for "this batch is finished". Others can wait for it.
//
// BEFORE:
//   %out = stream.async.dispatch @kernel(%in)
//
// AFTER:
//   %res, %done = stream.async.execute with(%in) {               // start of the batch
//     %x = stream.async.dispatch @kernel(%in)                    // same kernel as before
//     stream.yield %x                                            // the result leaves the batch
//   }                                                            // %done = "batch is finished"
//   %out = stream.timepoint.await %done => %res                  // wait, then use the result
//
// WHAT CHANGED:
//   1. The kernel was put inside a batch, which is sent to the device in one go.
//   2. The batch also returns %done, a timepoint that says when it is finished.
//   3. await was added, so nobody uses the result too early.
//
// WHY IT CHANGED:
//   - Without a batch, the host would submit one kernel, wait, then submit the next.
//   - With a batch, it submits everything once and waits once.
//   - small has only one kernel, so the gain shows in bigger models such as mnist.
