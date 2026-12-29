// PASS: ScheduleConcurrency
// WHAT: KEY. Inside a batch, puts kernels that do not depend on each other into 
//       stream.async.concurrent. 
// WHY: The device may run them at the same time. Only matters when the model has parallel branches.

// -----// IR Dump After ScheduleConcurrencyPass: iree-stream-schedule-concurrency ('util.func' operation: @main) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  stream.executable private @main_dispatch_0 {
    stream.executable.export public @main_dispatch_0_matmul_64x64x64_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0_matmul_64x64x64_f32(%arg0: !stream.binding, %arg1: !stream.binding, %arg2: !stream.binding) {
        %cst = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %2 = stream.binding.subspan %arg2[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        %3 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %4 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %5 = tensor.empty() : tensor<64x64xf32>
        %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<64x64xf32>) -> tensor<64x64xf32>
        %7 = linalg.matmul ins(%3, %4 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%6 : tensor<64x64xf32>) -> tensor<64x64xf32>
        iree_tensor_ext.dispatch.tensor.store %7, %2, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %c24576 = arith.constant 24576 : index
    %c8192 = arith.constant 8192 : index
    %c0 = arith.constant 0 : index
    %c32768 = arith.constant 32768 : index
    %c16384 = arith.constant 16384 : index
    %c128 = arith.constant 128 : index
    %c64 = arith.constant 64 : index
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c64, %c64]) type(%element_type_f32) encoding(%dense_row_major)
    %0 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<64x64xf32> in !stream.resource<external>{%c16384}
    hal.buffer_view.assert<%arg1 : !hal.buffer_view> message("input1") shape([%c64, %c64]) type(%element_type_f32) encoding(%dense_row_major)
    %1 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg1 : !hal.buffer_view -> tensor<64x64xf32> in !stream.resource<external>{%c16384}
    hal.buffer_view.assert<%arg2 : !hal.buffer_view> message("input2") shape([%c128, %c64]) type(%element_type_f32) encoding(%dense_row_major)
    %2 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg2 : !hal.buffer_view -> tensor<128x64xf32> in !stream.resource<external>{%c32768}
    %results:2, %result_timepoint = stream.async.execute on(#hal.device.affinity<@__device_0>) with(%0 as %arg3: !stream.resource<external>{%c16384}, %1 as %arg4: !stream.resource<external>{%c16384}, %2 as %arg5: !stream.resource<external>{%c32768}) -> (!stream.resource<external>{%c16384}, %2{%c32768}) {
      %6:2 = stream.async.concurrent with(%arg3 as %arg6: !stream.resource<external>{%c16384}, %arg4 as %arg7: !stream.resource<external>{%c16384}) -> (!stream.resource<transient>{%c16384}, !stream.resource<transient>{%c16384}) {
        %8 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%arg6[%c0 to %c16384 for %c16384], %arg7[%c0 to %c16384 for %c16384]) : (!stream.resource<external>{%c16384}, !stream.resource<external>{%c16384}) -> !stream.resource<transient>{%c16384}
        %9 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%arg7[%c0 to %c16384 for %c16384], %arg6[%c0 to %c16384 for %c16384]) : (!stream.resource<external>{%c16384}, !stream.resource<external>{%c16384}) -> !stream.resource<transient>{%c16384}
        stream.yield %8, %9 : !stream.resource<transient>{%c16384}, !stream.resource<transient>{%c16384}
      }
      %7:2 = stream.async.concurrent with(%6#0 as %arg6: !stream.resource<transient>{%c16384}, %6#1 as %arg7: !stream.resource<transient>{%c16384}, %arg5 as %arg8: !stream.resource<external>{%c32768}) -> (!stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}) {
        %8 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%arg6[%c0 to %c16384 for %c16384], %arg7[%c0 to %c16384 for %c16384]) : (!stream.resource<transient>{%c16384}, !stream.resource<transient>{%c16384}) -> !stream.resource<external>{%c16384}
        %9 = stream.async.update %arg6, %arg8[%c8192 to %c24576] : !stream.resource<transient>{%c16384} -> %arg8 as !stream.resource<external>{%c32768}
        stream.yield %8, %9 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
      }
      stream.yield %7#0, %7#1 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
    } => !stream.timepoint
    %3:2 = stream.timepoint.await %result_timepoint => %results#0, %results#1 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
    %4 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %3#0 : tensor<64x64xf32> in !stream.resource<external>{%c16384} -> !hal.buffer_view
    %5 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %3#1 : tensor<128x64xf32> in !stream.resource<external>{%c32768} -> !hal.buffer_view
    util.return %4, %5 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (branch) =====
// IN SHORT: group the kernels that can run at the same time.
//
// CONCEPT:
//   If operation B uses the result of A, there is a dependency, and B must run after A.
//   Without a dependency, the order does not matter and both may run at the same time.
//   The pass finds groups with no dependencies inside a batch.
//
// BEFORE:
//   stream.async.execute {
//     %l = stream.async.dispatch @kernel(%a, %b)
//     %r = stream.async.dispatch @kernel(%b, %a)       // does not need %l
//     %j = stream.async.dispatch @kernel(%l, %r)       // needs both
//   }
//
// AFTER:
//   stream.async.execute {
//     %l, %r = stream.async.concurrent {               // these two may run together
//       stream.async.dispatch @kernel(%a, %b)
//       stream.async.dispatch @kernel(%b, %a)
//     }
//     %j = stream.async.dispatch @kernel(%l, %r)       // runs after them
//   }
//
// WHAT CHANGED:
//   1. %l and %r do not need each other, so they went into one concurrent group.
//   2. %j needs both results, so it stays after the group.
//
// WHY IT CHANGED:
//   - Without groups, %r would wait for %l, even though it does not need it.
//   - Now the device may run both at the same time, which can be faster.
