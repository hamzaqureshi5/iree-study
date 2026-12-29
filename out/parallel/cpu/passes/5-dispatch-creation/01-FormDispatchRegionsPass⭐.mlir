// PASS: FormDispatchRegions
// WHAT: KEY. Picks a main operation (such as matmul) and groups it with operations that can run in 
//       the same kernel. Creates flow.dispatch.region. 
// WHY: This is the main decision in flow: it decides what each kernel contains.

// -----// IR Dump After FormDispatchRegionsPass: iree-dispatch-creation-form-dispatch-regions{aggressive-fusion=false fuse-data-tiled-convolution=false fuse-mmt4d=false fuse-multi-use-producers=true fuse-pad-with-consumers=false fuse-pad-with-producers=false max-dispatch-binding-size=9223372036854775807} ('util.func' operation: @main) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<512x512xf32>, %input1: tensor<512x512xf32>) -> (%output0: tensor<512x512xf32>)"}} {
    %cst = arith.constant 0.000000e+00 : f32
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<512x512xf32>
    %1 = iree_tensor_ext.compute_barrier.start %0 : tensor<512x512xf32> -> tensor<512x512xf32>
    %2 = hal.tensor.import %arg1 "input1" : !hal.buffer_view -> tensor<512x512xf32>
    %3 = iree_tensor_ext.compute_barrier.start %2 : tensor<512x512xf32> -> tensor<512x512xf32>
    %4 = tensor.empty() : tensor<512x512xf32>
    %5 = linalg.fill ins(%cst : f32) outs(%4 : tensor<512x512xf32>) -> tensor<512x512xf32>
    %6 = flow.dispatch.region -> (tensor<512x512xf32>) {
      %9 = linalg.matmul ins(%1, %3 : tensor<512x512xf32>, tensor<512x512xf32>) outs(%5 : tensor<512x512xf32>) -> tensor<512x512xf32>
      flow.return %9 : tensor<512x512xf32>
    }
    %7 = iree_tensor_ext.compute_barrier.end %6 : tensor<512x512xf32> -> tensor<512x512xf32>
    %8 = hal.tensor.export %7 "output0" : tensor<512x512xf32> -> !hal.buffer_view
    util.return %8 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: choose which operations go into the same kernel.
//
// CONCEPT:
//   A dispatch is one piece of work that the device runs as one kernel.
//   IREE looks for a main operation (the root, such as matmul) and adds neighbours that can share its loops.
//   Bigger kernels mean fewer launches and less memory traffic, but only if the operations fit together.
//
// BEFORE:
//   %m = linalg.matmul ins(%in, %weights)
//   %r = linalg.generic ins(%m) {add, relu}
//
// AFTER:
//   %r = flow.dispatch.region {                   // one kernel holds both
//     %m = linalg.matmul ins(%in, %weights)
//     %g = linalg.generic ins(%m) {add, relu}
//     flow.return %g
//   }
//
// WHAT CHANGED:
//   1. matmul was picked as the main operation.
//   2. add/relu uses its result, so both went into one flow.dispatch.region.
//   3. This region will become one kernel.
//
// WHY IT CHANGED:
//   - Two separate kernels would need two launches, and memory to pass %m between them.
//   - One kernel does both with one launch.
