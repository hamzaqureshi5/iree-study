// PASS: PackDispatchOperands
// WHAT: Converts the numbers passed to a kernel into i32 values. A 64-bit number becomes two i32 
//       values. 
// WHY: The device interface accepts only i32 for these numbers.

// -----// IR Dump After PackDispatchOperandsPass: iree-stream-pack-dispatch-operands ('builtin.module' operation) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  stream.executable private @main_dispatch_0 {
    stream.executable.export public @main_dispatch_0_matmul_64x64x64_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0_matmul_64x64x64_f32(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: !stream.binding {stream.alignment = 64 : index}, %arg3: i32, %arg4: i32, %arg5: i32, %arg6: i32, %arg7: i32, %arg8: i32) {
        %c32_i64 = arith.constant 32 : i64
        %0 = arith.extui %arg4 : i32 to i64
        %1 = arith.shli %0, %c32_i64 : i64
        %2 = arith.extui %arg3 : i32 to i64
        %3 = arith.ori %2, %1 : i64
        %4 = arith.index_castui %3 {stream.values = [0 : index]} : i64 to index
        %c32_i64_0 = arith.constant 32 : i64
        %5 = arith.extui %arg6 : i32 to i64
        %6 = arith.shli %5, %c32_i64_0 : i64
        %7 = arith.extui %arg5 : i32 to i64
        %8 = arith.ori %7, %6 : i64
        %9 = arith.index_castui %8 {stream.alignment = 16384 : index, stream.values = [0 : index, 16384 : index]} : i64 to index
        %c32_i64_1 = arith.constant 32 : i64
        %10 = arith.extui %arg8 : i32 to i64
        %11 = arith.shli %10, %c32_i64_1 : i64
        %12 = arith.extui %arg7 : i32 to i64
        %13 = arith.ori %12, %11 : i64
        %14 = arith.index_castui %13 {stream.alignment = 16384 : index, stream.values = [0 : index, 16384 : index]} : i64 to index
        %15:3 = util.assume.int 
            %4[<umin = 0, umax = 0>, <umin = 0, umax = 0>, <umin = 0, umax = 0>], 
            %9[<umin = 0, umax = 0>, <umin = 0, umax = 0>, <umin = 16384, umax = 16384, udiv = 16384>], 
            %14[<umin = 0, umax = 0>, <umin = 16384, umax = 16384, udiv = 16384>, <umin = 0, umax = 0>]
          : index, index, index
        %cst = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %16 = stream.binding.subspan %arg0[%15#0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %17 = stream.binding.subspan %arg1[%15#1] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %18 = stream.binding.subspan %arg2[%15#2] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        %19 = iree_tensor_ext.dispatch.tensor.load %16, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %20 = iree_tensor_ext.dispatch.tensor.load %17, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %21 = tensor.empty() : tensor<64x64xf32>
        %22 = linalg.fill ins(%cst : f32) outs(%21 : tensor<64x64xf32>) -> tensor<64x64xf32>
        %23 = linalg.matmul ins(%19, %20 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%22 : tensor<64x64xf32>) -> tensor<64x64xf32>
        iree_tensor_ext.dispatch.tensor.store %23, %18, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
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
    %c0_i64 = arith.constant 0 : i64
    %c0_i32 = arith.constant 0 : i32
    %c32_i64 = arith.constant 32 : i64
    %c0_i32_3 = arith.constant 0 : i32
    %c0_i64_4 = arith.constant 0 : i64
    %c0_i32_5 = arith.constant 0 : i32
    %c32_i64_6 = arith.constant 32 : i64
    %c0_i32_7 = arith.constant 0 : i32
    %c0_i64_8 = arith.constant 0 : i64
    %c0_i32_9 = arith.constant 0 : i32
    %c32_i64_10 = arith.constant 32 : i64
    %c0_i32_11 = arith.constant 0 : i32
    %c0_i64_12 = arith.constant 0 : i64
    %c0_i32_13 = arith.constant 0 : i32
    %c32_i64_14 = arith.constant 32 : i64
    %c0_i32_15 = arith.constant 0 : i32
    %c0_i64_16 = arith.constant 0 : i64
    %c0_i32_17 = arith.constant 0 : i32
    %c32_i64_18 = arith.constant 32 : i64
    %c0_i32_19 = arith.constant 0 : i32
    %c16384_i64 = arith.constant 16384 : i64
    %c16384_i32 = arith.constant 16384 : i32
    %c32_i64_20 = arith.constant 32 : i64
    %c0_i64_21 = arith.constant 0 : i64
    %c0_i32_22 = arith.constant 0 : i32
    %c0_i64_23 = arith.constant 0 : i64
    %c0_i32_24 = arith.constant 0 : i32
    %c32_i64_25 = arith.constant 32 : i64
    %c0_i32_26 = arith.constant 0 : i32
    %c16384_i64_27 = arith.constant 16384 : i64
    %c16384_i32_28 = arith.constant 16384 : i32
    %c32_i64_29 = arith.constant 32 : i64
    %c0_i64_30 = arith.constant 0 : i64
    %c0_i32_31 = arith.constant 0 : i32
    %c0_i64_32 = arith.constant 0 : i64
    %c0_i32_33 = arith.constant 0 : i32
    %c32_i64_34 = arith.constant 32 : i64
    %c0_i32_35 = arith.constant 0 : i32
    %4 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%3) => with(%0 as %arg3: !stream.resource<external>{%c16384}, %1 as %arg4: !stream.resource<external>{%c16384}, %2 as %arg5: !stream.resource<external>{%c32768}, %result as %arg6: !stream.resource<external>{%c16384}, %result_0 as %arg7: !stream.resource<transient>{%c32768}) {
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32, %c0_i32_3, %c0_i32_5, %c0_i32_7, %c0_i32_9, %c0_i32_11 : i32, i32, i32, i32, i32, i32) {
          ro %arg3[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg4[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0_2 for %c32768] : !stream.resource<transient>{%c32768}
        }
        stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32_13, %c0_i32_15, %c0_i32_17, %c0_i32_19, %c16384_i32, %c0_i32_22 : i32, i32, i32, i32, i32, i32) {
          ro %arg4[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          ro %arg3[%c0_2 for %c16384] : !stream.resource<external>{%c16384},
          wo %arg7[%c0_2 for %c32768] : !stream.resource<transient>{%c32768}
        }
      }
      stream.cmd.concurrent {
        stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%c0_i32_24, %c0_i32_26, %c16384_i32_28, %c0_i32_31, %c0_i32_33, %c0_i32_35 : i32, i32, i32, i32, i32, i32) {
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
// IN SHORT: one 64-bit number becomes two 32-bit numbers.
//
// CONCEPT:
//   Besides buffers, a kernel can get a few small numbers, such as offsets.
//   The device interface passes them as 32-bit values. Larger numbers must be split and joined again.
//
// BEFORE:
//   func.func @kernel(..., %offset: index)
//
// AFTER:
//   func.func @kernel(..., %low: i32, %high: i32)           // one 64-bit number, two halves
//     %offset = %low | (%high << 32)                        // joined again inside the kernel
//
// WHAT CHANGED:
//   1. The 64-bit offset was split into two 32-bit numbers, low and high.
//   2. The kernel joins them again, so it gets the same value.
//
// WHY IT CHANGED:
//   - The device interface accepts only 32-bit numbers for these arguments.
