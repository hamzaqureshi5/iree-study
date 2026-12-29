// PASS: Conversion
// WHAT: KEY. Turns the whole host program into VM ops: functions, globals, constants and jumps. 
//       Every HAL op becomes a vm.call to a runtime function. 
// WHY: The runtime has a small virtual machine that runs only VM instructions.

// -----// IR Dump After ConversionPass: iree-vm-conversion{f32-extension=true f64-extension=true index-bits=64 optimize-for-stack-size=false truncate-unsupported-floats=true} ('builtin.module' operation) //----- //
#composite_of_407040b = #util.composite<407040xi8, [
    dense_resource<__elided__> : tensor<128x10xf32>,
    dense_resource<__elided__> : tensor<128xf32>,
    dense_resource<__elided__> : tensor<784x128xf32>,
]>
module attributes {vm.toplevel} {
  vm.module public @module {
    vm.global.ref private @__device_0 : !vm.ref<!hal.device>
    vm.global.ref private @__device_0_executable_0_mnist_linked : !vm.ref<!hal.executable>
    vm.global.ref private @__constant_tensor_128x10xf32 : !vm.ref<!hal.buffer>
    vm.global.ref private @__predict_memoize_result_0_device_0 : !vm.ref<!hal.command_buffer>
    vm.initializer {
      %c48 = vm.const.i32 48
      %c527363 = vm.const.i32 527363
      %c407040 = vm.const.i64 407040
      %buffer = vm.rodata.inline <alignment = 64> : !vm.buffer = #composite_of_407040b
      %null = vm.const.ref.zero : !vm.ref<!hal.fence>
      %zero = vm.const.i64.zero
      %zero_0 = vm.const.i32.zero
      %c-1 = vm.const.i32 -1
      %null_1 = vm.const.ref.zero : !vm.ref<!hal.executable>
      %c14 = vm.const.i32 14
      %c-1_2 = vm.const.i64 -1
      %c-1_3 = vm.const.i64 -1
      %c18 = vm.const.i32 18
      %zero_4 = vm.const.i32.zero
      %zero_5 = vm.const.i64.zero
      %c1 = vm.const.i64 1
      %null_6 = vm.const.ref.zero : !vm.ref<!hal.device>
      %0 = vm.call @hal.devices.count() {nosideeffects} : () -> i32
      %1 = vm.ext.i32.i64.s %0 : i32 -> i64
      vm.br ^bb1(%zero_5, %zero_5, %null_6 : i64, i64, !vm.ref<!hal.device>)
    ^bb1(%2: i64, %3: i64, %4: !vm.ref<!hal.device>):  // 2 preds: ^bb0, ^bb4
      %req = vm.cmp.eq.ref %4, %null_6 : !vm.ref<!hal.device>
      %slt = vm.cmp.lt.i64.s %2, %1 : i64
      %5 = vm.and.i32 %req, %slt : i32
      vm.cond_br %5, ^bb2, ^bb5
    ^bb2:  // pred: ^bb1
      %6 = vm.trunc.i64.i32 %2 : i64 -> i32
      %ref = vm.call @hal.devices.get(%6) {nosideeffects} : (i32) -> !vm.ref<!hal.device>
      %buffer_7 = vm.rodata.inline "_utf8_hal_device_id_C6650FF277232B5A" <alignment = 1> : !vm.buffer = "hal.device.id"
      %buffer_8 = vm.rodata.inline "_utf8_local_1A8FF0278D7661D8" <alignment = 1> : !vm.buffer = "local*"
      %7:2 = vm.call @hal.device.query.i64(%ref, %buffer_7, %buffer_8) {nosideeffects} : (!vm.ref<!hal.device>, !vm.buffer, !vm.buffer) -> (i32, i64)
      %nz = vm.cmp.nz.i64 %7#1 : i64
      %zero_9 = vm.const.i32.zero
      %8 = vm.select.i32 %7#0, %nz, %zero_9 : i32
      %c1_10 = vm.const.i32 1
      vm.cond_br %8, ^bb3, ^bb4(%zero_4 : i32)
    ^bb3:  // pred: ^bb2
      %buffer_11 = vm.rodata.inline "_utf8_hal_executable_format_E03EECB63A2AAF52" <alignment = 1> : !vm.buffer = "hal.executable.format"
      %buffer_12 = vm.rodata.inline "_utf8_embedded_elf_x86_64_FF16E34B4A5F9C83" <alignment = 1> : !vm.buffer = "embedded-elf-x86_64"
      %9:2 = vm.call @hal.device.query.i64(%ref, %buffer_11, %buffer_12) {nosideeffects} : (!vm.ref<!hal.device>, !vm.buffer, !vm.buffer) -> (i32, i64)
      %nz_13 = vm.cmp.nz.i64 %9#1 : i64
      %zero_14 = vm.const.i32.zero
      %10 = vm.select.i32 %9#0, %nz_13, %zero_14 : i32
      %c1_15 = vm.const.i32 1
      vm.br ^bb4(%10 : i32)
    ^bb4(%11: i32):  // 2 preds: ^bb2, ^bb3
      %eq = vm.cmp.eq.i64 %3, %zero_5 : i64
      %12 = vm.select.i64 %11, %c1, %zero_5 : i64
      %13 = vm.add.i64 %3, %12 : i64
      %14 = vm.and.i32 %11, %eq : i32
      %ref_16 = vm.select.ref %14, %ref, %null_6 : !vm.ref<!hal.device>
      %15 = vm.add.i64 %2, %c1 : i64
      vm.br ^bb1(%15, %13, %ref_16 : i64, i64, !vm.ref<!hal.device>)
    ^bb5:  // pred: ^bb1
      vm.cond_br %req, ^bb6, ^bb7
    ^bb6:  // pred: ^bb5
      vm.cond_fail %c18, "HAL device `__device_0` not found or unavailable: #hal.device.target<"local", [#hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>]>"
      vm.br ^bb7
    ^bb7:  // 2 preds: ^bb5, ^bb6
      %buffer_17 = vm.rodata.inline "_utf8_hal_executable_format_E03EECB63A2AAF52" <alignment = 1> : !vm.buffer = "hal.executable.format"
      %buffer_18 = vm.rodata.inline "_utf8_embedded_elf_x86_64_FF16E34B4A5F9C83" <alignment = 1> : !vm.buffer = "embedded-elf-x86_64"
      %16:2 = vm.call @hal.device.query.i64(%4, %buffer_17, %buffer_18) {nosideeffects} : (!vm.ref<!hal.device>, !vm.buffer, !vm.buffer) -> (i32, i64)
      %nz_19 = vm.cmp.nz.i64 %16#1 : i64
      %zero_20 = vm.const.i32.zero
      %17 = vm.select.i32 %16#0, %nz_19, %zero_20 : i32
      %c1_21 = vm.const.i32 1
      %18 = vm.select.i64 %17, %zero_5, %c-1_2 : i64
      %eq_22 = vm.cmp.eq.i64 %18, %zero_5 : i64
      vm.global.store.ref %4, @__device_0 : !vm.ref<!hal.device>
      vm.cond_br %eq_22, ^bb8, ^bb9
    ^bb8:  // pred: ^bb7
      %buffer_23 = vm.rodata.inline "mnist_linked_embedded_elf_x86_64" <alignment = 16, mime_type = "application/x-elf"> : !vm.buffer = dense_resource<__elided__> : vector<6552xi8>
      %buffer_24 = vm.rodata.inline "_utf8_embedded_elf_x86_64_FF16E34B4A5F9C83" <alignment = 1> : !vm.buffer = "embedded-elf-x86_64"
      %null_25 = vm.const.ref.zero : !vm.buffer
      %ref_26 = vm.call @hal.executable.create(%4, %c-1_3, %buffer_24, %buffer_23, %null_25) {nosideeffects} : (!vm.ref<!hal.device>, i64, !vm.buffer, !vm.buffer, !vm.buffer) -> !vm.ref<!hal.executable>
      vm.br ^bb10(%ref_26 : !vm.ref<!hal.executable>)
    ^bb9:  // pred: ^bb7
      vm.cond_fail %c14, "HAL device `__device_0` does not support any variant of executable `mnist_linked`; available formats: [embedded-elf-x86_64]"
      vm.br ^bb10(%null_1 : !vm.ref<!hal.executable>)
    ^bb10(%19: !vm.ref<!hal.executable>):  // 2 preds: ^bb8, ^bb9
      %__device_0 = vm.global.load.ref immutable @__device_0 : !vm.ref<!hal.device>
      %ref_27 = vm.call @hal.device.allocator(%__device_0) {nosideeffects} : (!vm.ref<!hal.device>) -> !vm.ref<!hal.allocator>
      %c1_28 = vm.const.i32 1
      %ref_29 = vm.call @hal.allocator.import(%ref_27, %c1_28, %c-1_3, %c48, %c527363, %buffer, %zero_5, %c407040) : (!vm.ref<!hal.allocator>, i32, i64, i32, i32, !vm.buffer, i64, i64) -> !vm.ref<!hal.buffer>
      %rnz = vm.cmp.nz.ref %ref_29 : !vm.ref<!hal.buffer>
      vm.global.store.ref %19, @__device_0_executable_0_mnist_linked : !vm.ref<!hal.executable>
      vm.cond_br %rnz, ^bb12(%null, %ref_29 : !vm.ref<!hal.fence>, !vm.ref<!hal.buffer>), ^bb11
    ^bb11:  // pred: ^bb10
      %ref_30 = vm.call @hal.allocator.allocate(%ref_27, %c-1_3, %c48, %c527363, %c407040) : (!vm.ref<!hal.allocator>, i64, i32, i32, i64) -> !vm.ref<!hal.buffer>
      %c1_31 = vm.const.i32 1
      %ref_32 = vm.call @hal.ex.file.from_memory(%__device_0, %c-1_3, %c1_31, %buffer, %zero_5, %c407040, %zero_0) : (!vm.ref<!hal.device>, i64, i32, !vm.buffer, i64, i64, i32) -> !vm.ref<!hal.file>
      %zero_33 = vm.const.i64.zero
      %ref_34 = vm.call @hal.fence.create(%__device_0, %zero_33) : (!vm.ref<!hal.device>, i64) -> !vm.ref<!hal.fence>
      %zero_35 = vm.const.i64.zero
      vm.call @hal.device.queue.read(%__device_0, %c-1_3, %null, %ref_34, %ref_32, %zero, %ref_30, %zero_5, %c407040, %zero_35) : (!vm.ref<!hal.device>, i64, !vm.ref<!hal.fence>, !vm.ref<!hal.fence>, !vm.ref<!hal.file>, i64, !vm.ref<!hal.buffer>, i64, i64, i64) -> ()
      vm.br ^bb12(%ref_34, %ref_30 : !vm.ref<!hal.fence>, !vm.ref<!hal.buffer>)
    ^bb12(%20: !vm.ref<!hal.fence>, %21: !vm.ref<!hal.buffer>):  // 2 preds: ^bb10, ^bb11
      %zero_36 = vm.const.i64.zero
      %22 = vm.call.variadic @hal.fence.await(%c-1, %zero_36, [%20]) : (i32, i64, !vm.ref<!hal.fence> ...) -> i32
      vm.cond_fail %22, "failed to wait on timepoint"
      vm.global.store.ref %21, @__constant_tensor_128x10xf32 : !vm.ref<!hal.buffer>
      %ref_37 = vm.call @__predict_memoize_apply() : () -> !vm.ref<!hal.command_buffer>
      vm.global.store.ref %ref_37, @__predict_memoize_result_0_device_0 : !vm.ref<!hal.command_buffer>
      vm.return
    }
    vm.func private @__predict_memoize_apply() -> !vm.ref<!hal.command_buffer> attributes {inlining_policy = #util.inline.never} {
      %c40 = vm.const.i64 40
      %c1 = vm.const.i64 1
      %c576 = vm.const.i64 576
      %c407040 = vm.const.i64 407040
      %c3136 = vm.const.i64 3136
      %c2 = vm.const.i64 2
      %zero = vm.const.i64.zero
      %c3 = vm.const.i64 3
      %c4 = vm.const.i64 4
      %c-1 = vm.const.i64 -1
      %__device_0 = vm.global.load.ref immutable @__device_0 : !vm.ref<!hal.device>
      %__constant_tensor_128x10xf32 = vm.global.load.ref immutable @__constant_tensor_128x10xf32 : !vm.ref<!hal.buffer>
      %__device_0_executable_0_mnist_linked = vm.global.load.ref immutable @__device_0_executable_0_mnist_linked : !vm.ref<!hal.executable>
      %zero_0 = vm.const.i32.zero
      %c3_1 = vm.const.i32 3
      %c3_2 = vm.const.i32 3
      %ref = vm.call @hal.command_buffer.create(%__device_0, %zero_0, %c3_1, %c-1, %c3_2) : (!vm.ref<!hal.device>, i32, i32, i64, i32) -> !vm.ref<!hal.command_buffer>
      %buffer = vm.rodata.inline "_utf8_predict_dispatch_0_vecmat_7FE8C66C2923D528" <alignment = 1> : !vm.buffer = "predict_dispatch_0_vecmat_128x784_f32"
      %0 = vm.call @hal.executable.lookup.function(%__device_0_executable_0_mnist_linked, %buffer) {nosideeffects} : (!vm.ref<!hal.executable>, !vm.buffer) -> i64
      %zero_3 = vm.const.i32.zero
      %c4_4 = vm.const.i32 4
      %c1_5 = vm.const.i32 1
      %c1_6 = vm.const.i32 1
      %zero_7 = vm.const.i64 0
      %null = vm.const.ref.zero : !vm.ref<!hal.buffer>
      %zero_8 = vm.const.i32.zero
      %zero_9 = vm.const.i32.zero
      %null_10 = vm.const.ref.zero : !vm.ref<!hal.buffer>
      %c2_11 = vm.const.i32 2
      vm.call.variadic @hal.command_buffer.dispatch(%ref, %__device_0_executable_0_mnist_linked, %0, %c4_4, %c1_5, %c1_6, %zero_7, [], [(%zero_3, %zero_8, %null, %zero, %c3136), (%zero_3, %zero_9, %__constant_tensor_128x10xf32, %zero, %c407040), (%zero_3, %c2_11, %null_10, %zero, %c576)]) : (!vm.ref<!hal.command_buffer>, !vm.ref<!hal.executable>, i64, i32, i32, i32, i64, i32 ..., tuple<i32, i32, !vm.ref<!hal.buffer>, i64, i64> ...)
      %c28 = vm.const.i32 28
      %c13 = vm.const.i32 13
      %zero_12 = vm.const.i64.zero
      vm.call @hal.command_buffer.execution_barrier(%ref, %c28, %c13, %zero_12) : (!vm.ref<!hal.command_buffer>, i32, i32, i64) -> ()
      %buffer_13 = vm.rodata.inline "_utf8_predict_dispatch_1_vecmat_9AADFA86C456A90F" <alignment = 1> : !vm.buffer = "predict_dispatch_1_vecmat_10x128_f32"
      %1 = vm.call @hal.executable.lookup.function(%__device_0_executable_0_mnist_linked, %buffer_13) {nosideeffects} : (!vm.ref<!hal.executable>, !vm.buffer) -> i64
      %zero_14 = vm.const.i32.zero
      %c1_15 = vm.const.i32 1
      %c1_16 = vm.const.i32 1
      %c1_17 = vm.const.i32 1
      %zero_18 = vm.const.i64 0
      %null_19 = vm.const.ref.zero : !vm.ref<!hal.buffer>
      %c2_20 = vm.const.i32 2
      %zero_21 = vm.const.i32.zero
      %null_22 = vm.const.ref.zero : !vm.ref<!hal.buffer>
      %c2_23 = vm.const.i32 2
      vm.call.variadic @hal.command_buffer.dispatch(%ref, %__device_0_executable_0_mnist_linked, %1, %c1_15, %c1_16, %c1_17, %zero_18, [], [(%zero_14, %c2_20, %null_19, %zero, %c576), (%zero_14, %zero_21, %__constant_tensor_128x10xf32, %zero, %c407040), (%zero_14, %c2_23, %null_22, %zero, %c576)]) : (!vm.ref<!hal.command_buffer>, !vm.ref<!hal.executable>, i64, i32, i32, i32, i64, i32 ..., tuple<i32, i32, !vm.ref<!hal.buffer>, i64, i64> ...)
      %c28_24 = vm.const.i32 28
      %c13_25 = vm.const.i32 13
      %zero_26 = vm.const.i64.zero
      vm.call @hal.command_buffer.execution_barrier(%ref, %c28_24, %c13_25, %zero_26) : (!vm.ref<!hal.command_buffer>, i32, i32, i64) -> ()
      %buffer_27 = vm.rodata.inline "_utf8_predict_dispatch_2_softmax_654A2A4A28A8B23F" <alignment = 1> : !vm.buffer = "predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store"
      %2 = vm.call @hal.executable.lookup.function(%__device_0_executable_0_mnist_linked, %buffer_27) {nosideeffects} : (!vm.ref<!hal.executable>, !vm.buffer) -> i64
      %zero_28 = vm.const.i32.zero
      %c1_29 = vm.const.i32 1
      %c1_30 = vm.const.i32 1
      %c1_31 = vm.const.i32 1
      %zero_32 = vm.const.i64 0
      %null_33 = vm.const.ref.zero : !vm.ref<!hal.buffer>
      %c2_34 = vm.const.i32 2
      %null_35 = vm.const.ref.zero : !vm.ref<!hal.buffer>
      %c1_36 = vm.const.i32 1
      vm.call.variadic @hal.command_buffer.dispatch(%ref, %__device_0_executable_0_mnist_linked, %2, %c1_29, %c1_30, %c1_31, %zero_32, [], [(%zero_28, %c2_34, %null_33, %zero, %c576), (%zero_28, %c1_36, %null_35, %zero, %c40)]) : (!vm.ref<!hal.command_buffer>, !vm.ref<!hal.executable>, i64, i32, i32, i32, i64, i32 ..., tuple<i32, i32, !vm.ref<!hal.buffer>, i64, i64> ...)
      %c28_37 = vm.const.i32 28
      %c13_38 = vm.const.i32 13
      %zero_39 = vm.const.i64.zero
      vm.call @hal.command_buffer.execution_barrier(%ref, %c28_37, %c13_38, %zero_39) : (!vm.ref<!hal.command_buffer>, i32, i32, i64) -> ()
      vm.call @hal.command_buffer.finalize(%ref) : (!vm.ref<!hal.command_buffer>) -> ()
      vm.return %ref : !vm.ref<!hal.command_buffer>
    }
    vm.import private @hal.ex.file.from_memory(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %access : i32, %buffer : !vm.buffer, %offset : i64, %length : i64, %flags : i32) -> !vm.ref<!hal.file>
    vm.import private @hal.allocator.select(%memory_types : i32, %buffer_usage : i32, %flags : i64, %from : tuple<!vm.ref<!hal.device>, i64> ...) -> (!vm.ref<!hal.device>, i64) attributes {nosideeffects}
    vm.import private @hal.allocator.allocate(%allocator : !vm.ref<!hal.allocator>, %queue_affinity : i64, %memory_types : i32, %buffer_usage : i32, %allocation_size : i64) -> !vm.ref<!hal.buffer>
    vm.import private @hal.allocator.import(%allocator : !vm.ref<!hal.allocator>, %try : i32, %queue_affinity : i64, %memory_types : i32, %buffer_usage : i32, %source : !vm.buffer, %offset : i64, %length : i64) -> !vm.ref<!hal.buffer>
    vm.import private @hal.buffer.assert(%buffer : !vm.ref<!hal.buffer>, %message : !vm.buffer, %allocator : !vm.ref<!hal.allocator>, %minimum_length : i64, %memory_types : i32, %buffer_usage : i32)
    vm.import private @hal.buffer.allocation.preserve(%buffer : !vm.ref<!hal.buffer>)
    vm.import private @hal.buffer.allocation.discard(%buffer : !vm.ref<!hal.buffer>) -> i32
    vm.import private @hal.buffer.allocation.is_terminal(%buffer : !vm.ref<!hal.buffer>) -> i32
    vm.import private @hal.buffer.subspan(%source_buffer : !vm.ref<!hal.buffer>, %source_offset : i64, %length : i64) -> !vm.ref<!hal.buffer> attributes {nosideeffects}
    vm.import private @hal.buffer.length(%buffer : !vm.ref<!hal.buffer>) -> i64 attributes {nosideeffects}
    vm.import private @hal.buffer.load(%source_buffer : !vm.ref<!hal.buffer>, %source_offset : i64, %length : i32) -> i32
    vm.import private @hal.buffer.store(%value : i32, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i32)
    vm.import private @hal.buffer_view.create(%buffer : !vm.ref<!hal.buffer>, %source_offset : i64, %source_length : i64, %element_type : i32, %encoding_type : i32, %shape : i64 ...) -> !vm.ref<!hal.buffer_view> attributes {nosideeffects}
    vm.import private @hal.buffer_view.assert(%buffer_view : !vm.ref<!hal.buffer_view>, %message : !vm.buffer, %element_type : i32, %encoding_type : i32, %shape : i64 ...)
    vm.import private @hal.buffer_view.buffer(%buffer_view : !vm.ref<!hal.buffer_view>) -> !vm.ref<!hal.buffer> attributes {nosideeffects}
    vm.import private @hal.buffer_view.element_type(%buffer_view : !vm.ref<!hal.buffer_view>) -> i32 attributes {nosideeffects}
    vm.import private @hal.buffer_view.encoding_type(%buffer_view : !vm.ref<!hal.buffer_view>) -> i32 attributes {nosideeffects}
    vm.import private @hal.buffer_view.rank(%buffer_view : !vm.ref<!hal.buffer_view>) -> i32 attributes {nosideeffects}
    vm.import private @hal.buffer_view.dim(%buffer_view : !vm.ref<!hal.buffer_view>, %index : i32) -> i64 attributes {nosideeffects}
    vm.import private @hal.buffer_view.trace(%key : !vm.buffer, %operands : !vm.ref<!hal.buffer_view> ...)
    vm.import private @hal.channel.create(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %flags : i64, %id : !vm.buffer, %group : !vm.buffer, %rank : i32, %count : i32) -> !vm.ref<!hal.channel> attributes {nosideeffects}
    vm.import private @hal.channel.split(%channel : !vm.ref<!hal.channel>, %color : i32, %key : i32, %flags : i64) -> !vm.ref<!hal.channel> attributes {nosideeffects}
    vm.import private @hal.channel.rank_and_count(%channel : !vm.ref<!hal.channel>) -> (i32, i32) attributes {nosideeffects}
    vm.import private @hal.command_buffer.create(%device : !vm.ref<!hal.device>, %modes : i32, %command_categories : i32, %queue_affinity : i64, %binding_capacity : i32) -> !vm.ref<!hal.command_buffer> attributes {minimum_version = 6 : i32}
    vm.import private @hal.command_buffer.finalize(%command_buffer : !vm.ref<!hal.command_buffer>)
    vm.import private @hal.command_buffer.begin_debug_group(%command_buffer : !vm.ref<!hal.command_buffer>, %label : !vm.buffer)
    vm.import private @hal.command_buffer.end_debug_group(%command_buffer : !vm.ref<!hal.command_buffer>)
    vm.import private @hal.command_buffer.execution_barrier(%command_buffer : !vm.ref<!hal.command_buffer>, %source_stage_mask : i32, %target_stage_mask : i32, %flags : i64)
    vm.import private @hal.command_buffer.advise_buffer(%command_buffer : !vm.ref<!hal.command_buffer>, %buffer : !vm.ref<!hal.buffer>, %flags : i64, %arg0 : i64, %arg1 : i64, %buffer_slot : i32)
    vm.import private @hal.command_buffer.flush_buffer(%command_buffer : !vm.ref<!hal.command_buffer>, %target_buffer_slot : i32, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64)
    vm.import private @hal.command_buffer.invalidate_buffer(%command_buffer : !vm.ref<!hal.command_buffer>, %target_buffer_slot : i32, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64)
    vm.import private @hal.command_buffer.fill_buffer(%command_buffer : !vm.ref<!hal.command_buffer>, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %target_buffer_slot : i32, %pattern : i64, %pattern_length : i32, %flags : i64)
    vm.import private @hal.command_buffer.update_buffer(%command_buffer : !vm.ref<!hal.command_buffer>, %source_buffer : !vm.buffer, %source_offset : i64, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %target_buffer_slot : i32, %flags : i64)
    vm.import private @hal.command_buffer.copy_buffer(%command_buffer : !vm.ref<!hal.command_buffer>, %source_buffer_slot : i32, %target_buffer_slot : i32, %source_buffer : !vm.ref<!hal.buffer>, %source_offset : i64, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %flags : i64)
    vm.import private @hal.command_buffer.collective(%command_buffer : !vm.ref<!hal.command_buffer>, %channel : !vm.ref<!hal.channel>, %op : i32, %param : i32, %send_buffer_slot : i32, %recv_buffer_slot : i32, %send_buffer : !vm.ref<!hal.buffer>, %recv_buffer : !vm.ref<!hal.buffer>, %send_offset : i64, %send_length : i64, %recv_offset : i64, %recv_length : i64, %element_count : i64)
    vm.import private @hal.command_buffer.dispatch(%command_buffer : !vm.ref<!hal.command_buffer>, %executable : !vm.ref<!hal.executable>, %function_id : i64, %workgroup_x : i32, %workgroup_y : i32, %workgroup_z : i32, %flags : i64, %constants : i32 ..., %bindings : tuple<i32, i32, !vm.ref<!hal.buffer>, i64, i64> ...) attributes {minimum_version = 7 : i32}
    vm.import private @hal.command_buffer.dispatch.indirect(%command_buffer : !vm.ref<!hal.command_buffer>, %executable : !vm.ref<!hal.executable>, %function_id : i64, %workgroups_buffer_slot : i32, %workgroups_buffer : !vm.ref<!hal.buffer>, %workgroups_offset : i64, %flags : i64, %constants : i32 ..., %bindings : tuple<i32, i32, !vm.ref<!hal.buffer>, i64, i64> ...) attributes {minimum_version = 7 : i32}
    vm.import private @hal.device.allocator(%device : !vm.ref<!hal.device>) -> !vm.ref<!hal.allocator> attributes {nosideeffects}
    vm.import private @hal.device.query.i64(%device : !vm.ref<!hal.device>, %category : !vm.buffer, %key : !vm.buffer) -> (i32, i64) attributes {nosideeffects}
    vm.import private @hal.device.queue.alloca(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %pool : i64, %memory_types : i32, %buffer_usage : i32, %allocation_size : i64, %flags : i64) -> !vm.ref<!hal.buffer>
    vm.import private @hal.device.queue.dealloca(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %buffer : !vm.ref<!hal.buffer>, %flags : i64)
    vm.import private @hal.device.queue.fill(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %pattern : i64, %pattern_length : i32, %flags : i64)
    vm.import private @hal.device.queue.update(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %source_buffer : !vm.buffer, %source_offset : i64, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %flags : i64)
    vm.import private @hal.device.queue.copy(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %source_buffer : !vm.ref<!hal.buffer>, %source_offset : i64, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %flags : i64)
    vm.import private @hal.device.queue.read(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %source_file : !vm.ref<!hal.file>, %source_offset : i64, %target_buffer : !vm.ref<!hal.buffer>, %target_offset : i64, %length : i64, %flags : i64)
    vm.import private @hal.device.queue.write(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %source_buffer : !vm.ref<!hal.buffer>, %source_offset : i64, %target_file : !vm.ref<!hal.file>, %target_offset : i64, %length : i64, %flags : i64)
    vm.import private @hal.device.queue.barrier(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %flags : i64)
    vm.import private @hal.device.queue.execute(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %command_buffer : !vm.ref<!hal.command_buffer>, %flags : i64)
    vm.import private @hal.device.queue.execute.indirect(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %wait_fence : !vm.ref<!hal.fence>, %signal_fence : !vm.ref<!hal.fence>, %command_buffer : !vm.ref<!hal.command_buffer>, %flags : i64, %binding_table : tuple<!vm.ref<!hal.buffer>, i64, i64> ...)
    vm.import private @hal.device.queue.flush(%device : !vm.ref<!hal.device>, %queue_affinity : i64)
    vm.import private @hal.devices.count() -> i32 attributes {nosideeffects}
    vm.import private @hal.devices.get(%index : i32) -> !vm.ref<!hal.device> attributes {nosideeffects}
    vm.import private @hal.executable.create(%device : !vm.ref<!hal.device>, %queue_affinity : i64, %executable_format : !vm.buffer, %executable_data : !vm.buffer, %constants : !vm.buffer) -> !vm.ref<!hal.executable> attributes {nosideeffects}
    vm.import private @hal.executable.lookup.function(%executable : !vm.ref<!hal.executable>, %function_name : !vm.buffer) -> i64 attributes {nosideeffects, minimum_version = 7 : i32}
    vm.import private @hal.fence.create(%device : !vm.ref<!hal.device>, %flags : i64) -> !vm.ref<!hal.fence>
    vm.import private @hal.fence.join(%flags : i64, %fences : !vm.ref<!hal.fence> ...) -> !vm.ref<!hal.fence> attributes {nosideeffects}
    vm.import private @hal.fence.query(%fence : !vm.ref<!hal.fence>) -> i32
    vm.import private @hal.fence.signal(%fence : !vm.ref<!hal.fence>)
    vm.import private @hal.fence.fail(%fence : !vm.ref<!hal.fence>, %status : i32)
    vm.import private @hal.fence.await(%timeout_millis : i32, %flags : i64, %fences : !vm.ref<!hal.fence> ...) -> i32 attributes {vm.yield}
    vm.func private @predict(%arg0: !vm.ref<!hal.buffer_view>) -> !vm.ref<!hal.buffer_view> attributes {iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
      %c3075 = vm.const.i32 3075
      %c48 = vm.const.i32 48
      %c40 = vm.const.i64 40
      %zero = vm.const.i64.zero
      %c3136 = vm.const.i64 3136
      %c28 = vm.const.i64 28
      %c1 = vm.const.i64 1
      %c576 = vm.const.i64 576
      %c-1 = vm.const.i64 -1
      %null = vm.const.ref.zero : !vm.ref<!hal.fence>
      %zero_0 = vm.const.i64.zero
      %c-1_1 = vm.const.i32 -1
      %c10 = vm.const.i64 10
      %__device_0 = vm.global.load.ref immutable @__device_0 : !vm.ref<!hal.device>
      %__predict_memoize_result_0_device_0 = vm.global.load.ref immutable @__predict_memoize_result_0_device_0 : !vm.ref<!hal.command_buffer>
      %c553648160 = vm.const.i32 553648160
      %c1_2 = vm.const.i32 1
      %buffer = vm.rodata.inline "_utf8_input0_DCE99660CEB3F6B" <alignment = 1> : !vm.buffer = "input0"
      vm.call.variadic @hal.buffer_view.assert(%arg0, %buffer, %c553648160, %c1_2, [%c1, %c28, %c28, %c1]) : (!vm.ref<!hal.buffer_view>, !vm.buffer, i32, i32, i64 ...)
      %ref = vm.call @hal.buffer_view.buffer(%arg0) {nosideeffects} : (!vm.ref<!hal.buffer_view>) -> !vm.ref<!hal.buffer>
      %ref_3 = vm.call @hal.device.allocator(%__device_0) {nosideeffects} : (!vm.ref<!hal.device>) -> !vm.ref<!hal.allocator>
      %buffer_4 = vm.rodata.inline "_utf8_tensor_FC1814BC4A58F22A" <alignment = 1> : !vm.buffer = "tensor"
      %c16 = vm.const.i32 16
      %c3075_5 = vm.const.i32 3075
      vm.call @hal.buffer.assert(%ref, %buffer_4, %ref_3, %c3136, %c16, %c3075_5) : (!vm.ref<!hal.buffer>, !vm.buffer, !vm.ref<!hal.allocator>, i64, i32, i32) -> ()
      %zero_6 = vm.const.i64.zero
      %ref_7 = vm.call @hal.fence.create(%__device_0, %zero_6) : (!vm.ref<!hal.device>, i64) -> !vm.ref<!hal.fence>
      %zero_8 = vm.const.i64.zero
      %ref_9 = vm.call @hal.device.queue.alloca(%__device_0, %c-1, %null, %ref_7, %zero_0, %c48, %c3075, %c40, %zero_8) : (!vm.ref<!hal.device>, i64, !vm.ref<!hal.fence>, !vm.ref<!hal.fence>, i64, i32, i32, i64, i64) -> !vm.ref<!hal.buffer>
      %zero_10 = vm.const.i64.zero
      %ref_11 = vm.call @hal.fence.create(%__device_0, %zero_10) : (!vm.ref<!hal.device>, i64) -> !vm.ref<!hal.fence>
      %zero_12 = vm.const.i64.zero
      %ref_13 = vm.call @hal.device.queue.alloca(%__device_0, %c-1, %null, %ref_11, %zero_0, %c48, %c3075, %c576, %zero_12) : (!vm.ref<!hal.device>, i64, !vm.ref<!hal.fence>, !vm.ref<!hal.fence>, i64, i32, i32, i64, i64) -> !vm.ref<!hal.buffer>
      %zero_14 = vm.const.i64.zero
      %ref_15 = vm.call.variadic @hal.fence.join(%zero_14, [%ref_7, %ref_11]) {nosideeffects} : (i64, !vm.ref<!hal.fence> ...) -> !vm.ref<!hal.fence>
      %zero_16 = vm.const.i64.zero
      %ref_17 = vm.call @hal.fence.create(%__device_0, %zero_16) : (!vm.ref<!hal.device>, i64) -> !vm.ref<!hal.fence>
      %zero_18 = vm.const.i64 0
      vm.call.variadic @hal.device.queue.execute.indirect(%__device_0, %c-1, %ref_15, %ref_17, %__predict_memoize_result_0_device_0, %zero_18, [(%ref, %zero, %c3136), (%ref_9, %zero, %c40), (%ref_13, %zero, %c576)]) : (!vm.ref<!hal.device>, i64, !vm.ref<!hal.fence>, !vm.ref<!hal.fence>, !vm.ref<!hal.command_buffer>, i64, tuple<!vm.ref<!hal.buffer>, i64, i64> ...)
      %zero_19 = vm.const.i64.zero
      %ref_20 = vm.call @hal.fence.create(%__device_0, %zero_19) : (!vm.ref<!hal.device>, i64) -> !vm.ref<!hal.fence>
      %zero_21 = vm.const.i64.zero
      vm.call @hal.device.queue.dealloca(%__device_0, %c-1, %ref_17, %ref_20, %ref_13, %zero_21) : (!vm.ref<!hal.device>, i64, !vm.ref<!hal.fence>, !vm.ref<!hal.fence>, !vm.ref<!hal.buffer>, i64) -> ()
      %zero_22 = vm.const.i64.zero
      %0 = vm.call.variadic @hal.fence.await(%c-1_1, %zero_22, [%ref_20]) : (i32, i64, !vm.ref<!hal.fence> ...) -> i32
      vm.cond_fail %0, "failed to wait on timepoint"
      %ref_23 = vm.call.variadic @hal.buffer_view.create(%ref_9, %zero, %c40, %c553648160, %c1_2, [%c1, %c10]) {nosideeffects} : (!vm.ref<!hal.buffer>, i64, i64, i32, i32, i64 ...) -> !vm.ref<!hal.buffer_view>
      vm.return %ref_23 : !vm.ref<!hal.buffer_view>
    }
    vm.export @predict attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}}
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: the host program becomes VM instructions, and every HAL op becomes a function call.
//
// CONCEPT:
//   A VM (virtual machine) is a program that reads simple instructions one by one and runs them.
//   Its instructions are basic: constants, jumps, globals and calls. It does not know HAL ops.
//   So each HAL op becomes a call to a function in the runtime (a vm.import).
//   Objects such as buffers are passed as references (!vm.ref). The VM never looks inside them.
//
// BEFORE:
//   util.global @__device_0 : !hal.device
//   util.func public @main(%arg0: !hal.buffer_view) {
//     %c8     = arith.constant 8 : index
//     %device = util.global.load @__device_0
//     %fence  = hal.fence.create device(%device) flags("None")
//     %out    = hal.device.queue.alloca<%device> signal(%fence) {%c8}
//     util.return %view
//   }
//
// AFTER:
//   vm.module @module {
//     vm.global.ref @__device_0 : !vm.ref<!hal.device>
//     vm.import @hal.fence.create(...)                           // function from the runtime
//     vm.import @hal.device.queue.alloca(...)
//     vm.func @main(%arg0: !vm.ref<!hal.buffer_view>) {
//       %c8     = vm.const.i64 8
//       %device = vm.global.load.ref @__device_0
//       %fence  = vm.call @hal.fence.create(%device, %zero)      // HAL op is now a call
//       %out    = vm.call @hal.device.queue.alloca(%device, ..., %fence, ..., %c8)
//       vm.return %view
//     }
//     vm.export @main                                            // can be called from outside
//   }
//
// WHAT CHANGED:
//   1. Everything is now inside one vm.module.
//   2. Functions, globals, constants and jumps became the matching VM ops.
//   3. Each HAL op became vm.call, and each function it calls is listed as vm.import.
//   4. Types became simple: index is i64, objects are !vm.ref, and flags are plain numbers.
//
// WHY IT CHANGED:
//   - The host code must run on any machine without a compiler. The VM needs only simple instructions.
//   - The hard work is in the runtime functions and in the kernel, so a simple VM is fast enough.
