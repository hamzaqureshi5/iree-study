// PASS: CollapseDimensions
// WHAT: Merges loops that always move together into one loop, where possible. 
// WHY: Fewer loops are easier to tile and vectorize later.
// NOTE: nothing changed in this model, you can skip this file

// -----// IR Dump After CollapseDimensionsPass: iree-dispatch-creation-collapse-dimensions{max-iterations=10} ('util.func' operation: @main) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<1x4xf32> -> tensor<1x4xf32>
    %2 = flow.dispatch.region -> (tensor<1x2xf32>) {
      %5 = tensor.empty() : tensor<1x2xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %cst_0 = arith.constant 5.000000e-01 : f32
      %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %cst_1 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
      %7 = linalg.matmul ins(%1, %cst_1 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%6 : tensor<1x2xf32>) -> tensor<1x2xf32>
      %8 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%7 : tensor<1x2xf32>) outs(%5 : tensor<1x2xf32>) {
      ^bb0(%in: f32, %out: f32):
        %9 = arith.addf %in, %cst_0 : f32
        %10 = arith.maximumf %9, %cst : f32
        linalg.yield %10 : f32
      } -> tensor<1x2xf32>
      flow.return %8 : tensor<1x2xf32>
    }
    %collapsed = tensor.collapse_shape %2 [[0, 1]] : tensor<1x2xf32> into tensor<2xf32>
    %3 = iree_tensor_ext.compute_barrier.end %collapsed : tensor<2xf32> -> tensor<2xf32>
    %expanded = tensor.expand_shape %3 [[0, 1]] output_shape [1, 2] : tensor<2xf32> into tensor<1x2xf32>
    %4 = hal.tensor.export %expanded "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %4 : !hal.buffer_view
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
