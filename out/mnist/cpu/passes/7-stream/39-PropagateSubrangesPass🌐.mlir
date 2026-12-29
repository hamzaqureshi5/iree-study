// PASS: PropagateSubranges
// WHAT: Passes the whole buffer plus an offset and length, instead of a piece of the buffer. 
// WHY: The compiler can then see that several values live in the same buffer. A later pass uses 
//       this.

// -----// IR Dump After PropagateSubrangesPass: iree-util-propagate-subranges ('builtin.module' operation) //----- //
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
  util.global private mutable @__constant_tensor_128x10xf32__timepoint = #stream.timepoint<immediate> : !stream.timepoint
  util.global private @__constant_tensor_128x10xf32 : !stream.resource<constant>
  util.global private mutable @__constant_tensor_128x10xf32__storage_size : index
  util.global private mutable @__constant_tensor_128x10xf32__offset : index
  util.global private mutable @__constant_tensor_128x10xf32__length : index
  util.global private @__constant_tensor_128xf32 : !stream.resource<constant>
  util.global private mutable @__constant_tensor_128xf32__storage_size : index
  util.global private mutable @__constant_tensor_128xf32__offset : index
  util.global private mutable @__constant_tensor_128xf32__length : index
  util.global private @__constant_tensor_784x128xf32 : !stream.resource<constant>
  util.global private mutable @__constant_tensor_784x128xf32__storage_size : index
  util.global private mutable @__constant_tensor_784x128xf32__offset : index
  util.global private mutable @__constant_tensor_784x128xf32__length : index
  util.initializer {
    %c0 = arith.constant 0 : index
    %c5632 = arith.constant 5632 : index
    %c0_i64 = arith.constant 0 : i64
    %0 = stream.timepoint.immediate => !stream.timepoint
    %c401408 = arith.constant 401408 : index
    %c512 = arith.constant 512 : index
    %c5120 = arith.constant 5120 : index
    %buffer_cst = util.buffer.constant <alignment = 64> : !util.buffer = #composite_of_407040b
    %c407040 = arith.constant 407040 : index
    %c0_0 = arith.constant 0 : index
    %did_map, %result = stream.resource.try_map on(#hal.device.affinity<@__device_0>) %buffer_cst[%c0_0] : !util.buffer -> i1, !stream.resource<constant>{%c407040}
    %1:5 = scf.if %did_map -> (!stream.timepoint, !stream.resource<constant>, index, index, index) {
      scf.yield %0, %result, %c407040, %c0, %c407040 : !stream.timepoint, !stream.resource<constant>, index, index, index
    } else {
      %7 = stream.resource.alloc uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<constant>{%c407040}
      %file = stream.file.constant on(#hal.device.affinity<@__device_0>) %buffer_cst[%c0_0 for %c407040] : !util.buffer{%c407040} -> !stream.file
      %8 = stream.file.read on(#hal.device.affinity<@__device_0>) await(%0) => %file[%c0_i64], %7[%c0_0], %c407040 : !stream.file -> !stream.resource<constant>{%c407040} => !stream.timepoint
      scf.yield %8, %7, %c407040, %c0, %c407040 : !stream.timepoint, !stream.resource<constant>, index, index, index
    }
    %2 = stream.resource.subview %1#1[%1#3] : !stream.resource<constant>{%1#2} -> !stream.resource<constant>{%1#4}
    %3 = stream.timepoint.await sync %1#0 => %2 : !stream.resource<constant>{%c407040}
    %4 = stream.resource.subview %3[%c0_0] : !stream.resource<constant>{%c407040} -> !stream.resource<constant>{%c5120}
    %5 = stream.resource.subview %3[%c5120] : !stream.resource<constant>{%c407040} -> !stream.resource<constant>{%c512}
    %6 = stream.resource.subview %3[%c5632] : !stream.resource<constant>{%c407040} -> !stream.resource<constant>{%c401408}
    util.global.store %3, @__constant_tensor_128x10xf32 : !stream.resource<constant>
    util.global.store %c407040, @__constant_tensor_128x10xf32__storage_size : index
    util.global.store %c0_0, @__constant_tensor_128x10xf32__offset : index
    util.global.store %c5120, @__constant_tensor_128x10xf32__length : index
    util.global.store %0, @__constant_tensor_128x10xf32__timepoint : !stream.timepoint
    util.global.store %3, @__constant_tensor_128xf32 : !stream.resource<constant>
    util.global.store %c407040, @__constant_tensor_128xf32__storage_size : index
    util.global.store %c5120, @__constant_tensor_128xf32__offset : index
    util.global.store %c512, @__constant_tensor_128xf32__length : index
    util.global.store %3, @__constant_tensor_784x128xf32 : !stream.resource<constant>
    util.global.store %c407040, @__constant_tensor_784x128xf32__storage_size : index
    util.global.store %c5632, @__constant_tensor_784x128xf32__offset : index
    util.global.store %c401408, @__constant_tensor_784x128xf32__length : index
    util.return
  }
  stream.executable private @predict_dispatch_0 {
    stream.executable.export public @predict_dispatch_0_vecmat_128x784_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_0_vecmat_128x784_f32(%arg0: !stream.binding, %arg1: !stream.binding, %arg2: !stream.binding, %arg3: !stream.binding) {
        %cst = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>>
        %2 = stream.binding.subspan %arg2[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>
        %3 = stream.binding.subspan %arg3[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
        %4 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0], sizes = [784], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>> -> tensor<784xf32>
        %5 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [784, 128], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>> -> tensor<784x128xf32>
        %6 = iree_tensor_ext.dispatch.tensor.load %2, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %7 = tensor.empty() : tensor<128xf32>
        %8 = linalg.fill ins(%cst : f32) outs(%7 : tensor<128xf32>) -> tensor<128xf32>
        %9 = linalg.vecmat ins(%4, %5 : tensor<784xf32>, tensor<784x128xf32>) outs(%8 : tensor<128xf32>) -> tensor<128xf32>
        %10 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%9, %6 : tensor<128xf32>, tensor<128xf32>) outs(%7 : tensor<128xf32>) {
        ^bb0(%in: f32, %in_0: f32, %out: f32):
          %11 = arith.addf %in, %in_0 : f32
          %12 = arith.maximumf %11, %cst : f32
          linalg.yield %12 : f32
        } -> tensor<128xf32>
        iree_tensor_ext.dispatch.tensor.store %10, %3, offsets = [0], sizes = [128], strides = [1] : tensor<128xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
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
      func.func @predict_dispatch_1_vecmat_10x128_f32(%arg0: !stream.binding, %arg1: !stream.binding, %arg2: !stream.binding) {
        %cst = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
        %cst_0 = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>>
        %2 = stream.binding.subspan %arg2[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
        %3 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %4 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [128, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>> -> tensor<128x10xf32>
        %5 = tensor.empty() : tensor<10xf32>
        %6 = linalg.fill ins(%cst_0 : f32) outs(%5 : tensor<10xf32>) -> tensor<10xf32>
        %7 = linalg.vecmat ins(%3, %4 : tensor<128xf32>, tensor<128x10xf32>) outs(%6 : tensor<10xf32>) -> tensor<10xf32>
        %8 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%7, %cst : tensor<10xf32>, tensor<10xf32>) outs(%5 : tensor<10xf32>) {
        ^bb0(%in: f32, %in_1: f32, %out: f32):
          %9 = arith.addf %in, %in_1 : f32
          linalg.yield %9 : f32
        } -> tensor<10xf32>
        iree_tensor_ext.dispatch.tensor.store %8, %2, offsets = [0], sizes = [10], strides = [1] : tensor<10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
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
      func.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%arg0: !stream.binding, %arg1: !stream.binding) {
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        %2 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>> -> tensor<1x10xf32>
        %3 = tensor.empty() : tensor<1x10xf32>
        %4 = linalg.softmax dimension(1) ins(%2 : tensor<1x10xf32>) outs(%3 : tensor<1x10xf32>) -> tensor<1x10xf32>
        iree_tensor_ext.dispatch.tensor.store %4, %1, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : tensor<1x10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        return
      }
    }
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %c576 = arith.constant 576 : index
    %c401408 = arith.constant 401408 : index
    %c5120 = arith.constant 5120 : index
    %c1 = arith.constant 1 : index
    %c28 = arith.constant 28 : index
    %c3136 = arith.constant 3136 : index
    %c512 = arith.constant 512 : index
    %c0 = arith.constant 0 : index
    %c40 = arith.constant 40 : index
    %__constant_tensor_128x10xf32__timepoint = util.global.load @__constant_tensor_128x10xf32__timepoint : !stream.timepoint
    %__constant_tensor_128x10xf32__timepoint_0 = util.global.load @__constant_tensor_128x10xf32__timepoint : !stream.timepoint
    %__constant_tensor_128x10xf32__timepoint_1 = util.global.load @__constant_tensor_128x10xf32__timepoint : !stream.timepoint
    %__constant_tensor_128x10xf32 = util.global.load immutable @__constant_tensor_128x10xf32 : !stream.resource<constant>
    %__constant_tensor_128x10xf32__storage_size = util.global.load @__constant_tensor_128x10xf32__storage_size : index
    %__constant_tensor_128x10xf32__offset = util.global.load @__constant_tensor_128x10xf32__offset : index
    %__constant_tensor_128x10xf32__length = util.global.load @__constant_tensor_128x10xf32__length : index
    %0 = stream.resource.subview %__constant_tensor_128x10xf32[%__constant_tensor_128x10xf32__offset] : !stream.resource<constant>{%__constant_tensor_128x10xf32__storage_size} -> !stream.resource<constant>{%__constant_tensor_128x10xf32__length}
    %__constant_tensor_128xf32 = util.global.load immutable @__constant_tensor_128xf32 : !stream.resource<constant>
    %__constant_tensor_128xf32__storage_size = util.global.load @__constant_tensor_128xf32__storage_size : index
    %__constant_tensor_128xf32__offset = util.global.load @__constant_tensor_128xf32__offset : index
    %__constant_tensor_128xf32__length = util.global.load @__constant_tensor_128xf32__length : index
    %1 = stream.resource.subview %__constant_tensor_128xf32[%__constant_tensor_128xf32__offset] : !stream.resource<constant>{%__constant_tensor_128xf32__storage_size} -> !stream.resource<constant>{%__constant_tensor_128xf32__length}
    %__constant_tensor_784x128xf32 = util.global.load immutable @__constant_tensor_784x128xf32 : !stream.resource<constant>
    %__constant_tensor_784x128xf32__storage_size = util.global.load @__constant_tensor_784x128xf32__storage_size : index
    %__constant_tensor_784x128xf32__offset = util.global.load @__constant_tensor_784x128xf32__offset : index
    %__constant_tensor_784x128xf32__length = util.global.load @__constant_tensor_784x128xf32__length : index
    %2 = stream.resource.subview %__constant_tensor_784x128xf32[%__constant_tensor_784x128xf32__offset] : !stream.resource<constant>{%__constant_tensor_784x128xf32__storage_size} -> !stream.resource<constant>{%__constant_tensor_784x128xf32__length}
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c28, %c28, %c1]) type(%element_type_f32) encoding(%dense_row_major)
    %3 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x28x28x1xf32> in !stream.resource<external>{%c3136}
    %4 = stream.timepoint.join max(%__constant_tensor_128x10xf32__timepoint, %__constant_tensor_128x10xf32__timepoint_0, %__constant_tensor_128x10xf32__timepoint_1) => !stream.timepoint
    %result, %result_timepoint = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) await(%4) => !stream.resource<external>{%c40} => !stream.timepoint
    %result_2, %result_timepoint_3 = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) await(%4) => !stream.resource<transient>{%c576} => !stream.timepoint
    %5 = stream.timepoint.join max(%__constant_tensor_128x10xf32__timepoint, %__constant_tensor_128x10xf32__timepoint_0, %__constant_tensor_128x10xf32__timepoint_1, %result_timepoint, %result_timepoint_3) => !stream.timepoint
    %6 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%5) => with(%3 as %arg1: !stream.resource<external>{%c3136}, %2 as %arg2: !stream.resource<constant>{%c401408}, %1 as %arg3: !stream.resource<constant>{%c512}, %0 as %arg4: !stream.resource<constant>{%c5120}, %result as %arg5: !stream.resource<external>{%c40}, %result_2 as %arg6: !stream.resource<transient>{%c576}) {
      stream.cmd.dispatch @predict_dispatch_0::@predict_dispatch_0_vecmat_128x784_f32 {
        ro %arg1[%c0 for %c3136] : !stream.resource<external>{%c3136},
        ro %arg2[%c0 for %c401408] : !stream.resource<constant>{%c401408},
        ro %arg3[%c0 for %c512] : !stream.resource<constant>{%c512},
        wo %arg6[%c0 for %c512] : !stream.resource<transient>{%c576}
      }
      stream.cmd.dispatch @predict_dispatch_1::@predict_dispatch_1_vecmat_10x128_f32 {
        ro %arg6[%c0 for %c512] : !stream.resource<transient>{%c576},
        ro %arg4[%c0 for %c5120] : !stream.resource<constant>{%c5120},
        wo %arg6[%c512 for %c40] : !stream.resource<transient>{%c576}
      }
      stream.cmd.dispatch @predict_dispatch_2::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store {
        ro %arg6[%c512 for %c40] : !stream.resource<transient>{%c576},
        wo %arg5[%c0 for %c40] : !stream.resource<external>{%c40}
      }
    } => !stream.timepoint
    %7 = stream.resource.dealloca on(#hal.device.affinity<@__device_0>) await(%6) => %result_2 : !stream.resource<transient>{%c576} => !stream.timepoint
    %8 = stream.timepoint.join max(%7, %6) => !stream.timepoint
    %9 = stream.timepoint.await %8 => %result : !stream.resource<external>{%c40}
    %10 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %9 : tensor<1x10xf32> in !stream.resource<external>{%c40} -> !hal.buffer_view
    util.return %10 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (mnist) =====
// IN SHORT: pass the whole buffer plus a position, not a piece of it.
//
// CONCEPT:
//   A subrange is a part of a buffer: the buffer, a start offset and a length.
//   If only the part is passed around, nobody sees which buffer it came from.
//   Passing all three keeps this information for later passes.
//
// BEFORE:
//   %w     = util.global.load @weights                           // already a piece of the buffer
//
// AFTER:
//   %all   = util.global.load @weights                           // the whole buffer
//   %start = util.global.load @weights__offset                   // where the piece starts
//   %len   = util.global.load @weights__length                   // how long it is
//   %w     = stream.resource.subview %all[%start] -> %len        // cut out the piece here
//
// WHAT CHANGED:
//   1. The global now holds the whole buffer, and two new globals hold the start and the length.
//   2. The function cuts out the piece itself. %w is the same data as before.
//   3. The compiler can now see that all weights are in one buffer.
//
// WHY IT CHANGED:
//   - If a function sees only a piece, it cannot know that other weights are in the same buffer.
//   - Once it knows, FuseDispatchBindings can join them into one binding.
