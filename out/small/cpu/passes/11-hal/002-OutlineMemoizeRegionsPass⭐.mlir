// PASS: OutlineMemoizeRegions
// WHAT: KEY. Moves the recording of the command buffer out of the function and into startup code. 
//       The result is kept in a global. 
// WHY: The recorded work is the same on every call, so recording it once is enough.

// -----// IR Dump After OutlineMemoizeRegionsPass: iree-hal-outline-memoize-regions ('builtin.module' operation) //----- //
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_local = #hal.device.target<"local", [#executable_target_embedded_elf_x86_64]> : !hal.device
module {
  util.global private @__device_0 = #device_target_local
  hal.executable private @main_dispatch_0 {
    hal.executable.variant public @embedded_elf_x86_64 target(#executable_target_embedded_elf_x86_64) {
      hal.executable.export public @main_dispatch_0_matmul_1x2x4_f32 ordinal(0) layout(#pipeline_layout) <workgroup_size = [1 : index, 1 : index, 1 : index]>
      builtin.module attributes {llvm.data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", llvm.target_triple = "x86_64-unknown-unknown-eabi-elf"} {
        llvm.mlir.global private constant @__constant_4x2xf32(dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>) {addr_space = 0 : i32, alignment = 64 : i64, sym_visibility = "private"} : !llvm.array<4 x array<2 x f32>>
        llvm.func @main_dispatch_0_matmul_1x2x4_f32(%arg0: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg1: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg2: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}) -> i32 {
          %0 = llvm.mlir.constant(0 : i32) : i32
          %1 = llvm.mlir.poison : vector<2xf32>
          %2 = llvm.mlir.constant(64 : i64) : i64
          %3 = llvm.mlir.constant(true) : i1
          %4 = llvm.mlir.addressof @__constant_4x2xf32 : !llvm.ptr
          %5 = llvm.mlir.constant(3 : i64) : i64
          %6 = llvm.mlir.constant(2 : i64) : i64
          %7 = llvm.mlir.constant(1 : i64) : i64
          %8 = llvm.mlir.constant(dense<0.000000e+00> : vector<2xf32>) : vector<2xf32>
          %9 = llvm.mlir.constant(dense<5.000000e-01> : vector<2xf32>) : vector<2xf32>
          %10 = llvm.mlir.constant(0 : i64) : i64
          %11 = llvm.mlir.constant(4 : i64) : i64
          %12 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %13 = llvm.extractvalue %12[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %14 = llvm.load %13 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %3 ["align"(%14, %2 : !llvm.ptr, i64)] : i1
          %15 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %16 = llvm.extractvalue %15[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %17 = llvm.getelementptr %16[1] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %18 = llvm.load %17 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %3 ["align"(%18, %2 : !llvm.ptr, i64)] : i1
          %19 = llvm.mul %10, %6 : i64
          %20 = llvm.add %19, %10 : i64
          %21 = llvm.getelementptr %4[%20] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %22 = llvm.load %21 <alignment = 4> : !llvm.ptr -> vector<2xf32>
          %23 = llvm.mul %7, %6 : i64
          %24 = llvm.add %23, %10 : i64
          %25 = llvm.getelementptr %4[%24] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %26 = llvm.load %25 <alignment = 4> : !llvm.ptr -> vector<2xf32>
          %27 = llvm.mul %6, %6 : i64
          %28 = llvm.add %27, %10 : i64
          %29 = llvm.getelementptr %4[%28] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %30 = llvm.load %29 <alignment = 4> : !llvm.ptr -> vector<2xf32>
          %31 = llvm.mul %5, %6 : i64
          %32 = llvm.add %31, %10 : i64
          %33 = llvm.getelementptr %4[%32] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %34 = llvm.load %33 <alignment = 4> : !llvm.ptr -> vector<2xf32>
          %35 = llvm.mul %10, %11 overflow<nsw, nuw> : i64
          %36 = llvm.add %35, %10 overflow<nsw, nuw> : i64
          %37 = llvm.getelementptr inbounds|nuw %14[%36] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %38 = llvm.load %37 : !llvm.ptr -> f32
          %39 = llvm.insertelement %38, %1[%0 : i32] : vector<2xf32>
          %40 = llvm.shufflevector %39, %1 [0, 0] : vector<2xf32> 
          %41 = llvm.intr.fmuladd(%22, %40, %9) : (vector<2xf32>, vector<2xf32>, vector<2xf32>) -> vector<2xf32>
          %42 = llvm.add %35, %7 overflow<nsw, nuw> : i64
          %43 = llvm.getelementptr inbounds|nuw %14[%42] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %44 = llvm.load %43 : !llvm.ptr -> f32
          %45 = llvm.insertelement %44, %1[%0 : i32] : vector<2xf32>
          %46 = llvm.shufflevector %45, %1 [0, 0] : vector<2xf32> 
          %47 = llvm.intr.fmuladd(%26, %46, %41) : (vector<2xf32>, vector<2xf32>, vector<2xf32>) -> vector<2xf32>
          %48 = llvm.add %35, %6 overflow<nsw, nuw> : i64
          %49 = llvm.getelementptr inbounds|nuw %14[%48] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %50 = llvm.load %49 : !llvm.ptr -> f32
          %51 = llvm.insertelement %50, %1[%0 : i32] : vector<2xf32>
          %52 = llvm.shufflevector %51, %1 [0, 0] : vector<2xf32> 
          %53 = llvm.intr.fmuladd(%30, %52, %47) : (vector<2xf32>, vector<2xf32>, vector<2xf32>) -> vector<2xf32>
          %54 = llvm.add %35, %5 overflow<nsw, nuw> : i64
          %55 = llvm.getelementptr inbounds|nuw %14[%54] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %56 = llvm.load %55 : !llvm.ptr -> f32
          %57 = llvm.insertelement %56, %1[%0 : i32] : vector<2xf32>
          %58 = llvm.shufflevector %57, %1 [0, 0] : vector<2xf32> 
          %59 = llvm.intr.fmuladd(%34, %58, %53) : (vector<2xf32>, vector<2xf32>, vector<2xf32>) -> vector<2xf32>
          %60 = llvm.intr.maximum(%59, %8) : (vector<2xf32>, vector<2xf32>) -> vector<2xf32>
          %61 = llvm.getelementptr %18[%20] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          llvm.store %60, %61 <alignment = 4> : vector<2xf32>, !llvm.ptr
          llvm.return %0 : i32
        }
      }
    }
  }
  util.func private @__main_memoize_apply(%arg0: !hal.device, %arg1: i64) -> !hal.command_buffer attributes {inlining_policy = #util.inline.never} {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %c0_0 = arith.constant 0 : index
    %c16 = arith.constant 16 : index
    %c8 = arith.constant 8 : index
    cf.br ^bb1
  ^bb1:  // pred: ^bb0
    %c2 = arith.constant 2 : index
    %cmd = hal.command_buffer.create device(%arg0 : !hal.device) mode("None") categories("Transfer|Dispatch") affinity(%arg1) bindings(%c2) : !hal.command_buffer
    %0 = hal.command_buffer.device<%cmd : !hal.command_buffer> : !hal.device
    %exe = hal.executable.lookup device(%0 : !hal.device) executable(@main_dispatch_0) : !hal.executable
    %function_id = hal.executable.lookup.function target(%exe : !hal.executable) function(@main_dispatch_0::@embedded_elf_x86_64::@main_dispatch_0_matmul_1x2x4_f32) : i64
    %c1_1 = arith.constant 1 : index
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%exe : !hal.executable)[%function_id] workgroups([%c1_1, %c1_1, %c1_1]) bindings([
      (%c0 : index)[%c0_0, %c16], 
      (%c1 : index)[%c0_0, %c8]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    hal.command_buffer.finalize<%cmd : !hal.command_buffer>
    util.return %cmd : !hal.command_buffer
  }
  util.global private @__main_memoize_result_0_device_0 : !hal.command_buffer
  util.initializer {
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64 = arith.constant -1 : i64
    %0 = util.call @__main_memoize_apply(%__device_0, %c-1_i64) : (!hal.device, i64) -> !hal.command_buffer
    util.global.store %0, @__main_memoize_result_0_device_0 : !hal.command_buffer
    util.return
  }
  util.func private @__main_memoize_lookup(%arg0: !hal.device, %arg1: i64) -> !hal.command_buffer {
    %__device_0 = util.global.load @__device_0 : !hal.device
    %0 = util.cmp.eq %arg0, %__device_0 : !hal.device
    %1 = scf.if %0 -> (!hal.command_buffer) {
      %__main_memoize_result_0_device_0 = util.global.load @__main_memoize_result_0_device_0 : !hal.command_buffer
      scf.yield %__main_memoize_result_0_device_0 : !hal.command_buffer
    } else {
      %2 = util.null : !hal.command_buffer
      scf.yield %2 : !hal.command_buffer
    }
    util.return %1 : !hal.command_buffer
  }
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %c0 = arith.constant 0 : index
    %c8 = arith.constant 8 : index
    %c16 = arith.constant 16 : index
    %c4 = arith.constant 4 : index
    %c1 = arith.constant 1 : index
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c4]) type(%element_type_f32) encoding(%dense_row_major)
    %buffer = hal.buffer_view.buffer<%arg0 : !hal.buffer_view> : !hal.buffer
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %allocator = hal.device.allocator<%__device_0 : !hal.device> : !hal.allocator
    hal.buffer.assert<%buffer : !hal.buffer> message("tensor") allocator(%allocator : !hal.allocator) minimum_length(%c16) type(DeviceVisible) usage("TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage")
    %memory_types, %buffer_usage = hal.allocator.resolve_memory_properties for(#hal.device.affinity<@__device_0>) lifetime(external) : i32, i32
    %__device_0_0 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64 = arith.constant -1 : i64
    %0 = util.null : !hal.fence
    %fence = hal.fence.create device(%__device_0_0 : !hal.device) flags("None") : !hal.fence
    %c0_i64 = arith.constant 0 : i64
    %transient_buffer = hal.device.queue.alloca<%__device_0_0 : !hal.device> affinity(%c-1_i64) wait(%0) signal(%fence) pool(%c0_i64) type(%memory_types) usage(%buffer_usage) flags("None") : !hal.buffer{%c8}
    %__device_0_1 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_2 = arith.constant -1 : i64
    %c0_3 = arith.constant 0 : index
    %c1_4 = arith.constant 1 : index
    %1 = util.call @__main_memoize_lookup(%__device_0_1, %c-1_i64_2) : (!hal.device, i64) -> !hal.command_buffer
    %fence_5 = hal.fence.create device(%__device_0_1 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.execute.indirect<%__device_0_1 : !hal.device> affinity(%c-1_i64_2) wait(%fence) signal(%fence_5) commands(%1) bindings([
      (%buffer : !hal.buffer)[%c0_3, %c16], 
      (%transient_buffer : !hal.buffer)[%c0_3, %c8]
    ]) flags("None")
    %c-1_i32 = arith.constant -1 : i32
    %status = hal.fence.await until([%fence_5]) timeout_millis(%c-1_i32) flags("None") : i32
    util.status.check_ok %status, "failed to wait on timepoint"
    %dense_row_major_6 = hal.encoding_type<dense_row_major> : i32
    %element_type_f32_7 = hal.element_type<f32> : i32
    %c1_8 = arith.constant 1 : index
    %c2 = arith.constant 2 : index
    %c0_9 = arith.constant 0 : index
    %view = hal.buffer_view.create buffer(%transient_buffer : !hal.buffer)[%c0_9, %c8] shape([%c1_8, %c2]) type(%element_type_f32_7) encoding(%dense_row_major_6) : !hal.buffer_view
    util.return %view : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: the command buffer is recorded once at startup, and executed on every call.
//
// CONCEPT:
//   Recording writes commands into a list. Executing means the device runs that list.
//   A recording can be used again if nothing in it changes between calls. Here only the buffers change,
//   and the recording has slot numbers instead of buffers. With dynamic shapes, IREE records every time.
//
// BEFORE:
//   util.func @main {
//     %cmd = hal.device.memoize { create, dispatch, finalize }   // recording is inside @main
//     hal.device.queue.execute.indirect commands(%cmd)
//   }
//
// AFTER:
//   util.func @__main_memoize_apply { create, dispatch, finalize }    // the recording
//   util.initializer {                                           // runs once at startup
//     %cmd = util.call @__main_memoize_apply()
//     util.global.store %cmd, @__main_memoize_result
//   }
//   util.func @main {
//     %cmd = util.call @__main_memoize_lookup()                  // only gets the stored one
//     hal.device.queue.execute.indirect commands(%cmd)
//   }
//
// WHAT CHANGED:
//   1. The recording moved out of @main into its own function.
//   2. Startup code calls it once and keeps the result in a global.
//   3. @main now only gets the finished command buffer. A later cleanup makes this one global load.
//
// WHY IT CHANGED:
//   - The recorded work is the same on every call. Only the buffers differ.
//   - With 100 calls, it is recorded once instead of 100 times.
