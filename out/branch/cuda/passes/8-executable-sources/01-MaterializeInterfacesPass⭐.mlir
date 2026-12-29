// PASS: MaterializeInterfaces
// WHAT: KEY. Turns stream.executable into hal.executable, with one variant for each target (CPU or 
//       CUDA). Kernel arguments become numbered bindings. 
// WHY: Codegen must know which device it compiles for, and in which numbered slot each buffer will 
//       arrive.

// -----// IR Dump After MaterializeInterfacesPass: iree-hal-materialize-interfaces ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#pipeline_layout = #hal.pipeline.layout<constants = 2, bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  hal.executable private @main_dispatch_0 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @main_dispatch_0_matmul_64x64x64_f32 ordinal(0) layout(#pipeline_layout) count(%arg0: !hal.device) -> (index, index, index) {
        %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
        hal.return %x, %y, %z : index, index, index
      }
      builtin.module {
        func.func @main_dispatch_0_matmul_64x64x64_f32() {
          %cst = arith.constant 0.000000e+00 : f32
          %c0 = arith.constant 0 : index
          %0 = hal.interface.constant.load layout(#pipeline_layout) ordinal(0) : i32
          %1 = hal.interface.constant.load layout(#pipeline_layout) ordinal(1) : i32
          %2 = arith.index_castui %0 : i32 to index
          %3 = arith.index_castui %1 : i32 to index
          %4:2 = util.assume.int 
              %2[<umin = 0, umax = 0>, <umin = 0, umax = 0>, <umin = 16384, umax = 16384, udiv = 16384>], 
              %3[<umin = 0, umax = 0>, <umin = 16384, umax = 16384, udiv = 16384>, <umin = 0, umax = 0>]
            : index, index
          %5 = hal.interface.binding.subspan layout(#pipeline_layout) binding(0) alignment(64) offset(%c0) flags("ReadOnly|Indirect") : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
          %6 = hal.interface.binding.subspan layout(#pipeline_layout) binding(1) alignment(64) offset(%4#0) flags("ReadOnly|Indirect") : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
          %7 = hal.interface.binding.subspan layout(#pipeline_layout) binding(2) alignment(64) offset(%4#1) flags(Indirect) : !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
          %8 = iree_tensor_ext.dispatch.tensor.load %5, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
          %9 = iree_tensor_ext.dispatch.tensor.load %6, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
          %10 = tensor.empty() : tensor<64x64xf32>
          %11 = linalg.fill ins(%cst : f32) outs(%10 : tensor<64x64xf32>) -> tensor<64x64xf32>
          %12 = linalg.matmul ins(%8, %9 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%11 : tensor<64x64xf32>) -> tensor<64x64xf32>
          iree_tensor_ext.dispatch.tensor.store %12, %7, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
          return
        }
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %c16384_i32 = arith.constant 16384 : i32
    %c0_i32 = arith.constant 0 : i32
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
    %4 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%3) => with(%0 as %arg3: !stream.resource<external>{%c16384}, %1 as %arg4: !stream.resource<external>{%c16384}, %2 as %arg5: !stream.resource<external>{%c32768}, %result as %arg6: !stream.resource<external>{%c16384}, %result_0 as %arg7: !stream.resource<transient>{%c32768}) {
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@cuda_nvptx_fb::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32, %c0_i32 : i32, i32) {
          ro %arg3[%c0 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg4[%c0 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0 for %c32768] : !stream.resource<transient>{%c32768}
        }
        stream.cmd.dispatch @main_dispatch_0::@cuda_nvptx_fb::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32, %c16384_i32 : i32, i32) {
          ro %arg4[%c0 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg3[%c0 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0 for %c32768] : !stream.resource<transient>{%c32768}
        }
      }
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@cuda_nvptx_fb::@main_dispatch_0_matmul_64x64x64_f32(%c16384_i32, %c0_i32 : i32, i32) {
          ro %arg7[%c0 for %c32768] : !stream.resource<transient>{%c32768},
          ro %arg7[%c0 for %c32768] : !stream.resource<transient>{%c32768},
          wo %arg6[%c0 for %c16384] : !stream.resource<external>{%c16384}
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



// ===== EXAMPLE: what this pass does (small, CPU) =====
// IN SHORT: prepare the kernel for one real target.
//
// CONCEPT:
//   Until now the kernel was for no particular device. A variant is the kernel for one target.
//   The interface is the agreement between host and kernel: which slot holds which buffer.
//   Both sides use slot numbers, so they can be compiled separately.
//
// BEFORE:
//   stream.executable @main_dispatch_0 {                         // no target yet
//     func.func @kernel(%arg0: !stream.binding, %arg1: !stream.binding) {
//       %in  = stream.binding.subspan %arg0[0]                   // input buffer
//       %out = stream.binding.subspan %arg1[0]                   // output buffer
//       matmul, add, relu
//     }
//   }
//   stream.cmd.dispatch @main_dispatch_0::@kernel
//
// AFTER:
//   hal.executable @main_dispatch_0 {
//     hal.executable.variant @embedded_elf_x86_64 {              // the target (@cuda_nvptx_fb on CUDA)
//       func.func @kernel() {                                    // no arguments any more
//         %in  = hal.interface.binding.subspan binding(0) offset(0)    // slot 0 = input
//         %out = hal.interface.binding.subspan binding(1) offset(0)    // slot 1 = output
//         matmul, add, relu                                      // unchanged
//       }
//     }
//   }
//   stream.cmd.dispatch @main_dispatch_0::@embedded_elf_x86_64::@kernel
//
// WHAT CHANGED:
//   1. stream.executable became hal.executable, with a variant inside for the target.
//   2. The kernel arguments became numbered slots: binding(0) and binding(1).
//   3. The layout was added. It lists the slots, and says that slot 0 is read only.
//   4. The dispatch in @main now also names the variant. The rest of @main is the same.
//
// WHY IT CHANGED:
//   - CPU and CUDA need different code, so codegen must know the target.
//   - Host and kernel are compiled separately. The slot numbers are how they agree on the buffers.
