// PASS: PropagateTimepoints
// WHAT: KEY. Passes timepoints from the work that produces data to the work that uses it 
//       (await(...) on the execute op). 
// WHY: Device work can wait for other device work directly, without stopping the host.

// -----// IR Dump After PropagateTimepointsPass: iree-stream-propagate-timepoints ('builtin.module' operation) //----- //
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
    %3 = stream.timepoint.immediate => !stream.timepoint
    %4 = stream.timepoint.immediate => !stream.timepoint
    %5 = stream.timepoint.immediate => !stream.timepoint
    %6 = stream.timepoint.join max(%3, %4, %5) => !stream.timepoint
    %results:2, %result_timepoint = stream.async.execute on(#hal.device.affinity<@__device_0>) await(%6) => with(%0 as %arg3: !stream.resource<external>{%c16384}, %1 as %arg4: !stream.resource<external>{%c16384}, %2 as %arg5: !stream.resource<external>{%c32768}) -> (!stream.resource<external>{%c16384}, %2{%c32768}) {
      %10:2 = stream.async.concurrent with(%arg3 as %arg6: !stream.resource<external>{%c16384}, %arg4 as %arg7: !stream.resource<external>{%c16384}) -> (!stream.resource<transient>{%c16384}, !stream.resource<transient>{%c16384}) {
        %12 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%arg6[%c0 to %c16384 for %c16384], %arg7[%c0 to %c16384 for %c16384]) : (!stream.resource<external>{%c16384}, !stream.resource<external>{%c16384}) -> !stream.resource<transient>{%c16384}
        %13 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%arg7[%c0 to %c16384 for %c16384], %arg6[%c0 to %c16384 for %c16384]) : (!stream.resource<external>{%c16384}, !stream.resource<external>{%c16384}) -> !stream.resource<transient>{%c16384}
        stream.yield %12, %13 : !stream.resource<transient>{%c16384}, !stream.resource<transient>{%c16384}
      }
      %11:2 = stream.async.concurrent with(%10#0 as %arg6: !stream.resource<transient>{%c16384}, %10#1 as %arg7: !stream.resource<transient>{%c16384}, %arg5 as %arg8: !stream.resource<external>{%c32768}) -> (!stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}) {
        %12 = stream.async.dispatch @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%arg6[%c0 to %c16384 for %c16384], %arg7[%c0 to %c16384 for %c16384]) : (!stream.resource<transient>{%c16384}, !stream.resource<transient>{%c16384}) -> !stream.resource<external>{%c16384}
        %13 = stream.async.update %arg6, %arg8[%c8192 to %c24576] : !stream.resource<transient>{%c16384} -> %arg8 as !stream.resource<external>{%c32768}
        stream.yield %12, %13 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
      }
      stream.yield %11#0, %11#1 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
    } => !stream.timepoint
    %7:2 = stream.timepoint.await %result_timepoint => %results#0, %results#1 : !stream.resource<external>{%c16384}, !stream.resource<external>{%c32768}
    %8 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %7#0 : tensor<64x64xf32> in !stream.resource<external>{%c16384} -> !hal.buffer_view
    %9 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %7#1 : tensor<128x64xf32> in !stream.resource<external>{%c32768} -> !hal.buffer_view
    util.return %8, %9 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: tell each batch what it must wait for.
//
// CONCEPT:
//   A timepoint says when some work is finished. The next batch can wait for it by itself.
//   So the host does not have to stop in between: it submits everything, and the device keeps the order.
//
// BEFORE:
//   %res, %done = stream.async.execute with(%in) { ... }
//
// AFTER:
//   %t = stream.timepoint.immediate                              // means "already finished"
//   %res, %done = stream.async.execute await(%t) => with(%in) { ... }    // start after %t
//
// WHAT CHANGED:
//   1. The batch now has await(%t): what must be finished before it starts.
//   2. In small, nothing runs before it, so %t is "already finished".
//   3. If an earlier batch made %in, %t would be the timepoint of that batch.
//
// WHY IT CHANGED:
//   - Without it, the host must wait for one batch before it submits the next.
//   - With await(...), the device waits by itself and the host can continue.
