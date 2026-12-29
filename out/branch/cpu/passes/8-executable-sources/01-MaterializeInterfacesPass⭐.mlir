// PASS: MaterializeInterfaces
// WHAT: KEY. Turns stream.executable into hal.executable, with one variant for each target (CPU or 
//       CUDA). Kernel arguments become numbered bindings. 
// WHY: Codegen must know which device it compiles for, and in which numbered slot each buffer will 
//       arrive.

// -----// IR Dump After MaterializeInterfacesPass: iree-hal-materialize-interfaces ('builtin.module' operation) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#pipeline_layout = #hal.pipeline.layout<constants = 2, bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  hal.executable private @main_dispatch_0 {
    hal.executable.variant public @embedded_elf_x86_64 target(#executable_target_embedded_elf_x86_64) {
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
        stream.cmd.dispatch @main_dispatch_0::@embedded_elf_x86_64::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32, %c0_i32 : i32, i32) {
          ro %arg3[%c0 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg4[%c0 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0 for %c32768] : !stream.resource<transient>{%c32768}
        }
        stream.cmd.dispatch @main_dispatch_0::@embedded_elf_x86_64::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32, %c16384_i32 : i32, i32) {
          ro %arg4[%c0 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg3[%c0 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0 for %c32768] : !stream.resource<transient>{%c32768}
        }
      }
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@embedded_elf_x86_64::@main_dispatch_0_matmul_64x64x64_f32(%c16384_i32, %c0_i32 : i32, i32) {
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
