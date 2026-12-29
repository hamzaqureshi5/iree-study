// PASS: ConvertToHAL
// WHAT: KEY. Turns all stream ops in the host code into HAL ops: resources become buffers, 
//       timepoints become fences, and a batch becomes a command buffer that is sent to a queue. 
// WHY: The runtime does not know stream ops. It only knows devices, buffers, command buffers and 
//       fences.

// -----// IR Dump After ConvertToHALPass: iree-hal-conversion ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module {
  util.global private @__device_0 = #device_target_cuda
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
    %1 = hal.device.memoize<%__device_0_1 : !hal.device> affinity(%c-1_i64_2) -> !hal.command_buffer {
      %c2_10 = arith.constant 2 : index
      %cmd = hal.command_buffer.create device(%__device_0_1 : !hal.device) mode("None") categories("Transfer|Dispatch") affinity(%c-1_i64_2) bindings(%c2_10) : !hal.command_buffer
      %2 = hal.command_buffer.device<%cmd : !hal.command_buffer> : !hal.device
      %exe = hal.executable.lookup device(%2 : !hal.device) executable(@main_dispatch_0) : !hal.executable
      %function_id = hal.executable.lookup.function target(%exe : !hal.executable) function(@main_dispatch_0::@cuda_nvptx_fb::@main_dispatch_0_matmul_1x2x4_f32) : i64
      %c1_11 = arith.constant 1 : index
      hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%exe : !hal.executable)[%function_id] workgroups([%c1_11, %c1_11, %c1_11]) bindings([
        (%c0_3 : index)[%c0, %c16], 
        (%c1_4 : index)[%c0, %c8]
      ]) flags("None")
      hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
      hal.command_buffer.finalize<%cmd : !hal.command_buffer>
      hal.return %cmd : !hal.command_buffer
    }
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
// IN SHORT: the host program is rewritten from "what must happen" (stream) to "which runtime calls do it" (HAL).
//
// CONCEPT:
//   HAL (Hardware Abstraction Layer) is one set of objects for every device: buffers, command buffers
//   (a list of work), queues (where work is sent) and fences (a signal for "finished").
//   CPU, CUDA and Vulkan each implement them, so the host code looks the same for all.
//
// BEFORE:
//   %in = stream.tensor.import %arg0
//   %out, %ready = stream.resource.alloca -> {8 bytes}
//   %done = stream.cmd.execute await(%ready) => with(%in, %out) {
//     stream.cmd.dispatch @kernel { ro %in[0 for 16], wo %out[0 for 8] }
//   }
//   stream.timepoint.await %done
//   %result = stream.tensor.export %out
//
// AFTER:
//   %in  = hal.buffer_view.buffer %arg0
//   %out = hal.device.queue.alloca signal(%fence) {8 bytes}
//   %cmd = hal.device.memoize {                                  // record the work
//     %c = hal.command_buffer.create
//     hal.command_buffer.dispatch %c, @kernel, workgroups(1, 1, 1), slot 0: 16 bytes, slot 1: 8 bytes
//     hal.command_buffer.finalize %c
//   }
//   hal.device.queue.execute.indirect wait(%fence) signal(%fence_5) commands(%cmd) bindings(%in, %out)
//   hal.fence.await %fence_5
//   %result = hal.buffer_view.create %out shape(1, 2) f32
//
// WHAT CHANGED:
//   1. Each resource became a hal.buffer.
//   2. Each timepoint became a hal.fence: %ready is %fence, and %done is %fence_5.
//   3. The batch became two parts: record a command buffer, then send it to the device queue.
//   4. The memory ranges (ro, wo) became numbered slots. The real buffers are given when it is sent.
//
// WHY IT CHANGED:
//   - The runtime can only run HAL calls. Each op here is a real function in the runtime.
//   - Recording and sending are separate, so the recorded work can be used again on every call.
