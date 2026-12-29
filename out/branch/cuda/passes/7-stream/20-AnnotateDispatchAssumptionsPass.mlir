// PASS: AnnotateDispatchAssumptions
// WHAT: Adds util.assume.int inside the kernel, with the minimum, maximum and divisor of each 
//       number passed in. 
// WHY: Codegen can use these facts to produce simpler code.

// -----// IR Dump After AnnotateDispatchAssumptionsPass: iree-stream-annotate-dispatch-assumptions ('builtin.module' operation) //----- //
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
      func.func @main_dispatch_0_matmul_64x64x64_f32(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: !stream.binding {stream.alignment = 64 : index}, %arg3: index {stream.values = [0 : index]}, %arg4: index {stream.alignment = 16384 : index, stream.values = [0 : index, 16384 : index]}, %arg5: index {stream.alignment = 16384 : index, stream.values = [0 : index, 16384 : index]}) {
        %0:3 = util.assume.int 
            %arg3[<umin = 0, umax = 0>, <umin = 0, umax = 0>, <umin = 0, umax = 0>], 
            %arg4[<umin = 0, umax = 0>, <umin = 0, umax = 0>, <umin = 16384, umax = 16384, udiv = 16384>], 
            %arg5[<umin = 0, umax = 0>, <umin = 16384, umax = 16384, udiv = 16384>, <umin = 0, umax = 0>]
          : index, index, index
        %cst = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %1 = stream.binding.subspan %arg0[%0#0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %2 = stream.binding.subspan %arg1[%0#1] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %3 = stream.binding.subspan %arg2[%0#2] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        %4 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %5 = iree_tensor_ext.dispatch.tensor.load %2, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %6 = tensor.empty() : tensor<64x64xf32>
        %7 = linalg.fill ins(%cst : f32) outs(%6 : tensor<64x64xf32>) -> tensor<64x64xf32>
        %8 = linalg.matmul ins(%4, %5 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%7 : tensor<64x64xf32>) -> tensor<64x64xf32>
        iree_tensor_ext.dispatch.tensor.store %8, %3, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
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
    %result, %result_timepoint = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<external>{%c16384} => !stream.timepoint
    %result_0, %result_timepoint_1 = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<transient>{%c32768} => !stream.timepoint
    %3 = stream.timepoint.join max(%result_timepoint, %result_timepoint_1) => !stream.timepoint
    %c0_2 = arith.constant 0 : index
    %4 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%3) => with(%0 as %arg3: !stream.resource<external>{%c16384}, %1 as %arg4: !stream.resource<external>{%c16384}, %2 as %arg5: !stream.resource<external>{%c32768}, %result as %arg6: !stream.resource<external>{%c16384}, %result_0 as %arg7: !stream.resource<transient>{%c32768}) {
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%c0, %c0, %c0 : index, index, index) {
          ro %arg3[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg4[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0_2 for %c32768] : !stream.resource<transient>{%c32768}
        }
        stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%c0, %c0, %c16384 : index, index, index) {
          ro %arg4[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg3[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0_2 for %c32768] : !stream.resource<transient>{%c32768}
        }
      }
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%c0, %c16384, %c0 : index, index, index) {
          ro %arg7[%c0_2 for %c32768] : !stream.resource<transient>{%c32768},
          ro %arg7[%c0_2 for %c32768] : !stream.resource<transient>{%c32768},
          wo %arg6[%c0_2 for %c16384] : !stream.resource<external>{%c16384}
        }
        stream.cmd.copy %arg7[%c0], %arg5[%c8192], %c16384 : !stream.resource<transient>{%c32768} -> !stream.resource<external>{%c32768}
      }
    } => !stream.timepoint
    %5 = stream.resource.dealloca on(#hal.device.affinity<@__device_0>) await(%4) => %result_0 : !stream.resource<transient>{%c32768} => !stream.timepoint
    %6:2 = stream.timepoint.await %5 => %result, %2 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
    %7 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %6#0 : tensor<64x64xf32> in !stream.resource<external>{%c16384} -> !hal.buffer_view
    %8 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %6#1 : tensor<128x64xf32> in !stream.resource<external>{%c32768} -> !hal.buffer_view
    util.return %7, %8 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: tell codegen which values a number can have.
//
// CONCEPT:
//   The compiler can see every launch of a kernel, so it knows all values a number can have.
//   An assumption tells codegen "this is always true", so it can leave out checks and calculations.
//
// BEFORE:
//   %0 = stream.binding.subspan %arg0[%offset]
//
// AFTER:
//   %known = util.assume.int %offset<umin = 0, umax = 0>    // the offset is always 0
//   %0 = stream.binding.subspan %arg0[%known]
//
// WHAT CHANGED:
//   1. util.assume.int was added. It tells codegen the smallest and largest value of %offset.
//   2. Here both are 0, so the offset is always 0.
//
// WHY IT CHANGED:
//   - Codegen looks at the kernel only, and cannot see which numbers the host passes.
//   - When it knows the possible values, it can produce simpler code.
