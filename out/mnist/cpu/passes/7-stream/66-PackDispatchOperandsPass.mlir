// PASS: PackDispatchOperands
// WHAT: Converts the numbers passed to a kernel into i32 values. A 64-bit number becomes two i32 
//       values. 
// WHY: The device interface accepts only i32 for these numbers.

// -----// IR Dump After PackDispatchOperandsPass: iree-stream-pack-dispatch-operands ('builtin.module' operation) //----- //
#composite_of_407040b = #util.composite<407040xi8, [
    dense_resource<__elided__> : tensor<128x10xf32>,
    dense_resource<__elided__> : tensor<128xf32>,
    dense_resource<__elided__> : tensor<784x128xf32>,
]>
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#map = affine_map<(d0) -> (d0)>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_local
  util.global private @__constant_tensor_128x10xf32 : !stream.resource<constant>
  util.initializer {
    %c0 = arith.constant 0 : index
    %c0_i64 = arith.constant 0 : i64
    %0 = stream.timepoint.immediate => !stream.timepoint
    %buffer_cst = util.buffer.constant <alignment = 64> : !util.buffer = #composite_of_407040b
    %c407040 = arith.constant 407040 : index
    %did_map, %result = stream.resource.try_map on(#hal.device.affinity<@__device_0>) %buffer_cst[%c0] : !util.buffer -> i1, !stream.resource<constant>{%c407040}
    cf.cond_br %did_map, ^bb2(%0, %result : !stream.timepoint, !stream.resource<constant>), ^bb1
  ^bb1:  // pred: ^bb0
    %1 = stream.resource.alloc uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<constant>{%c407040}
    %file = stream.file.constant on(#hal.device.affinity<@__device_0>) %buffer_cst[%c0 for %c407040] : !util.buffer{%c407040} -> !stream.file
    %2 = stream.file.read on(#hal.device.affinity<@__device_0>) await(%0) => %file[%c0_i64], %1[%c0], %c407040 : !stream.file -> !stream.resource<constant>{%c407040} => !stream.timepoint
    cf.br ^bb2(%2, %1 : !stream.timepoint, !stream.resource<constant>)
  ^bb2(%3: !stream.timepoint, %4: !stream.resource<constant>):  // 2 preds: ^bb0, ^bb1
    %5 = stream.timepoint.await sync %3 => %4 : !stream.resource<constant>{%c407040}
    util.global.store %5, @__constant_tensor_128x10xf32 : !stream.resource<constant>
    util.return
  }
  stream.executable private @predict_dispatch_0 {
    stream.executable.export public @predict_dispatch_0_vecmat_128x784_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_0_vecmat_128x784_f32(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: !stream.binding {stream.alignment = 64 : index}, %arg3: i32, %arg4: i32, %arg5: i32, %arg6: i32, %arg7: i32, %arg8: i32, %arg9: i32, %arg10: i32) {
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
        %9 = arith.index_castui %8 {stream.alignment = 512 : index, stream.values = [5632 : index]} : i64 to index
        %c32_i64_1 = arith.constant 32 : i64
        %10 = arith.extui %arg8 : i32 to i64
        %11 = arith.shli %10, %c32_i64_1 : i64
        %12 = arith.extui %arg7 : i32 to i64
        %13 = arith.ori %12, %11 : i64
        %14 = arith.index_castui %13 {stream.alignment = 1024 : index, stream.values = [5120 : index]} : i64 to index
        %c32_i64_2 = arith.constant 32 : i64
        %15 = arith.extui %arg10 : i32 to i64
        %16 = arith.shli %15, %c32_i64_2 : i64
        %17 = arith.extui %arg9 : i32 to i64
        %18 = arith.ori %17, %16 : i64
        %19 = arith.index_castui %18 {stream.values = [0 : index]} : i64 to index
        %20:4 = util.assume.int 
            %4<umin = 0, umax = 0>, 
            %9<umin = 5632, umax = 5632, udiv = 5632>, 
            %14<umin = 5120, umax = 5120, udiv = 5120>, 
            %19<umin = 0, umax = 0>
          : index, index, index, index
        %cst = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %21 = stream.binding.subspan %arg0[%20#0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>>
        %22 = stream.binding.subspan %arg1[%20#1] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>>
        %23 = stream.binding.subspan %arg1[%20#2] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>
        %24 = stream.binding.subspan %arg2[%20#3] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
        %25 = iree_tensor_ext.dispatch.tensor.load %21, offsets = [0], sizes = [784], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>> -> tensor<784xf32>
        %26 = iree_tensor_ext.dispatch.tensor.load %22, offsets = [0, 0], sizes = [784, 128], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>> -> tensor<784x128xf32>
        %27 = iree_tensor_ext.dispatch.tensor.load %23, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %28 = tensor.empty() : tensor<128xf32>
        %29 = linalg.fill ins(%cst : f32) outs(%28 : tensor<128xf32>) -> tensor<128xf32>
        %30 = linalg.vecmat ins(%25, %26 : tensor<784xf32>, tensor<784x128xf32>) outs(%29 : tensor<128xf32>) -> tensor<128xf32>
        %31 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%30, %27 : tensor<128xf32>, tensor<128xf32>) outs(%28 : tensor<128xf32>) {
        ^bb0(%in: f32, %in_3: f32, %out: f32):
          %32 = arith.addf %in, %in_3 : f32
          %33 = arith.maximumf %32, %cst : f32
          linalg.yield %33 : f32
        } -> tensor<128xf32>
        iree_tensor_ext.dispatch.tensor.store %31, %24, offsets = [0], sizes = [128], strides = [1] : tensor<128xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
        return
      }
    }
  }
  stream.executable private @predict_dispatch_1 {
    stream.executable.export public @predict_dispatch_1_vecmat_10x128_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_1_vecmat_10x128_f32(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: !stream.binding {stream.alignment = 64 : index}, %arg3: i32, %arg4: i32, %arg5: i32, %arg6: i32, %arg7: i32, %arg8: i32) {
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
        %9 = arith.index_castui %8 {stream.values = [0 : index]} : i64 to index
        %c32_i64_1 = arith.constant 32 : i64
        %10 = arith.extui %arg8 : i32 to i64
        %11 = arith.shli %10, %c32_i64_1 : i64
        %12 = arith.extui %arg7 : i32 to i64
        %13 = arith.ori %12, %11 : i64
        %14 = arith.index_castui %13 {stream.alignment = 512 : index, stream.values = [512 : index]} : i64 to index
        %15:3 = util.assume.int 
            %4<umin = 0, umax = 0>, 
            %9<umin = 0, umax = 0>, 
            %14<umin = 512, umax = 512, udiv = 512>
          : index, index, index
        %cst = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
        %cst_2 = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %16 = stream.binding.subspan %arg0[%15#0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>
        %17 = stream.binding.subspan %arg1[%15#1] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>>
        %18 = stream.binding.subspan %arg2[%15#2] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
        %19 = iree_tensor_ext.dispatch.tensor.load %16, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %20 = iree_tensor_ext.dispatch.tensor.load %17, offsets = [0, 0], sizes = [128, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>> -> tensor<128x10xf32>
        %21 = tensor.empty() : tensor<10xf32>
        %22 = linalg.fill ins(%cst_2 : f32) outs(%21 : tensor<10xf32>) -> tensor<10xf32>
        %23 = linalg.vecmat ins(%19, %20 : tensor<128xf32>, tensor<128x10xf32>) outs(%22 : tensor<10xf32>) -> tensor<10xf32>
        %24 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%23, %cst : tensor<10xf32>, tensor<10xf32>) outs(%21 : tensor<10xf32>) {
        ^bb0(%in: f32, %in_3: f32, %out: f32):
          %25 = arith.addf %in, %in_3 : f32
          linalg.yield %25 : f32
        } -> tensor<10xf32>
        iree_tensor_ext.dispatch.tensor.store %24, %18, offsets = [0], sizes = [10], strides = [1] : tensor<10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
        return
      }
    }
  }
  stream.executable private @predict_dispatch_2 {
    stream.executable.export public @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: i32, %arg3: i32, %arg4: i32, %arg5: i32) {
        %c32_i64 = arith.constant 32 : i64
        %0 = arith.extui %arg3 : i32 to i64
        %1 = arith.shli %0, %c32_i64 : i64
        %2 = arith.extui %arg2 : i32 to i64
        %3 = arith.ori %2, %1 : i64
        %4 = arith.index_castui %3 {stream.alignment = 512 : index, stream.values = [512 : index]} : i64 to index
        %c32_i64_0 = arith.constant 32 : i64
        %5 = arith.extui %arg5 : i32 to i64
        %6 = arith.shli %5, %c32_i64_0 : i64
        %7 = arith.extui %arg4 : i32 to i64
        %8 = arith.ori %7, %6 : i64
        %9 = arith.index_castui %8 {stream.values = [0 : index]} : i64 to index
        %10:2 = util.assume.int 
            %4<umin = 512, umax = 512, udiv = 512>, 
            %9<umin = 0, umax = 0>
          : index, index
        %c0 = arith.constant 0 : index
        %11 = stream.binding.subspan %arg0[%10#0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>>
        %12 = stream.binding.subspan %arg1[%10#1] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        %13 = iree_tensor_ext.dispatch.tensor.load %11, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>> -> tensor<1x10xf32>
        %14 = tensor.empty() : tensor<1x10xf32>
        %15 = linalg.softmax dimension(1) ins(%13 : tensor<1x10xf32>) outs(%14 : tensor<1x10xf32>) -> tensor<1x10xf32>
        iree_tensor_ext.dispatch.tensor.store %15, %12, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : tensor<1x10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        return
      }
    }
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %c40 = arith.constant 40 : index
    %c0 = arith.constant 0 : index
    %c512 = arith.constant 512 : index
    %c3136 = arith.constant 3136 : index
    %c28 = arith.constant 28 : index
    %c1 = arith.constant 1 : index
    %c5120 = arith.constant 5120 : index
    %c401408 = arith.constant 401408 : index
    %c576 = arith.constant 576 : index
    %c407040 = arith.constant 407040 : index
    %c5632 = arith.constant 5632 : index
    %__constant_tensor_128x10xf32 = util.global.load immutable @__constant_tensor_128x10xf32 : !stream.resource<constant>
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c28, %c28, %c1]) type(%element_type_f32) encoding(%dense_row_major)
    %0 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x28x28x1xf32> in !stream.resource<external>{%c3136}
    %result, %result_timepoint = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<external>{%c40} => !stream.timepoint
    %result_0, %result_timepoint_1 = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<transient>{%c576} => !stream.timepoint
    %1 = stream.timepoint.join max(%result_timepoint, %result_timepoint_1) => !stream.timepoint
    %c0_2 = arith.constant 0 : index
    %c0_i64 = arith.constant 0 : i64
    %c0_i32 = arith.constant 0 : i32
    %c32_i64 = arith.constant 32 : i64
    %c0_i32_3 = arith.constant 0 : i32
    %c5632_i64 = arith.constant 5632 : i64
    %c5632_i32 = arith.constant 5632 : i32
    %c32_i64_4 = arith.constant 32 : i64
    %c0_i64_5 = arith.constant 0 : i64
    %c0_i32_6 = arith.constant 0 : i32
    %c5120_i64 = arith.constant 5120 : i64
    %c5120_i32 = arith.constant 5120 : i32
    %c32_i64_7 = arith.constant 32 : i64
    %c0_i64_8 = arith.constant 0 : i64
    %c0_i32_9 = arith.constant 0 : i32
    %c0_i64_10 = arith.constant 0 : i64
    %c0_i32_11 = arith.constant 0 : i32
    %c32_i64_12 = arith.constant 32 : i64
    %c0_i32_13 = arith.constant 0 : i32
    %c0_i64_14 = arith.constant 0 : i64
    %c0_i32_15 = arith.constant 0 : i32
    %c32_i64_16 = arith.constant 32 : i64
    %c0_i32_17 = arith.constant 0 : i32
    %c0_i64_18 = arith.constant 0 : i64
    %c0_i32_19 = arith.constant 0 : i32
    %c32_i64_20 = arith.constant 32 : i64
    %c0_i32_21 = arith.constant 0 : i32
    %c512_i64 = arith.constant 512 : i64
    %c512_i32 = arith.constant 512 : i32
    %c32_i64_22 = arith.constant 32 : i64
    %c0_i64_23 = arith.constant 0 : i64
    %c0_i32_24 = arith.constant 0 : i32
    %c512_i64_25 = arith.constant 512 : i64
    %c512_i32_26 = arith.constant 512 : i32
    %c32_i64_27 = arith.constant 32 : i64
    %c0_i64_28 = arith.constant 0 : i64
    %c0_i32_29 = arith.constant 0 : i32
    %c0_i64_30 = arith.constant 0 : i64
    %c0_i32_31 = arith.constant 0 : i32
    %c32_i64_32 = arith.constant 32 : i64
    %c0_i32_33 = arith.constant 0 : i32
    %2 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%1) => with(%0 as %arg1: !stream.resource<external>{%c3136}, %__constant_tensor_128x10xf32 as %arg2: !stream.resource<constant>{%c407040}, %result as %arg3: !stream.resource<external>{%c40}, %result_0 as %arg4: !stream.resource<transient>{%c576}) {
      stream.cmd.dispatch @predict_dispatch_0::@predict_dispatch_0_vecmat_128x784_f32(%c0_i32, %c0_i32_3, %c5632_i32, %c0_i32_6, %c5120_i32, %c0_i32_9, %c0_i32_11, %c0_i32_13 : i32, i32, i32, i32, i32, i32, i32, i32) {
        ro %arg1[%c0_2 for %c3136] : !stream.resource<external>{%c3136},
        ro %arg2[%c0_2 for %c407040] : !stream.resource<constant>{%c407040},
        wo %arg4[%c0_2 for %c576] : !stream.resource<transient>{%c576}
      }
      stream.cmd.dispatch @predict_dispatch_1::@predict_dispatch_1_vecmat_10x128_f32(%c0_i32_15, %c0_i32_17, %c0_i32_19, %c0_i32_21, %c512_i32, %c0_i32_24 : i32, i32, i32, i32, i32, i32) {
        ro %arg4[%c0_2 for %c576] : !stream.resource<transient>{%c576},
        ro %arg2[%c0_2 for %c407040] : !stream.resource<constant>{%c407040},
        wo %arg4[%c0_2 for %c576] : !stream.resource<transient>{%c576}
      }
      stream.cmd.dispatch @predict_dispatch_2::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%c512_i32_26, %c0_i32_29, %c0_i32_31, %c0_i32_33 : i32, i32, i32, i32) {
        ro %arg4[%c0_2 for %c576] : !stream.resource<transient>{%c576},
        wo %arg3[%c0_2 for %c40] : !stream.resource<external>{%c40}
      }
    } => !stream.timepoint
    %3 = stream.resource.dealloca on(#hal.device.affinity<@__device_0>) await(%2) => %result_0 : !stream.resource<transient>{%c576} => !stream.timepoint
    %4 = stream.timepoint.await %3 => %result : !stream.resource<external>{%c40}
    %5 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %4 : tensor<1x10xf32> in !stream.resource<external>{%c40} -> !hal.buffer_view
    util.return %5 : !hal.buffer_view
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
