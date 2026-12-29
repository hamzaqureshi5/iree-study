#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#map = affine_map<(d0, d1) -> (d1)>
#map1 = affine_map<(d0, d1) -> (d0, d1)>
#map2 = affine_map<(d0, d1) -> (d0)>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.global private @"__iree_flow___sm_node17__model.layer-1.kernel" = dense_resource<__elided__> : tensor<784x128xf32>
  util.global private @"__iree_flow___sm_node18__model.layer-1.bias" = dense_resource<__elided__> : tensor<128xf32>
  util.global private @"__iree_flow___sm_node24__model.layer-2.kernel" = dense_resource<__elided__> : tensor<128x10xf32>
  util.global private @"__iree_flow___sm_node25__model.layer-2.bias" = dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %cst = arith.constant 0.000000e+00 : f32
    %cst_0 = arith.constant 0xFF800000 : f32
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x28x28x1xf32>
    %__iree_flow___sm_node25__model.layer-2.bias = util.global.load @"__iree_flow___sm_node25__model.layer-2.bias" : tensor<10xf32>
    %__iree_flow___sm_node24__model.layer-2.kernel = util.global.load @"__iree_flow___sm_node24__model.layer-2.kernel" : tensor<128x10xf32>
    %__iree_flow___sm_node18__model.layer-1.bias = util.global.load @"__iree_flow___sm_node18__model.layer-1.bias" : tensor<128xf32>
    %__iree_flow___sm_node17__model.layer-1.kernel = util.global.load @"__iree_flow___sm_node17__model.layer-1.kernel" : tensor<784x128xf32>
    %collapsed = tensor.collapse_shape %0 [[0, 1, 2, 3]] : tensor<1x28x28x1xf32> into tensor<784xf32>
    %1 = tensor.empty() : tensor<128xf32>
    %2 = linalg.fill ins(%cst : f32) outs(%1 : tensor<128xf32>) -> tensor<128xf32>
    %3 = linalg.vecmat ins(%collapsed, %__iree_flow___sm_node17__model.layer-1.kernel : tensor<784xf32>, tensor<784x128xf32>) outs(%2 : tensor<128xf32>) -> tensor<128xf32>
    %expanded = tensor.expand_shape %3 [[0, 1]] output_shape [1, 128] : tensor<128xf32> into tensor<1x128xf32>
    %4 = tensor.empty() : tensor<1x128xf32>
    %5 = linalg.generic {indexing_maps = [#map, #map1], iterator_types = ["parallel", "parallel"]} ins(%__iree_flow___sm_node18__model.layer-1.bias : tensor<128xf32>) outs(%4 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x128xf32>
    %6 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded, %5 : tensor<1x128xf32>, tensor<1x128xf32>) outs(%4 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.addf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x128xf32>
    %7 = linalg.generic {indexing_maps = [#map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%6 : tensor<1x128xf32>) outs(%4 : tensor<1x128xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = arith.maximumf %in, %cst : f32
      linalg.yield %25 : f32
    } -> tensor<1x128xf32>
    %collapsed_1 = tensor.collapse_shape %7 [[0, 1]] : tensor<1x128xf32> into tensor<128xf32>
    %8 = tensor.empty() : tensor<10xf32>
    %9 = linalg.fill ins(%cst : f32) outs(%8 : tensor<10xf32>) -> tensor<10xf32>
    %10 = linalg.vecmat ins(%collapsed_1, %__iree_flow___sm_node24__model.layer-2.kernel : tensor<128xf32>, tensor<128x10xf32>) outs(%9 : tensor<10xf32>) -> tensor<10xf32>
    %expanded_2 = tensor.expand_shape %10 [[0, 1]] output_shape [1, 10] : tensor<10xf32> into tensor<1x10xf32>
    %11 = tensor.empty() : tensor<1x10xf32>
    %12 = linalg.generic {indexing_maps = [#map, #map1], iterator_types = ["parallel", "parallel"]} ins(%__iree_flow___sm_node25__model.layer-2.bias : tensor<10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %13 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%expanded_2, %12 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.addf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %14 = tensor.empty() : tensor<1xf32>
    %15 = linalg.fill ins(%cst_0 : f32) outs(%14 : tensor<1xf32>) -> tensor<1xf32>
    %16 = linalg.generic {indexing_maps = [#map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%13 : tensor<1x10xf32>) outs(%15 : tensor<1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = arith.maximumf %out, %in : f32
      linalg.yield %25 : f32
    } -> tensor<1xf32>
    %17 = linalg.generic {indexing_maps = [#map2, #map1], iterator_types = ["parallel", "parallel"]} ins(%16 : tensor<1xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %18 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%13, %17 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.subf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %19 = linalg.generic {indexing_maps = [#map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%18 : tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = math.exp %in : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %20 = linalg.fill ins(%cst : f32) outs(%14 : tensor<1xf32>) -> tensor<1xf32>
    %21 = linalg.generic {indexing_maps = [#map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%19 : tensor<1x10xf32>) outs(%20 : tensor<1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %25 = arith.addf %out, %in : f32
      linalg.yield %25 : f32
    } -> tensor<1xf32>
    %22 = linalg.generic {indexing_maps = [#map2, #map1], iterator_types = ["parallel", "parallel"]} ins(%21 : tensor<1xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x10xf32>
    %23 = linalg.generic {indexing_maps = [#map1, #map1, #map1], iterator_types = ["parallel", "parallel"]} ins(%19, %22 : tensor<1x10xf32>, tensor<1x10xf32>) outs(%11 : tensor<1x10xf32>) {
    ^bb0(%in: f32, %in_3: f32, %out: f32):
      %25 = arith.divf %in, %in_3 : f32
      linalg.yield %25 : f32
    } -> tensor<1x10xf32>
    %24 = hal.tensor.export %23 "output0" : tensor<1x10xf32> -> !hal.buffer_view
    util.return %24 : !hal.buffer_view
  }
}
