// PASS: OutlineDispatchRegions
// WHAT: KEY. Moves each kernel out of the main function into its own flow.executable, and leaves a 
//       flow.dispatch in its place. 
// WHY: Separates device code (the kernel) from host code (the launch), so each kernel can be 
//       compiled on its own.

// -----// IR Dump After OutlineDispatchRegionsPass: iree-flow-outline-dispatch-regions ('builtin.module' operation) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  flow.executable private @main_dispatch_0 {
    flow.executable.export public @main_dispatch_0 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      flow.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0(%arg0: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>, %arg1: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>) {
        %cst = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
        %cst_0 = arith.constant 5.000000e-01 : f32
        %cst_1 = arith.constant 0.000000e+00 : f32
        %0 = iree_tensor_ext.dispatch.tensor.load %arg0, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
        %1 = tensor.empty() : tensor<1x2xf32>
        %2 = linalg.fill ins(%cst_1 : f32) outs(%1 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %3 = linalg.matmul ins(%0, %cst : tensor<1x4xf32>, tensor<4x2xf32>) outs(%2 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %4 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%3 : tensor<1x2xf32>) outs(%1 : tensor<1x2xf32>) {
        ^bb0(%in: f32, %out: f32):
          %5 = arith.addf %in, %cst_0 : f32
          %6 = arith.maximumf %5, %cst_1 : f32
          linalg.yield %6 : f32
        } -> tensor<1x2xf32>
        iree_tensor_ext.dispatch.tensor.store %4, %arg1, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
    %1 = flow.dispatch @main_dispatch_0::@main_dispatch_0(%0) : (tensor<1x4xf32>) -> tensor<1x2xf32>
    %2 = hal.tensor.export %1 "output0" : tensor<1x2xf32> -> !hal.buffer_view
    util.return %2 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: move the kernel out of the main function.
//
// CONCEPT:
//   A program has two kinds of code: host code (decides what to run) and device code (does the math).
//   Until now they were mixed in one function. Outlining separates them:
//   the kernel becomes an executable, and the host keeps only a launch by name.
//
// BEFORE:
//   util.func @main {
//     %r = flow.dispatch.workgroups(%in) { matmul, add, relu }    // kernel is inside @main
//   }
//
// AFTER:
//   flow.executable @main_dispatch_0 {
//     func.func @main_dispatch_0 { matmul, add, relu }            // the kernel (device code)
//   }
//   util.func @main {
//     %r = flow.dispatch @main_dispatch_0(%in)                    // only the launch (host code)
//   }
//
// WHAT CHANGED:
//   1. The kernel body moved out of @main into its own flow.executable.
//   2. @main keeps only a flow.dispatch, which launches the kernel by name.
//
// WHY IT CHANGED:
//   - The kernel runs on the device and @main runs on the host, so they are compiled differently.
//   - Separate functions make this possible.
