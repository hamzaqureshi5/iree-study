// PASS: ConvertDispatchRegionsToWorkgroups
// WHAT: KEY. Turns flow.dispatch.region into flow.dispatch.workgroups, with explicit readonly 
//       inputs and writeonly outputs. Adds load and store. 
// WHY: A kernel is compiled separately, so it cannot use outside values directly.

// -----// IR Dump After ConvertDispatchRegionsToWorkgroupsPass: iree-dispatch-creation-convert-dispatch-regions-to-workgroups ('util.func' operation: @predict) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#map = affine_map<(d0) -> (d0)>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant dense_resource<__elided__> : tensor<128x10xf32>
    %cst_0 = arith.constant dense_resource<__elided__> : tensor<128xf32>
    %cst_1 = arith.constant dense_resource<__elided__> : tensor<784x128xf32>
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x28x28x1xf32>
    %collapsed = tensor.collapse_shape %0 [[0, 1, 2, 3]] : tensor<1x28x28x1xf32> into tensor<784xf32>
    %1 = flow.dispatch.workgroups(%collapsed, %cst_1, %cst_0) : (tensor<784xf32>, tensor<784x128xf32>, tensor<128xf32>) -> tensor<128xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>>, %arg3: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>, %arg4: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>) {
      %5 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0], sizes = [784], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>> -> tensor<784xf32>
      %6 = iree_tensor_ext.dispatch.tensor.load %arg2, offsets = [0, 0], sizes = [784, 128], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>> -> tensor<784x128xf32>
      %7 = iree_tensor_ext.dispatch.tensor.load %arg3, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
      %8 = tensor.empty() : tensor<128xf32>
      %cst_2 = arith.constant 0.000000e+00 : f32
      %9 = linalg.fill ins(%cst_2 : f32) outs(%8 : tensor<128xf32>) -> tensor<128xf32>
      %10 = linalg.vecmat ins(%5, %6 : tensor<784xf32>, tensor<784x128xf32>) outs(%9 : tensor<128xf32>) -> tensor<128xf32>
      %11 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%10, %7 : tensor<128xf32>, tensor<128xf32>) outs(%8 : tensor<128xf32>) {
      ^bb0(%in: f32, %in_3: f32, %out: f32):
        %12 = arith.addf %in, %in_3 : f32
        %13 = arith.maximumf %12, %cst_2 : f32
        linalg.yield %13 : f32
      } -> tensor<128xf32>
      iree_tensor_ext.dispatch.tensor.store %11, %arg4, offsets = [0], sizes = [128], strides = [1] : tensor<128xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
      flow.return
    }
    %2 = flow.dispatch.workgroups(%1, %cst) : (tensor<128xf32>, tensor<128x10xf32>) -> tensor<10xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>>, %arg3: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>) {
      %5 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
      %6 = iree_tensor_ext.dispatch.tensor.load %arg2, offsets = [0, 0], sizes = [128, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>> -> tensor<128x10xf32>
      %7 = tensor.empty() : tensor<10xf32>
      %cst_2 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
      %cst_3 = arith.constant 0.000000e+00 : f32
      %8 = linalg.fill ins(%cst_3 : f32) outs(%7 : tensor<10xf32>) -> tensor<10xf32>
      %9 = linalg.vecmat ins(%5, %6 : tensor<128xf32>, tensor<128x10xf32>) outs(%8 : tensor<10xf32>) -> tensor<10xf32>
      %10 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%9, %cst_2 : tensor<10xf32>, tensor<10xf32>) outs(%7 : tensor<10xf32>) {
      ^bb0(%in: f32, %in_4: f32, %out: f32):
        %11 = arith.addf %in, %in_4 : f32
        linalg.yield %11 : f32
      } -> tensor<10xf32>
      iree_tensor_ext.dispatch.tensor.store %10, %arg3, offsets = [0], sizes = [10], strides = [1] : tensor<10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
      flow.return
    }
    %expanded = tensor.expand_shape %2 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %3 = flow.dispatch.workgroups(%expanded) : (tensor<1x10xf32>) -> tensor<1x10xf32> =
        (%arg1: !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>>, %arg2: !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>) {
      %5 = iree_tensor_ext.dispatch.tensor.load %arg1, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>> -> tensor<1x10xf32>
      %6 = tensor.empty() : tensor<1x10xf32>
      %7 = linalg.softmax dimension(1) ins(%5 : tensor<1x10xf32>) outs(%6 : tensor<1x10xf32>) -> tensor<1x10xf32>
      iree_tensor_ext.dispatch.tensor.store %7, %arg2, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : tensor<1x10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
      flow.return
    }
    %4 = hal.tensor.export %3 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %4 : !hal.buffer_view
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
