// PASS: BubbleUpExpandShapes
// WHAT: Moves expand_shape up and collapse_shape down, past the compute operations. 
// WHY: A reshape between two operations blocks fusion. After this they are directly connected.

// -----// IR Dump After BubbleUpExpandShapesPass: iree-dispatch-creation-bubble-up-expand-shapes{enable-reshape-movement-across-reductions=false} ('util.func' operation: @main) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %cst = arith.constant 5.000000e-01 : f32
    %cst_0 = arith.constant 0.000000e+00 : f32
    %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<1x4xf32> -> tensor<1x4xf32>
    %2 = tensor.empty() : tensor<1x2xf32>
    %3 = linalg.fill ins(%cst_0 : f32) outs(%2 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %4 = linalg.matmul ins(%1, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%3 : tensor<1x2xf32>) -> tensor<1x2xf32>
    %5 = tensor.empty() : tensor<1x2xf32>
    %6 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%4 : tensor<1x2xf32>) outs(%5 : tensor<1x2xf32>) {
    ^bb0(%in: f32, %out: f32):
      %9 = arith.addf %in, %cst : f32
      %10 = arith.maximumf %9, %cst_0 : f32
      linalg.yield %10 : f32
    } -> tensor<1x2xf32>
    %collapsed = tensor.collapse_shape %6 [[0, 1]] : tensor<1x2xf32> into tensor<2xf32>
    %7 = iree_tensor_ext.compute_barrier.end %collapsed : tensor<2xf32> -> tensor<2xf32>
    %expanded = tensor.expand_shape %7 [[0, 1]] output_shape [1, 2] : tensor<2xf32> into tensor<1x2xf32>
    %8 = hal.tensor.export %expanded "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %8 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: move the reshape out of the way, so two operations can be fused.
//
// CONCEPT:
//   A reshape (expand_shape, collapse_shape) changes only the shape, not the data.
//   But when it sits between two operations, their loops no longer match, so they cannot be fused.
//   The order can be swapped safely, so the reshape is moved away from the compute operations.
//
// BEFORE:
//   %m = linalg.matmul ...                  -> tensor<1x2xf32>
//   %c = tensor.collapse_shape %m           -> tensor<2xf32>      // reshape is in between
//   %r = linalg.generic ins(%c) {add, relu} -> tensor<2xf32>
//
// AFTER:
//   %m = linalg.matmul ...                  -> tensor<1x2xf32>
//   %r = linalg.generic ins(%m) {add, relu} -> tensor<1x2xf32>    // directly connected
//   %c = tensor.collapse_shape %r           -> tensor<2xf32>      // reshape moved down
//
// WHAT CHANGED:
//   1. collapse_shape moved from before the add/relu to after it.
//   2. The add/relu now works on 1x2 instead of 2. The values are the same.
//   3. matmul and add/relu are now directly connected, so they can be fused.
//
// WHY IT CHANGED:
//   - A reshape between two operations stops them from being fused.
//   - With the reshape out of the way, matmul and add/relu can go into one kernel.
