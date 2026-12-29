// PASS: ConvertDispatchRegionsToWorkgroups
// WHAT: KEY. Turns flow.dispatch.region into flow.dispatch.workgroups, with explicit readonly 
//       inputs and writeonly outputs. Adds load and store. 
// WHY: A kernel is compiled separately, so it cannot use outside values directly.

// -----// IR Dump After ConvertDispatchRegionsToWorkgroupsPass: iree-dispatch-creation-convert-dispatch-regions-to-workgroups ('util.func' operation: @main) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<64x64xf32>
    %1 = hal.tensor.import %arg1 "input1" : !hal.buffer_view -> tensor<64x64xf32>
    %2 = hal.tensor.import %arg2 "input2" : !hal.buffer_view -> tensor<128x64xf32>
    %3 = flow.dispatch.workgroups(%0, %1) : (tensor<64x64xf32>, tensor<64x64xf32>) -> tensor<64x64xf32> =
        (%arg3: !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>, %arg4: !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>, %arg5: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>) {
      %8 = iree_tensor_ext.dispatch.tensor.load %arg3, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
      %9 = iree_tensor_ext.dispatch.tensor.load %arg4, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
      %10 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %11 = linalg.fill ins(%cst : f32) outs(%10 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %12 = linalg.matmul ins(%8, %9 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%11 : tensor<64x64xf32>) -> tensor<64x64xf32>
      iree_tensor_ext.dispatch.tensor.store %12, %arg5, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
      flow.return
    }
    %4 = flow.dispatch.workgroups(%1, %0) : (tensor<64x64xf32>, tensor<64x64xf32>) -> tensor<64x64xf32> =
        (%arg3: !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>, %arg4: !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>, %arg5: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>) {
      %8 = iree_tensor_ext.dispatch.tensor.load %arg3, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
      %9 = iree_tensor_ext.dispatch.tensor.load %arg4, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
      %10 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %11 = linalg.fill ins(%cst : f32) outs(%10 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %12 = linalg.matmul ins(%8, %9 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%11 : tensor<64x64xf32>) -> tensor<64x64xf32>
      iree_tensor_ext.dispatch.tensor.store %12, %arg5, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
      flow.return
    }
    %5 = flow.dispatch.workgroups(%3, %4) : (tensor<64x64xf32>, tensor<64x64xf32>) -> tensor<64x64xf32> =
        (%arg3: !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>, %arg4: !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>, %arg5: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>) {
      %8 = iree_tensor_ext.dispatch.tensor.load %arg3, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
      %9 = iree_tensor_ext.dispatch.tensor.load %arg4, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
      %10 = tensor.empty() : tensor<64x64xf32>
      %cst = arith.constant 0.000000e+00 : f32
      %11 = linalg.fill ins(%cst : f32) outs(%10 : tensor<64x64xf32>) -> tensor<64x64xf32>
      %12 = linalg.matmul ins(%8, %9 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%11 : tensor<64x64xf32>) -> tensor<64x64xf32>
      iree_tensor_ext.dispatch.tensor.store %12, %arg5, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
      flow.return
    }
    %inserted_slice = tensor.insert_slice %3 into %2[32, 0] [64, 64] [1, 1] : tensor<64x64xf32> into tensor<128x64xf32>
    %6 = hal.tensor.export %5 "output0" : tensor<64x64xf32> -> !hal.buffer_view
    %7 = hal.tensor.export %inserted_slice "output1" : tensor<128x64xf32> -> !hal.buffer_view
    util.return %6, %7 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (parallel) =====
// IN SHORT: give the kernel clear inputs and outputs.
//
// CONCEPT:
//   A region can still see values around it. A real kernel cannot, because it runs on another device.
//   So the kernel must be isolated: everything it uses comes in as an argument.
//   A workgroup is one part of the kernel's work. Many workgroups can run at the same time.
//
// BEFORE:
//   %r = flow.dispatch.region {
//     %m = linalg.matmul ins(%a, %b)                    // uses outside values directly
//     flow.return %m
//   }
//
// AFTER:
//   %r = flow.dispatch.workgroups(%a, %b) = (%arg0: readonly, %arg1: readonly, %arg2: writeonly) {
//     %x = iree_tensor_ext.dispatch.tensor.load %arg0   // read the inputs
//     %y = iree_tensor_ext.dispatch.tensor.load %arg1
//     %m = linalg.matmul ins(%x, %y)
//     iree_tensor_ext.dispatch.tensor.store %m, %arg2   // write the output
//     flow.return
//   }
//
// WHAT CHANGED:
//   1. %a and %b are now listed as inputs of the kernel.
//   2. Inputs are readonly and the output is writeonly.
//   3. The kernel loads its inputs, computes, and stores the result. It uses nothing from outside.
//
// WHY IT CHANGED:
//   - The kernel will be compiled separately and run on the device.
//   - It cannot see values in the host function, so everything must come in through its arguments.
