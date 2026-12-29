// PASS: MemoizeDeviceQueries
// WHAT: Moves device queries (questions such as "can this device run this kernel format?") to 
//       startup, and keeps each answer in a global. 
// WHY: The compiled program must check the real machine, but a device property never changes while 
//       it runs. One query is enough.

// -----// IR Dump After MemoizeDeviceQueriesPass: iree-hal-memoize-device-queries ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module {
  util.global private @__device_0 = #device_target_cuda
  util.global private @__device_0_query_0_hal_executable_format_cuda_nvptx_fb_ok : i1
  util.global private @__device_0_query_0_hal_executable_format_cuda_nvptx_fb : i1
  util.initializer {
    %__device_0 = util.global.load @__device_0 : !hal.device
    %ok, %value = hal.device.query<%__device_0 : !hal.device> key("hal.executable.format" :: "cuda-nvptx-fb") : i1, i1 = false
    util.global.store %ok, @__device_0_query_0_hal_executable_format_cuda_nvptx_fb_ok : i1
    util.global.store %value, @__device_0_query_0_hal_executable_format_cuda_nvptx_fb : i1
    util.return
  }
  util.global private @__device_0_executable_0_main_dispatch_0 : !hal.executable
  util.initializer {
    %__device_0 = util.global.load @__device_0 : !hal.device
    %c-1_i64 = arith.constant -1 : i64
    %__device_0_query_0_hal_executable_format_cuda_nvptx_fb_ok = util.global.load @__device_0_query_0_hal_executable_format_cuda_nvptx_fb_ok : i1
    %__device_0_query_0_hal_executable_format_cuda_nvptx_fb = util.global.load @__device_0_query_0_hal_executable_format_cuda_nvptx_fb : i1
    %c-1 = arith.constant -1 : index
    %c0 = arith.constant 0 : index
    %0 = arith.select %__device_0_query_0_hal_executable_format_cuda_nvptx_fb, %c0, %c-1 : index
    %1 = scf.index_switch %0 -> !hal.executable 
    case 0 {
      %executable = hal.executable.create device(%__device_0 : !hal.device) affinity(%c-1_i64) target(@main_dispatch_0::@cuda_nvptx_fb) : !hal.executable
      scf.yield %executable : !hal.executable
    }
    default {
      %c14_i32 = arith.constant 14 : i32
      util.status.check_ok %c14_i32, "HAL device `__device_0` does not support any variant of executable `main_dispatch_0`; available formats: [cuda-nvptx-fb]"
      %2 = util.null : !hal.executable
      scf.yield %2 : !hal.executable
    }
    util.global.store %1, @__device_0_executable_0_main_dispatch_0 : !hal.executable
    util.return
  }
  hal.executable private @main_dispatch_0 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @main_dispatch_0_matmul_1x2x4_f32 ordinal(0) layout(#pipeline_layout) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32>
      builtin.module {
        llvm.mlir.global private constant @__constant_4x2xf32(dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>) {addr_space = 4 : i32, alignment = 64 : i64} : !llvm.array<4 x array<2 x f32>>
        llvm.func @main_dispatch_0_matmul_1x2x4_f32(%arg0: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg1: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef}) attributes {gpu.known_block_size = array<i32: 32, 1, 1>} {
          %0 = llvm.mlir.constant(0 : i32) : i32
          %1 = llvm.mlir.poison : vector<1xf32>
          %2 = llvm.mlir.poison : vector<4xf32>
          %3 = llvm.mlir.constant(64 : i64) : i64
          %4 = llvm.mlir.constant(true) : i1
          %5 = llvm.mlir.addressof @__constant_4x2xf32 : !llvm.ptr<4>
          %6 = llvm.mlir.constant(0.000000e+00 : f32) : f32
          %7 = llvm.mlir.constant(32 : i32) : i32
          %8 = llvm.mlir.constant(2 : i32) : i32
          %9 = llvm.mlir.constant(3 : i64) : i64
          %10 = llvm.mlir.constant(1 : i64) : i64
          %11 = llvm.mlir.constant(0 : i64) : i64
          %12 = llvm.mlir.constant(5.000000e-01 : f32) : f32
          %13 = llvm.mlir.constant(2 : i64) : i64
          %14 = llvm.mlir.constant(4 : i64) : i64
          %15 = nvvm.read.ptx.sreg.tid.x range <i32, 0, 32> : i32
          %16 = llvm.sext %15 : i32 to i64
          llvm.intr.assume %4 ["align"(%arg0, %3 : !llvm.ptr<1>, i64)] : i1
          llvm.intr.assume %4 ["align"(%arg1, %3 : !llvm.ptr<1>, i64)] : i1
          %17 = llvm.trunc %16 : i64 to i32
          llvm.br ^bb1(%17 : i32)
        ^bb1(%18: i32):  // 2 preds: ^bb0, ^bb2
          %19 = llvm.icmp "slt" %18, %8 : i32
          llvm.cond_br %19, ^bb2, ^bb3
        ^bb2:  // pred: ^bb1
          %20 = llvm.zext %18 : i32 to i64
          %21 = llvm.mul %11, %14 : i64
          %22 = llvm.add %21, %11 : i64
          %23 = llvm.getelementptr %arg0[%22] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %24 = llvm.load %23 <alignment = 4> : !llvm.ptr<1> -> vector<4xf32>
          %25 = llvm.mul %11, %13 : i64
          %26 = llvm.add %25, %20 : i64
          %27 = llvm.getelementptr %5[%26] : (!llvm.ptr<4>, i64) -> !llvm.ptr<4>, f32
          %28 = llvm.load %27 <alignment = 4> : !llvm.ptr<4> -> vector<1xf32>
          %29 = llvm.mul %10, %13 : i64
          %30 = llvm.add %29, %20 : i64
          %31 = llvm.getelementptr %5[%30] : (!llvm.ptr<4>, i64) -> !llvm.ptr<4>, f32
          %32 = llvm.load %31 <alignment = 4> : !llvm.ptr<4> -> vector<1xf32>
          %33 = llvm.mul %13, %13 : i64
          %34 = llvm.add %33, %20 : i64
          %35 = llvm.getelementptr %5[%34] : (!llvm.ptr<4>, i64) -> !llvm.ptr<4>, f32
          %36 = llvm.load %35 <alignment = 4> : !llvm.ptr<4> -> vector<1xf32>
          %37 = llvm.mul %9, %13 : i64
          %38 = llvm.add %37, %20 : i64
          %39 = llvm.getelementptr %5[%38] : (!llvm.ptr<4>, i64) -> !llvm.ptr<4>, f32
          %40 = llvm.load %39 <alignment = 4> : !llvm.ptr<4> -> vector<1xf32>
          %41 = llvm.extractelement %28[%11 : i64] : vector<1xf32>
          %42 = llvm.extractelement %32[%11 : i64] : vector<1xf32>
          %43 = llvm.extractelement %36[%11 : i64] : vector<1xf32>
          %44 = llvm.extractelement %40[%11 : i64] : vector<1xf32>
          %45 = llvm.insertelement %41, %2[%11 : i64] : vector<4xf32>
          %46 = llvm.insertelement %42, %45[%10 : i64] : vector<4xf32>
          %47 = llvm.insertelement %43, %46[%13 : i64] : vector<4xf32>
          %48 = llvm.insertelement %44, %47[%9 : i64] : vector<4xf32>
          %49 = llvm.fmul %24, %48 : vector<4xf32>
          %50 = llvm.intr.vector.reduce.fadd(%12, %49) : (f32, vector<4xf32>) -> f32
          %51 = llvm.intr.maximum(%50, %6) : (f32, f32) -> f32
          %52 = llvm.insertelement %51, %1[%0 : i32] : vector<1xf32>
          %53 = llvm.mul %11, %13 : i64
          %54 = llvm.add %53, %20 : i64
          %55 = llvm.getelementptr %arg1[%54] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.store %52, %55 <alignment = 4> : vector<1xf32>, !llvm.ptr<1>
          %56 = llvm.add %18, %7 overflow<nsw> : i32
          llvm.br ^bb1(%56 : i32)
        ^bb3:  // pred: ^bb1
          llvm.return
        }
      }
    }
  }
  util.func private @__main_memoize_apply(%arg0: !hal.device, %arg1: i64) -> !hal.command_buffer attributes {inlining_policy = #util.inline.never} {
    %c2 = arith.constant 2 : index
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %c16 = arith.constant 16 : index
    %c8 = arith.constant 8 : index
    %cmd = hal.command_buffer.create device(%arg0 : !hal.device) mode("None") categories("Transfer|Dispatch") affinity(%arg1) bindings(%c2) : !hal.command_buffer
    %__device_0_executable_0_main_dispatch_0 = util.global.load @__device_0_executable_0_main_dispatch_0 : !hal.executable
    %function_id = hal.executable.lookup.function target(%__device_0_executable_0_main_dispatch_0 : !hal.executable) function(@main_dispatch_0::@cuda_nvptx_fb::@main_dispatch_0_matmul_1x2x4_f32) : i64
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%__device_0_executable_0_main_dispatch_0 : !hal.executable)[%function_id] workgroups([%c1, %c1, %c1]) bindings([
      (%c0 : index)[%c0, %c16], 
      (%c1 : index)[%c0, %c8]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    hal.command_buffer.finalize<%cmd : !hal.command_buffer>
    util.return %cmd : !hal.command_buffer
  }
  util.global private @__main_memoize_result_0_device_0 : !hal.command_buffer
  util.initializer {
    %c-1_i64 = arith.constant -1 : i64
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %0 = util.call @__main_memoize_apply(%__device_0, %c-1_i64) : (!hal.device, i64) -> !hal.command_buffer
    util.global.store %0, @__main_memoize_result_0_device_0 : !hal.command_buffer
    util.return
  }
  util.func private @__main_memoize_lookup(%arg0: !hal.device, %arg1: i64) -> !hal.command_buffer {
    %0 = util.null : !hal.command_buffer
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %1 = util.cmp.eq %arg0, %__device_0 : !hal.device
    %2 = scf.if %1 -> (!hal.command_buffer) {
      %__main_memoize_result_0_device_0 = util.global.load immutable @__main_memoize_result_0_device_0 : !hal.command_buffer
      scf.yield %__main_memoize_result_0_device_0 : !hal.command_buffer
    } else {
      scf.yield %0 : !hal.command_buffer
    }
    util.return %2 : !hal.command_buffer
  }
  util.func public @main(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<1x4xf32>) -> (%output0: tensor<1x2xf32>)"}} {
    %c1 = arith.constant 1 : index
    %c4 = arith.constant 4 : index
    %c16 = arith.constant 16 : index
    %c8 = arith.constant 8 : index
    %c0 = arith.constant 0 : index
    %c-1_i64 = arith.constant -1 : i64
    %0 = util.null : !hal.fence
    %c0_i64 = arith.constant 0 : i64
    %c-1_i32 = arith.constant -1 : i32
    %c2 = arith.constant 2 : index
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c4]) type(%element_type_f32) encoding(%dense_row_major)
    %buffer = hal.buffer_view.buffer<%arg0 : !hal.buffer_view> : !hal.buffer
    %allocator = hal.device.allocator<%__device_0 : !hal.device> : !hal.allocator
    hal.buffer.assert<%buffer : !hal.buffer> message("tensor") allocator(%allocator : !hal.allocator) minimum_length(%c16) type(DeviceVisible) usage("TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage")
    %memory_type = hal.memory_type<"DeviceVisible|DeviceLocal"> : i32
    %buffer_usage = hal.buffer_usage<"TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage"> : i32
    %fence = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    %transient_buffer = hal.device.queue.alloca<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%0) signal(%fence) pool(%c0_i64) type(%memory_type) usage(%buffer_usage) flags("None") : !hal.buffer{%c8}
    %1 = util.call @__main_memoize_lookup(%__device_0, %c-1_i64) : (!hal.device, i64) -> !hal.command_buffer
    %fence_0 = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.execute.indirect<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%fence) signal(%fence_0) commands(%1) bindings([
      (%buffer : !hal.buffer)[%c0, %c16], 
      (%transient_buffer : !hal.buffer)[%c0, %c8]
    ]) flags("None")
    %status = hal.fence.await until([%fence_0]) timeout_millis(%c-1_i32) flags("None") : i32
    util.status.check_ok %status, "failed to wait on timepoint"
    %view = hal.buffer_view.create buffer(%transient_buffer : !hal.buffer)[%c0, %c8] shape([%c1, %c2]) type(%element_type_f32) encoding(%dense_row_major) : !hal.buffer_view
    util.return %view : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: device properties are read once at startup, and the program uses the stored answers.
//
// CONCEPT:
//   The compiler does not know the exact machine, so the program asks the device some questions itself,
//   such as "can you run embedded-elf-x86_64 kernels?". This is a device query.
//   The answer never changes, but every kernel would ask again. So it is asked once and stored.
//   Storing an answer to use it again is called memoization.
//
// BEFORE:
//   %ok = hal.device.query %device "can you run embedded-elf-x86_64?"
//
// AFTER:
//   util.initializer {
//     %a = hal.device.query %device "can you run embedded-elf-x86_64?"
//     util.global.store %a, @query_0
//   }
//   %ok = util.global.load @query_0
//
// WHAT CHANGED:
//   1. The question moved to startup, and its answer is kept in a global.
//   2. The place that asked now loads the answer.
//
// WHY IT CHANGED:
//   - The answer never changes while the program runs, so asking again is wasted work.
