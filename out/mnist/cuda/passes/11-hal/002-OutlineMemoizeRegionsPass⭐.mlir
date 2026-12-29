// PASS: OutlineMemoizeRegions
// WHAT: KEY. Moves the recording of the command buffer out of the function and into startup code. 
//       The result is kept in a global. 
// WHY: The recorded work is the same on every call, so recording it once is enough.

// -----// IR Dump After OutlineMemoizeRegionsPass: iree-hal-outline-memoize-regions ('builtin.module' operation) //----- //
#composite_of_407040b = #util.composite<407040xi8, [
    dense_resource<__elided__> : tensor<128x10xf32>,
    dense_resource<__elided__> : tensor<128xf32>,
    dense_resource<__elided__> : tensor<784x128xf32>,
]>
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, ReadOnly>, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#pipeline_layout1 = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module {
  util.global private @__device_0 = #device_target_cuda
  util.global private @__constant_tensor_128x10xf32 : !hal.buffer
  util.initializer {
    %c0 = arith.constant 0 : index
    %c0_i64 = arith.constant 0 : i64
    %0 = util.null : !hal.fence
    %buffer_cst = util.buffer.constant <alignment = 64> : !util.buffer = #composite_of_407040b
    %c407040 = arith.constant 407040 : index
    %buffer_usage = hal.buffer_usage<"TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage|SharingImmutable"> : i32
    %memory_type = hal.memory_type<"DeviceVisible|DeviceLocal"> : i32
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64 = arith.constant -1 : i64
    %allocator = hal.device.allocator<%__device_0 : !hal.device> : !hal.allocator
    %did_import, %mapped = hal.allocator.import<%allocator : !hal.allocator> source(%buffer_cst : !util.buffer)[%c0, %c407040] affinity(%c-1_i64) type(%memory_type) usage(%buffer_usage) : i1, !hal.buffer
    cf.cond_br %did_import, ^bb2(%0, %mapped : !hal.fence, !hal.buffer), ^bb1
  ^bb1:  // pred: ^bb0
    %memory_types, %buffer_usage_0 = hal.allocator.resolve_memory_properties for(#hal.device.affinity<@__device_0>) lifetime(constant) : i32, i32
    %__device_0_1 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_2 = arith.constant -1 : i64
    %allocator_3 = hal.device.allocator<%__device_0_1 : !hal.device> : !hal.allocator
    %buffer = hal.allocator.allocate<%allocator_3 : !hal.allocator> affinity(%c-1_i64_2) type(%memory_types) usage(%buffer_usage_0) : !hal.buffer{%c407040}
    %__device_0_4 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_5 = arith.constant -1 : i64
    %c0_i32 = arith.constant 0 : i32
    %memory_file = hal.ex.file.from_memory device(%__device_0_4 : !hal.device) affinity(%c-1_i64_5) access(Read) buffer(%buffer_cst : !util.buffer)[%c0 for %c407040] flags(%c0_i32) : !hal.file
    %__device_0_6 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_7 = arith.constant -1 : i64
    %fence = hal.fence.create device(%__device_0_6 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.read<%__device_0_6 : !hal.device> affinity(%c-1_i64_7) wait(%0) signal(%fence) source(%memory_file : !hal.file)[%c0_i64] target(%buffer : !hal.buffer)[%c0] length(%c407040) flags("None")
    cf.br ^bb2(%fence, %buffer : !hal.fence, !hal.buffer)
  ^bb2(%1: !hal.fence, %2: !hal.buffer):  // 2 preds: ^bb0, ^bb1
    %c-1_i32 = arith.constant -1 : i32
    %status = hal.fence.await until([%1]) timeout_millis(%c-1_i32) flags("None") : i32
    util.status.check_ok %status, "failed to wait on timepoint"
    util.global.store %2, @__constant_tensor_128x10xf32 : !hal.buffer
    util.return
  }
  hal.executable private @predict_dispatch_0 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_0_vecmat_128x784_f32 ordinal(0) layout(#pipeline_layout) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32>
      builtin.module {
        llvm.func @predict_dispatch_0_vecmat_128x784_f32(%arg0: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg1: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg2: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef}) attributes {gpu.known_block_size = array<i32: 32, 1, 1>} {
          %0 = llvm.mlir.poison : vector<1xf32>
          %1 = llvm.mlir.constant(3 : i64) : i64
          %2 = llvm.mlir.constant(2 : i64) : i64
          %3 = llvm.mlir.poison : vector<4xf32>
          %4 = llvm.mlir.constant(128 : i64) : i64
          %5 = llvm.mlir.constant(8 : i64) : i64
          %6 = llvm.mlir.constant(32 : i64) : i64
          %7 = llvm.mlir.constant(64 : i64) : i64
          %8 = llvm.mlir.constant(true) : i1
          %9 = llvm.mlir.constant(1 : i64) : i64
          %10 = llvm.mlir.constant(3 : i32) : i32
          %11 = llvm.mlir.constant(2 : i32) : i32
          %12 = llvm.mlir.constant(1 : i32) : i32
          %13 = llvm.mlir.constant(4 : i32) : i32
          %14 = llvm.mlir.constant(784 : i32) : i32
          %15 = llvm.mlir.constant(0 : i32) : i32
          %16 = llvm.mlir.constant(32 : i32) : i32
          %17 = llvm.mlir.constant(5120 : i64) : i64
          %18 = llvm.mlir.constant(5632 : i64) : i64
          %19 = llvm.mlir.constant(0 : i64) : i64
          %20 = llvm.mlir.constant(dense<0.000000e+00> : vector<1xf32>) : vector<1xf32>
          %21 = nvvm.read.ptx.sreg.tid.x range <i32, 0, 32> : i32
          %22 = llvm.sext %21 : i32 to i64
          llvm.intr.assume %8 ["align"(%arg0, %7 : !llvm.ptr<1>, i64)] : i1
          %23 = llvm.mul %18, %5 : i64
          %24 = llvm.udiv %23, %6 : i64
          %25 = llvm.getelementptr %arg1[%24] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.intr.assume %8 ["align"(%25, %7 : !llvm.ptr<1>, i64)] : i1
          %26 = llvm.mul %17, %5 : i64
          %27 = llvm.udiv %26, %6 : i64
          %28 = llvm.getelementptr %arg1[%27] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.intr.assume %8 ["align"(%28, %7 : !llvm.ptr<1>, i64)] : i1
          llvm.intr.assume %8 ["align"(%arg2, %7 : !llvm.ptr<1>, i64)] : i1
          %29 = nvvm.read.ptx.sreg.ctaid.x range <i32, 0, 4> : i32
          %30 = llvm.sext %29 : i32 to i64
          %31 = llvm.trunc %30 : i64 to i32
          %32 = llvm.mul %31, %16 overflow<nsw> : i32
          %33 = llvm.trunc %22 : i64 to i32
          %34 = llvm.add %33, %32 : i32
          %35 = llvm.zext %34 : i32 to i64
          llvm.br ^bb1(%15, %20 : i32, vector<1xf32>)
        ^bb1(%36: i32, %37: vector<1xf32>):  // 2 preds: ^bb0, ^bb2
          %38 = llvm.icmp "slt" %36, %14 : i32
          llvm.cond_br %38, ^bb2, ^bb3
        ^bb2:  // pred: ^bb1
          %39 = llvm.zext %36 : i32 to i64
          %40 = llvm.getelementptr %arg0[%39] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %41 = llvm.load %40 <alignment = 4> : !llvm.ptr<1> -> vector<4xf32>
          %42 = llvm.getelementptr %arg1[%24] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %43 = llvm.mul %39, %4 : i64
          %44 = llvm.add %43, %35 : i64
          %45 = llvm.getelementptr %42[%44] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %46 = llvm.load %45 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %47 = llvm.add %36, %12 overflow<nsw> : i32
          %48 = llvm.zext %47 : i32 to i64
          %49 = llvm.getelementptr %arg1[%24] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %50 = llvm.mul %48, %4 : i64
          %51 = llvm.add %50, %35 : i64
          %52 = llvm.getelementptr %49[%51] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %53 = llvm.load %52 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %54 = llvm.add %36, %11 overflow<nsw> : i32
          %55 = llvm.zext %54 : i32 to i64
          %56 = llvm.getelementptr %arg1[%24] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %57 = llvm.mul %55, %4 : i64
          %58 = llvm.add %57, %35 : i64
          %59 = llvm.getelementptr %56[%58] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %60 = llvm.load %59 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %61 = llvm.add %36, %10 overflow<nsw> : i32
          %62 = llvm.zext %61 : i32 to i64
          %63 = llvm.getelementptr %arg1[%24] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %64 = llvm.mul %62, %4 : i64
          %65 = llvm.add %64, %35 : i64
          %66 = llvm.getelementptr %63[%65] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %67 = llvm.load %66 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %68 = llvm.extractelement %46[%19 : i64] : vector<1xf32>
          %69 = llvm.extractelement %53[%19 : i64] : vector<1xf32>
          %70 = llvm.extractelement %60[%19 : i64] : vector<1xf32>
          %71 = llvm.extractelement %67[%19 : i64] : vector<1xf32>
          %72 = llvm.insertelement %68, %3[%19 : i64] : vector<4xf32>
          %73 = llvm.insertelement %69, %72[%9 : i64] : vector<4xf32>
          %74 = llvm.insertelement %70, %73[%2 : i64] : vector<4xf32>
          %75 = llvm.insertelement %71, %74[%1 : i64] : vector<4xf32>
          %76 = llvm.extractelement %37[%19 : i64] : vector<1xf32>
          %77 = llvm.fmul %41, %75 : vector<4xf32>
          %78 = llvm.intr.vector.reduce.fadd(%76, %77) : (f32, vector<4xf32>) -> f32
          %79 = llvm.insertelement %78, %0[%15 : i32] : vector<1xf32>
          %80 = llvm.add %36, %13 overflow<nsw> : i32
          llvm.br ^bb1(%80, %79 : i32, vector<1xf32>)
        ^bb3:  // pred: ^bb1
          %81 = llvm.getelementptr %arg1[%27] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %82 = llvm.getelementptr %81[%35] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %83 = llvm.load %82 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %84 = llvm.fadd %37, %83 : vector<1xf32>
          %85 = llvm.intr.maximum(%84, %20) : (vector<1xf32>, vector<1xf32>) -> vector<1xf32>
          %86 = llvm.getelementptr %arg2[%35] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.store %85, %86 <alignment = 4> : vector<1xf32>, !llvm.ptr<1>
          llvm.return
        }
      }
    }
  }
  hal.executable private @predict_dispatch_1 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_1_vecmat_10x128_f32 ordinal(0) layout(#pipeline_layout) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32>
      builtin.module {
        llvm.mlir.global private constant @__constant_10xf32(dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>) {addr_space = 4 : i32, alignment = 64 : i64} : !llvm.array<10 x f32>
        llvm.func @predict_dispatch_1_vecmat_10x128_f32(%arg0: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg1: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg2: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef}) attributes {gpu.known_block_size = array<i32: 32, 1, 1>} {
          %0 = llvm.mlir.poison : vector<1xf32>
          %1 = llvm.mlir.constant(3 : i64) : i64
          %2 = llvm.mlir.constant(2 : i64) : i64
          %3 = llvm.mlir.poison : vector<4xf32>
          %4 = llvm.mlir.constant(8 : i64) : i64
          %5 = llvm.mlir.constant(32 : i64) : i64
          %6 = llvm.mlir.constant(64 : i64) : i64
          %7 = llvm.mlir.constant(true) : i1
          %8 = llvm.mlir.addressof @__constant_10xf32 : !llvm.ptr<4>
          %9 = llvm.mlir.constant(3 : i32) : i32
          %10 = llvm.mlir.constant(2 : i32) : i32
          %11 = llvm.mlir.constant(1 : i32) : i32
          %12 = llvm.mlir.constant(4 : i32) : i32
          %13 = llvm.mlir.constant(128 : i32) : i32
          %14 = llvm.mlir.constant(0 : i32) : i32
          %15 = llvm.mlir.constant(32 : i32) : i32
          %16 = llvm.mlir.constant(10 : i32) : i32
          %17 = llvm.mlir.constant(512 : i64) : i64
          %18 = llvm.mlir.constant(0 : i64) : i64
          %19 = llvm.mlir.constant(dense<0.000000e+00> : vector<1xf32>) : vector<1xf32>
          %20 = llvm.mlir.constant(10 : i64) : i64
          %21 = llvm.mlir.constant(1 : i64) : i64
          %22 = nvvm.read.ptx.sreg.tid.x range <i32, 0, 32> : i32
          %23 = llvm.sext %22 : i32 to i64
          llvm.intr.assume %7 ["align"(%arg0, %6 : !llvm.ptr<1>, i64)] : i1
          llvm.intr.assume %7 ["align"(%arg1, %6 : !llvm.ptr<1>, i64)] : i1
          %24 = llvm.mul %17, %4 : i64
          %25 = llvm.udiv %24, %5 : i64
          %26 = llvm.getelementptr %arg2[%25] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.intr.assume %7 ["align"(%26, %6 : !llvm.ptr<1>, i64)] : i1
          %27 = llvm.trunc %23 : i64 to i32
          llvm.br ^bb1(%27 : i32)
        ^bb1(%28: i32):  // 2 preds: ^bb0, ^bb5
          %29 = llvm.icmp "slt" %28, %16 : i32
          llvm.cond_br %29, ^bb2, ^bb6
        ^bb2:  // pred: ^bb1
          %30 = llvm.zext %28 : i32 to i64
          llvm.br ^bb3(%14, %19 : i32, vector<1xf32>)
        ^bb3(%31: i32, %32: vector<1xf32>):  // 2 preds: ^bb2, ^bb4
          %33 = llvm.icmp "slt" %31, %13 : i32
          llvm.cond_br %33, ^bb4, ^bb5
        ^bb4:  // pred: ^bb3
          %34 = llvm.zext %31 : i32 to i64
          %35 = llvm.getelementptr %arg0[%34] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %36 = llvm.load %35 <alignment = 4> : !llvm.ptr<1> -> vector<4xf32>
          %37 = llvm.mul %34, %20 : i64
          %38 = llvm.add %37, %30 : i64
          %39 = llvm.getelementptr %arg1[%38] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %40 = llvm.load %39 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %41 = llvm.add %31, %11 overflow<nsw> : i32
          %42 = llvm.zext %41 : i32 to i64
          %43 = llvm.mul %42, %20 : i64
          %44 = llvm.add %43, %30 : i64
          %45 = llvm.getelementptr %arg1[%44] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %46 = llvm.load %45 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %47 = llvm.add %31, %10 overflow<nsw> : i32
          %48 = llvm.zext %47 : i32 to i64
          %49 = llvm.mul %48, %20 : i64
          %50 = llvm.add %49, %30 : i64
          %51 = llvm.getelementptr %arg1[%50] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %52 = llvm.load %51 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %53 = llvm.add %31, %9 overflow<nsw> : i32
          %54 = llvm.zext %53 : i32 to i64
          %55 = llvm.mul %54, %20 : i64
          %56 = llvm.add %55, %30 : i64
          %57 = llvm.getelementptr %arg1[%56] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %58 = llvm.load %57 <alignment = 4> : !llvm.ptr<1> -> vector<1xf32>
          %59 = llvm.extractelement %40[%18 : i64] : vector<1xf32>
          %60 = llvm.extractelement %46[%18 : i64] : vector<1xf32>
          %61 = llvm.extractelement %52[%18 : i64] : vector<1xf32>
          %62 = llvm.extractelement %58[%18 : i64] : vector<1xf32>
          %63 = llvm.insertelement %59, %3[%18 : i64] : vector<4xf32>
          %64 = llvm.insertelement %60, %63[%21 : i64] : vector<4xf32>
          %65 = llvm.insertelement %61, %64[%2 : i64] : vector<4xf32>
          %66 = llvm.insertelement %62, %65[%1 : i64] : vector<4xf32>
          %67 = llvm.extractelement %32[%18 : i64] : vector<1xf32>
          %68 = llvm.fmul %36, %66 : vector<4xf32>
          %69 = llvm.intr.vector.reduce.fadd(%67, %68) : (f32, vector<4xf32>) -> f32
          %70 = llvm.insertelement %69, %0[%14 : i32] : vector<1xf32>
          %71 = llvm.add %31, %12 overflow<nsw> : i32
          llvm.br ^bb3(%71, %70 : i32, vector<1xf32>)
        ^bb5:  // pred: ^bb3
          %72 = llvm.getelementptr %8[%30] : (!llvm.ptr<4>, i64) -> !llvm.ptr<4>, f32
          %73 = llvm.load %72 <alignment = 4> : !llvm.ptr<4> -> vector<1xf32>
          %74 = llvm.fadd %32, %73 : vector<1xf32>
          %75 = llvm.getelementptr %arg2[%25] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %76 = llvm.getelementptr %75[%30] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.store %74, %76 <alignment = 4> : vector<1xf32>, !llvm.ptr<1>
          %77 = llvm.add %28, %15 overflow<nsw> : i32
          llvm.br ^bb1(%77 : i32)
        ^bb6:  // pred: ^bb1
          llvm.return
        }
      }
    }
  }
  hal.executable private @predict_dispatch_2 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store ordinal(0) layout(#pipeline_layout1) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32, workgroup_local_memory = 12>
      builtin.module {
        llvm.mlir.global external @__dynamic_shared_memory__() {addr_space = 3 : i32, alignment = 16 : i64} : !llvm.array<0 x i8>
        llvm.mlir.global private @__shared_memory__() {addr_space = 3 : i32, alignment = 4 : i64} : !llvm.array<3 x f32>
        llvm.func @__nv_fmaf(f32, f32, f32) -> f32
        llvm.func @__nv_floorf(f32) -> f32
        llvm.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%arg0: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg1: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef}) attributes {gpu.known_block_size = array<i32: 32, 1, 1>} {
          %0 = llvm.mlir.constant(9 : i64) : i64
          %1 = llvm.mlir.constant(7 : i64) : i64
          %2 = llvm.mlir.constant(6 : i64) : i64
          %3 = llvm.mlir.constant(5 : i64) : i64
          %4 = llvm.mlir.constant(4 : i64) : i64
          %5 = llvm.mlir.constant(2 : i64) : i64
          %6 = llvm.mlir.poison : vector<10xf32>
          %7 = llvm.mlir.poison : vector<2xf32>
          %8 = llvm.mlir.poison : vector<1xf32>
          %9 = llvm.mlir.constant(64 : i64) : i64
          %10 = llvm.mlir.constant(true) : i1
          %11 = llvm.mlir.constant(10 : i64) : i64
          %12 = llvm.mlir.constant(8 : i64) : i64
          %13 = llvm.mlir.constant(32 : i64) : i64
          %14 = llvm.mlir.addressof @__dynamic_shared_memory__ : !llvm.ptr<3>
          %15 = llvm.mlir.constant(0 : i64) : i64
          %16 = llvm.mlir.constant(0 : i64) : i64
          %17 = llvm.getelementptr %14[%15, %16] : (!llvm.ptr<3>, i64, i64) -> !llvm.ptr<3>, !llvm.array<0 x i8>
          %18 = llvm.mlir.constant(dense<0.000000e+00> : vector<1xf32>) : vector<1xf32>
          %19 = llvm.mlir.constant(512 : i64) : i64
          %20 = llvm.mlir.constant(0 : i64) : i64
          %21 = llvm.mlir.constant(-3.40282347E+38 : f32) : f32
          %22 = llvm.mlir.constant(1 : i32) : i32
          %23 = llvm.mlir.constant(32 : i32) : i32
          %24 = llvm.mlir.constant(0 : i32) : i32
          %25 = llvm.mlir.constant(10 : i32) : i32
          %26 = llvm.mlir.constant(2 : i32) : i32
          %27 = llvm.mlir.constant(dense<5.000000e-01> : vector<2xf32>) : vector<2xf32>
          %28 = llvm.mlir.constant(dense<1.000000e+00> : vector<2xf32>) : vector<2xf32>
          %29 = llvm.mlir.constant(dense<1.44269502> : vector<2xf32>) : vector<2xf32>
          %30 = llvm.mlir.constant(dense<-0.693359375> : vector<2xf32>) : vector<2xf32>
          %31 = llvm.mlir.constant(dense<2.12194442E-4> : vector<2xf32>) : vector<2xf32>
          %32 = llvm.mlir.constant(dense<1.98756912E-4> : vector<2xf32>) : vector<2xf32>
          %33 = llvm.mlir.constant(dense<0.00139819994> : vector<2xf32>) : vector<2xf32>
          %34 = llvm.mlir.constant(dense<0.00833345205> : vector<2xf32>) : vector<2xf32>
          %35 = llvm.mlir.constant(dense<0.0416657962> : vector<2xf32>) : vector<2xf32>
          %36 = llvm.mlir.constant(dense<0.166666657> : vector<2xf32>) : vector<2xf32>
          %37 = llvm.mlir.constant(dense<-8.780000e+01> : vector<2xf32>) : vector<2xf32>
          %38 = llvm.mlir.constant(dense<8.880000e+01> : vector<2xf32>) : vector<2xf32>
          %39 = llvm.mlir.constant(dense<-1.270000e+02> : vector<2xf32>) : vector<2xf32>
          %40 = llvm.mlir.constant(dense<1.270000e+02> : vector<2xf32>) : vector<2xf32>
          %41 = llvm.mlir.constant(dense<23> : vector<2xi32>) : vector<2xi32>
          %42 = llvm.mlir.constant(dense<127> : vector<2xi32>) : vector<2xi32>
          %43 = llvm.mlir.constant(dense<5.000000e-01> : vector<10xf32>) : vector<10xf32>
          %44 = llvm.mlir.constant(dense<1.000000e+00> : vector<10xf32>) : vector<10xf32>
          %45 = llvm.mlir.constant(dense<1.44269502> : vector<10xf32>) : vector<10xf32>
          %46 = llvm.mlir.constant(dense<-0.693359375> : vector<10xf32>) : vector<10xf32>
          %47 = llvm.mlir.constant(dense<2.12194442E-4> : vector<10xf32>) : vector<10xf32>
          %48 = llvm.mlir.constant(dense<1.98756912E-4> : vector<10xf32>) : vector<10xf32>
          %49 = llvm.mlir.constant(dense<0.00139819994> : vector<10xf32>) : vector<10xf32>
          %50 = llvm.mlir.constant(dense<0.00833345205> : vector<10xf32>) : vector<10xf32>
          %51 = llvm.mlir.constant(dense<0.0416657962> : vector<10xf32>) : vector<10xf32>
          %52 = llvm.mlir.constant(dense<0.166666657> : vector<10xf32>) : vector<10xf32>
          %53 = llvm.mlir.constant(dense<-8.780000e+01> : vector<10xf32>) : vector<10xf32>
          %54 = llvm.mlir.constant(dense<8.880000e+01> : vector<10xf32>) : vector<10xf32>
          %55 = llvm.mlir.constant(dense<-1.270000e+02> : vector<10xf32>) : vector<10xf32>
          %56 = llvm.mlir.constant(dense<1.270000e+02> : vector<10xf32>) : vector<10xf32>
          %57 = llvm.mlir.constant(dense<23> : vector<10xi32>) : vector<10xi32>
          %58 = llvm.mlir.constant(dense<127> : vector<10xi32>) : vector<10xi32>
          %59 = llvm.mlir.constant(3 : i64) : i64
          %60 = llvm.mlir.constant(1 : i64) : i64
          %61 = nvvm.read.ptx.sreg.tid.x range <i32, 0, 32> : i32
          %62 = llvm.sext %61 : i32 to i64
          %63 = llvm.mul %19, %12 : i64
          %64 = llvm.udiv %63, %13 : i64
          %65 = llvm.getelementptr %arg0[%64] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.intr.assume %10 ["align"(%65, %9 : !llvm.ptr<1>, i64)] : i1
          llvm.intr.assume %10 ["align"(%arg1, %9 : !llvm.ptr<1>, i64)] : i1
          %66 = llvm.trunc %62 : i64 to i32
          llvm.br ^bb1(%66 : i32)
        ^bb1(%67: i32):  // 2 preds: ^bb0, ^bb2
          %68 = llvm.icmp "slt" %67, %22 : i32
          llvm.cond_br %68, ^bb2, ^bb3
        ^bb2:  // pred: ^bb1
          %69 = llvm.getelementptr %arg0[%64] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %70 = llvm.mul %20, %11 : i64
          %71 = llvm.add %70, %20 : i64
          %72 = llvm.getelementptr %69[%71] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %73 = llvm.load %72 <alignment = 4> : !llvm.ptr<1> -> vector<10xf32>
          %74 = llvm.intr.vector.reduce.fmax(%73) : (vector<10xf32>) -> f32
          %75 = llvm.intr.maxnum(%74, %21) : (f32, f32) -> f32
          %76 = llvm.insertelement %75, %8[%24 : i32] : vector<1xf32>
          llvm.store %76, %17 <alignment = 4> : vector<1xf32>, !llvm.ptr<3>
          %77 = llvm.add %67, %23 overflow<nsw> : i32
          llvm.br ^bb1(%77 : i32)
        ^bb3:  // pred: ^bb1
          nvvm.barrier
          llvm.br ^bb4(%66 : i32)
        ^bb4(%78: i32):  // 2 preds: ^bb3, ^bb8
          %79 = llvm.icmp "slt" %78, %22 : i32
          llvm.cond_br %79, ^bb5, ^bb9
        ^bb5:  // pred: ^bb4
          %80 = llvm.load %17 <alignment = 4> : !llvm.ptr<3> -> vector<1xf32>
          %81 = llvm.extractelement %80[%20 : i64] : vector<1xf32>
          %82 = llvm.insertelement %81, %7[%24 : i32] : vector<2xf32>
          %83 = llvm.shufflevector %82, %7 [0, 0] : vector<2xf32> 
          llvm.br ^bb6(%24, %18 : i32, vector<1xf32>)
        ^bb6(%84: i32, %85: vector<1xf32>):  // 2 preds: ^bb5, ^bb7
          %86 = llvm.icmp "slt" %84, %25 : i32
          llvm.cond_br %86, ^bb7, ^bb8
        ^bb7:  // pred: ^bb6
          %87 = llvm.zext %84 : i32 to i64
          %88 = llvm.getelementptr %arg0[%64] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %89 = llvm.mul %20, %11 : i64
          %90 = llvm.add %89, %87 : i64
          %91 = llvm.getelementptr %88[%90] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %92 = llvm.load %91 <alignment = 4> : !llvm.ptr<1> -> vector<2xf32>
          %93 = llvm.fsub %92, %83 : vector<2xf32>
          %94 = llvm.fcmp "uge" %93, %37 : vector<2xf32>
          %95 = llvm.select %94, %93, %37 : vector<2xi1>, vector<2xf32>
          %96 = llvm.fcmp "ule" %95, %38 : vector<2xf32>
          %97 = llvm.select %96, %95, %38 : vector<2xi1>, vector<2xf32>
          %98 = llvm.extractelement %97[%20 : i64] : vector<2xf32>
          %99 = llvm.extractelement %29[%20 : i64] : vector<2xf32>
          %100 = llvm.extractelement %27[%20 : i64] : vector<2xf32>
          %101 = llvm.call @__nv_fmaf(%98, %99, %100) : (f32, f32, f32) -> f32
          %102 = llvm.insertelement %101, %7[%20 : i64] : vector<2xf32>
          %103 = llvm.extractelement %97[%60 : i64] : vector<2xf32>
          %104 = llvm.extractelement %29[%60 : i64] : vector<2xf32>
          %105 = llvm.extractelement %27[%60 : i64] : vector<2xf32>
          %106 = llvm.call @__nv_fmaf(%103, %104, %105) : (f32, f32, f32) -> f32
          %107 = llvm.insertelement %106, %102[%60 : i64] : vector<2xf32>
          %108 = llvm.extractelement %107[%20 : i64] : vector<2xf32>
          %109 = llvm.call @__nv_floorf(%108) : (f32) -> f32
          %110 = llvm.insertelement %109, %7[%20 : i64] : vector<2xf32>
          %111 = llvm.extractelement %107[%60 : i64] : vector<2xf32>
          %112 = llvm.call @__nv_floorf(%111) : (f32) -> f32
          %113 = llvm.insertelement %112, %110[%60 : i64] : vector<2xf32>
          %114 = llvm.fcmp "uge" %113, %39 : vector<2xf32>
          %115 = llvm.select %114, %113, %39 : vector<2xi1>, vector<2xf32>
          %116 = llvm.fcmp "ule" %115, %40 : vector<2xf32>
          %117 = llvm.select %116, %115, %40 : vector<2xi1>, vector<2xf32>
          %118 = llvm.extractelement %30[%20 : i64] : vector<2xf32>
          %119 = llvm.extractelement %117[%20 : i64] : vector<2xf32>
          %120 = llvm.extractelement %97[%20 : i64] : vector<2xf32>
          %121 = llvm.call @__nv_fmaf(%118, %119, %120) : (f32, f32, f32) -> f32
          %122 = llvm.insertelement %121, %7[%20 : i64] : vector<2xf32>
          %123 = llvm.extractelement %30[%60 : i64] : vector<2xf32>
          %124 = llvm.extractelement %117[%60 : i64] : vector<2xf32>
          %125 = llvm.extractelement %97[%60 : i64] : vector<2xf32>
          %126 = llvm.call @__nv_fmaf(%123, %124, %125) : (f32, f32, f32) -> f32
          %127 = llvm.insertelement %126, %122[%60 : i64] : vector<2xf32>
          %128 = llvm.extractelement %31[%20 : i64] : vector<2xf32>
          %129 = llvm.extractelement %117[%20 : i64] : vector<2xf32>
          %130 = llvm.extractelement %127[%20 : i64] : vector<2xf32>
          %131 = llvm.call @__nv_fmaf(%128, %129, %130) : (f32, f32, f32) -> f32
          %132 = llvm.insertelement %131, %7[%20 : i64] : vector<2xf32>
          %133 = llvm.extractelement %31[%60 : i64] : vector<2xf32>
          %134 = llvm.extractelement %117[%60 : i64] : vector<2xf32>
          %135 = llvm.extractelement %127[%60 : i64] : vector<2xf32>
          %136 = llvm.call @__nv_fmaf(%133, %134, %135) : (f32, f32, f32) -> f32
          %137 = llvm.insertelement %136, %132[%60 : i64] : vector<2xf32>
          %138 = llvm.extractelement %137[%20 : i64] : vector<2xf32>
          %139 = llvm.extractelement %32[%20 : i64] : vector<2xf32>
          %140 = llvm.extractelement %33[%20 : i64] : vector<2xf32>
          %141 = llvm.call @__nv_fmaf(%138, %139, %140) : (f32, f32, f32) -> f32
          %142 = llvm.insertelement %141, %7[%20 : i64] : vector<2xf32>
          %143 = llvm.extractelement %137[%60 : i64] : vector<2xf32>
          %144 = llvm.extractelement %32[%60 : i64] : vector<2xf32>
          %145 = llvm.extractelement %33[%60 : i64] : vector<2xf32>
          %146 = llvm.call @__nv_fmaf(%143, %144, %145) : (f32, f32, f32) -> f32
          %147 = llvm.insertelement %146, %142[%60 : i64] : vector<2xf32>
          %148 = llvm.extractelement %147[%20 : i64] : vector<2xf32>
          %149 = llvm.extractelement %137[%20 : i64] : vector<2xf32>
          %150 = llvm.extractelement %34[%20 : i64] : vector<2xf32>
          %151 = llvm.call @__nv_fmaf(%148, %149, %150) : (f32, f32, f32) -> f32
          %152 = llvm.insertelement %151, %7[%20 : i64] : vector<2xf32>
          %153 = llvm.extractelement %147[%60 : i64] : vector<2xf32>
          %154 = llvm.extractelement %137[%60 : i64] : vector<2xf32>
          %155 = llvm.extractelement %34[%60 : i64] : vector<2xf32>
          %156 = llvm.call @__nv_fmaf(%153, %154, %155) : (f32, f32, f32) -> f32
          %157 = llvm.insertelement %156, %152[%60 : i64] : vector<2xf32>
          %158 = llvm.extractelement %157[%20 : i64] : vector<2xf32>
          %159 = llvm.extractelement %137[%20 : i64] : vector<2xf32>
          %160 = llvm.extractelement %35[%20 : i64] : vector<2xf32>
          %161 = llvm.call @__nv_fmaf(%158, %159, %160) : (f32, f32, f32) -> f32
          %162 = llvm.insertelement %161, %7[%20 : i64] : vector<2xf32>
          %163 = llvm.extractelement %157[%60 : i64] : vector<2xf32>
          %164 = llvm.extractelement %137[%60 : i64] : vector<2xf32>
          %165 = llvm.extractelement %35[%60 : i64] : vector<2xf32>
          %166 = llvm.call @__nv_fmaf(%163, %164, %165) : (f32, f32, f32) -> f32
          %167 = llvm.insertelement %166, %162[%60 : i64] : vector<2xf32>
          %168 = llvm.extractelement %167[%20 : i64] : vector<2xf32>
          %169 = llvm.extractelement %137[%20 : i64] : vector<2xf32>
          %170 = llvm.extractelement %36[%20 : i64] : vector<2xf32>
          %171 = llvm.call @__nv_fmaf(%168, %169, %170) : (f32, f32, f32) -> f32
          %172 = llvm.insertelement %171, %7[%20 : i64] : vector<2xf32>
          %173 = llvm.extractelement %167[%60 : i64] : vector<2xf32>
          %174 = llvm.extractelement %137[%60 : i64] : vector<2xf32>
          %175 = llvm.extractelement %36[%60 : i64] : vector<2xf32>
          %176 = llvm.call @__nv_fmaf(%173, %174, %175) : (f32, f32, f32) -> f32
          %177 = llvm.insertelement %176, %172[%60 : i64] : vector<2xf32>
          %178 = llvm.extractelement %177[%20 : i64] : vector<2xf32>
          %179 = llvm.extractelement %137[%20 : i64] : vector<2xf32>
          %180 = llvm.extractelement %27[%20 : i64] : vector<2xf32>
          %181 = llvm.call @__nv_fmaf(%178, %179, %180) : (f32, f32, f32) -> f32
          %182 = llvm.insertelement %181, %7[%20 : i64] : vector<2xf32>
          %183 = llvm.extractelement %177[%60 : i64] : vector<2xf32>
          %184 = llvm.extractelement %137[%60 : i64] : vector<2xf32>
          %185 = llvm.extractelement %27[%60 : i64] : vector<2xf32>
          %186 = llvm.call @__nv_fmaf(%183, %184, %185) : (f32, f32, f32) -> f32
          %187 = llvm.insertelement %186, %182[%60 : i64] : vector<2xf32>
          %188 = llvm.fmul %137, %137 : vector<2xf32>
          %189 = llvm.extractelement %187[%20 : i64] : vector<2xf32>
          %190 = llvm.extractelement %188[%20 : i64] : vector<2xf32>
          %191 = llvm.extractelement %137[%20 : i64] : vector<2xf32>
          %192 = llvm.call @__nv_fmaf(%189, %190, %191) : (f32, f32, f32) -> f32
          %193 = llvm.insertelement %192, %7[%20 : i64] : vector<2xf32>
          %194 = llvm.extractelement %187[%60 : i64] : vector<2xf32>
          %195 = llvm.extractelement %188[%60 : i64] : vector<2xf32>
          %196 = llvm.extractelement %137[%60 : i64] : vector<2xf32>
          %197 = llvm.call @__nv_fmaf(%194, %195, %196) : (f32, f32, f32) -> f32
          %198 = llvm.insertelement %197, %193[%60 : i64] : vector<2xf32>
          %199 = llvm.fadd %198, %28 : vector<2xf32>
          %200 = llvm.fptosi %117 : vector<2xf32> to vector<2xi32>
          %201 = llvm.add %200, %42 : vector<2xi32>
          %202 = llvm.shl %201, %41 : vector<2xi32>
          %203 = llvm.bitcast %202 : vector<2xi32> to vector<2xf32>
          %204 = llvm.fmul %199, %203 : vector<2xf32>
          %205 = llvm.extractelement %85[%20 : i64] : vector<1xf32>
          %206 = llvm.intr.vector.reduce.fadd(%205, %204) : (f32, vector<2xf32>) -> f32
          %207 = llvm.insertelement %206, %8[%24 : i32] : vector<1xf32>
          %208 = llvm.add %84, %26 overflow<nsw> : i32
          llvm.br ^bb6(%208, %207 : i32, vector<1xf32>)
        ^bb8:  // pred: ^bb6
          %209 = llvm.getelementptr %arg0[%64] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %210 = llvm.mul %20, %11 : i64
          %211 = llvm.add %210, %20 : i64
          %212 = llvm.getelementptr %209[%211] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %213 = llvm.load %212 <alignment = 4> : !llvm.ptr<1> -> vector<10xf32>
          %214 = llvm.insertelement %81, %6[%24 : i32] : vector<10xf32>
          %215 = llvm.shufflevector %214, %6 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %216 = llvm.fsub %213, %215 : vector<10xf32>
          %217 = llvm.fcmp "uge" %216, %53 : vector<10xf32>
          %218 = llvm.select %217, %216, %53 : vector<10xi1>, vector<10xf32>
          %219 = llvm.fcmp "ule" %218, %54 : vector<10xf32>
          %220 = llvm.select %219, %218, %54 : vector<10xi1>, vector<10xf32>
          %221 = llvm.extractelement %220[%20 : i64] : vector<10xf32>
          %222 = llvm.extractelement %45[%20 : i64] : vector<10xf32>
          %223 = llvm.extractelement %43[%20 : i64] : vector<10xf32>
          %224 = llvm.call @__nv_fmaf(%221, %222, %223) : (f32, f32, f32) -> f32
          %225 = llvm.insertelement %224, %6[%20 : i64] : vector<10xf32>
          %226 = llvm.extractelement %220[%60 : i64] : vector<10xf32>
          %227 = llvm.extractelement %45[%60 : i64] : vector<10xf32>
          %228 = llvm.extractelement %43[%60 : i64] : vector<10xf32>
          %229 = llvm.call @__nv_fmaf(%226, %227, %228) : (f32, f32, f32) -> f32
          %230 = llvm.insertelement %229, %225[%60 : i64] : vector<10xf32>
          %231 = llvm.extractelement %220[%5 : i64] : vector<10xf32>
          %232 = llvm.extractelement %45[%5 : i64] : vector<10xf32>
          %233 = llvm.extractelement %43[%5 : i64] : vector<10xf32>
          %234 = llvm.call @__nv_fmaf(%231, %232, %233) : (f32, f32, f32) -> f32
          %235 = llvm.insertelement %234, %230[%5 : i64] : vector<10xf32>
          %236 = llvm.extractelement %220[%59 : i64] : vector<10xf32>
          %237 = llvm.extractelement %45[%59 : i64] : vector<10xf32>
          %238 = llvm.extractelement %43[%59 : i64] : vector<10xf32>
          %239 = llvm.call @__nv_fmaf(%236, %237, %238) : (f32, f32, f32) -> f32
          %240 = llvm.insertelement %239, %235[%59 : i64] : vector<10xf32>
          %241 = llvm.extractelement %220[%4 : i64] : vector<10xf32>
          %242 = llvm.extractelement %45[%4 : i64] : vector<10xf32>
          %243 = llvm.extractelement %43[%4 : i64] : vector<10xf32>
          %244 = llvm.call @__nv_fmaf(%241, %242, %243) : (f32, f32, f32) -> f32
          %245 = llvm.insertelement %244, %240[%4 : i64] : vector<10xf32>
          %246 = llvm.extractelement %220[%3 : i64] : vector<10xf32>
          %247 = llvm.extractelement %45[%3 : i64] : vector<10xf32>
          %248 = llvm.extractelement %43[%3 : i64] : vector<10xf32>
          %249 = llvm.call @__nv_fmaf(%246, %247, %248) : (f32, f32, f32) -> f32
          %250 = llvm.insertelement %249, %245[%3 : i64] : vector<10xf32>
          %251 = llvm.extractelement %220[%2 : i64] : vector<10xf32>
          %252 = llvm.extractelement %45[%2 : i64] : vector<10xf32>
          %253 = llvm.extractelement %43[%2 : i64] : vector<10xf32>
          %254 = llvm.call @__nv_fmaf(%251, %252, %253) : (f32, f32, f32) -> f32
          %255 = llvm.insertelement %254, %250[%2 : i64] : vector<10xf32>
          %256 = llvm.extractelement %220[%1 : i64] : vector<10xf32>
          %257 = llvm.extractelement %45[%1 : i64] : vector<10xf32>
          %258 = llvm.extractelement %43[%1 : i64] : vector<10xf32>
          %259 = llvm.call @__nv_fmaf(%256, %257, %258) : (f32, f32, f32) -> f32
          %260 = llvm.insertelement %259, %255[%1 : i64] : vector<10xf32>
          %261 = llvm.extractelement %220[%12 : i64] : vector<10xf32>
          %262 = llvm.extractelement %45[%12 : i64] : vector<10xf32>
          %263 = llvm.extractelement %43[%12 : i64] : vector<10xf32>
          %264 = llvm.call @__nv_fmaf(%261, %262, %263) : (f32, f32, f32) -> f32
          %265 = llvm.insertelement %264, %260[%12 : i64] : vector<10xf32>
          %266 = llvm.extractelement %220[%0 : i64] : vector<10xf32>
          %267 = llvm.extractelement %45[%0 : i64] : vector<10xf32>
          %268 = llvm.extractelement %43[%0 : i64] : vector<10xf32>
          %269 = llvm.call @__nv_fmaf(%266, %267, %268) : (f32, f32, f32) -> f32
          %270 = llvm.insertelement %269, %265[%0 : i64] : vector<10xf32>
          %271 = llvm.extractelement %270[%20 : i64] : vector<10xf32>
          %272 = llvm.call @__nv_floorf(%271) : (f32) -> f32
          %273 = llvm.insertelement %272, %6[%20 : i64] : vector<10xf32>
          %274 = llvm.extractelement %270[%60 : i64] : vector<10xf32>
          %275 = llvm.call @__nv_floorf(%274) : (f32) -> f32
          %276 = llvm.insertelement %275, %273[%60 : i64] : vector<10xf32>
          %277 = llvm.extractelement %270[%5 : i64] : vector<10xf32>
          %278 = llvm.call @__nv_floorf(%277) : (f32) -> f32
          %279 = llvm.insertelement %278, %276[%5 : i64] : vector<10xf32>
          %280 = llvm.extractelement %270[%59 : i64] : vector<10xf32>
          %281 = llvm.call @__nv_floorf(%280) : (f32) -> f32
          %282 = llvm.insertelement %281, %279[%59 : i64] : vector<10xf32>
          %283 = llvm.extractelement %270[%4 : i64] : vector<10xf32>
          %284 = llvm.call @__nv_floorf(%283) : (f32) -> f32
          %285 = llvm.insertelement %284, %282[%4 : i64] : vector<10xf32>
          %286 = llvm.extractelement %270[%3 : i64] : vector<10xf32>
          %287 = llvm.call @__nv_floorf(%286) : (f32) -> f32
          %288 = llvm.insertelement %287, %285[%3 : i64] : vector<10xf32>
          %289 = llvm.extractelement %270[%2 : i64] : vector<10xf32>
          %290 = llvm.call @__nv_floorf(%289) : (f32) -> f32
          %291 = llvm.insertelement %290, %288[%2 : i64] : vector<10xf32>
          %292 = llvm.extractelement %270[%1 : i64] : vector<10xf32>
          %293 = llvm.call @__nv_floorf(%292) : (f32) -> f32
          %294 = llvm.insertelement %293, %291[%1 : i64] : vector<10xf32>
          %295 = llvm.extractelement %270[%12 : i64] : vector<10xf32>
          %296 = llvm.call @__nv_floorf(%295) : (f32) -> f32
          %297 = llvm.insertelement %296, %294[%12 : i64] : vector<10xf32>
          %298 = llvm.extractelement %270[%0 : i64] : vector<10xf32>
          %299 = llvm.call @__nv_floorf(%298) : (f32) -> f32
          %300 = llvm.insertelement %299, %297[%0 : i64] : vector<10xf32>
          %301 = llvm.fcmp "uge" %300, %55 : vector<10xf32>
          %302 = llvm.select %301, %300, %55 : vector<10xi1>, vector<10xf32>
          %303 = llvm.fcmp "ule" %302, %56 : vector<10xf32>
          %304 = llvm.select %303, %302, %56 : vector<10xi1>, vector<10xf32>
          %305 = llvm.extractelement %46[%20 : i64] : vector<10xf32>
          %306 = llvm.extractelement %304[%20 : i64] : vector<10xf32>
          %307 = llvm.extractelement %220[%20 : i64] : vector<10xf32>
          %308 = llvm.call @__nv_fmaf(%305, %306, %307) : (f32, f32, f32) -> f32
          %309 = llvm.insertelement %308, %6[%20 : i64] : vector<10xf32>
          %310 = llvm.extractelement %46[%60 : i64] : vector<10xf32>
          %311 = llvm.extractelement %304[%60 : i64] : vector<10xf32>
          %312 = llvm.extractelement %220[%60 : i64] : vector<10xf32>
          %313 = llvm.call @__nv_fmaf(%310, %311, %312) : (f32, f32, f32) -> f32
          %314 = llvm.insertelement %313, %309[%60 : i64] : vector<10xf32>
          %315 = llvm.extractelement %46[%5 : i64] : vector<10xf32>
          %316 = llvm.extractelement %304[%5 : i64] : vector<10xf32>
          %317 = llvm.extractelement %220[%5 : i64] : vector<10xf32>
          %318 = llvm.call @__nv_fmaf(%315, %316, %317) : (f32, f32, f32) -> f32
          %319 = llvm.insertelement %318, %314[%5 : i64] : vector<10xf32>
          %320 = llvm.extractelement %46[%59 : i64] : vector<10xf32>
          %321 = llvm.extractelement %304[%59 : i64] : vector<10xf32>
          %322 = llvm.extractelement %220[%59 : i64] : vector<10xf32>
          %323 = llvm.call @__nv_fmaf(%320, %321, %322) : (f32, f32, f32) -> f32
          %324 = llvm.insertelement %323, %319[%59 : i64] : vector<10xf32>
          %325 = llvm.extractelement %46[%4 : i64] : vector<10xf32>
          %326 = llvm.extractelement %304[%4 : i64] : vector<10xf32>
          %327 = llvm.extractelement %220[%4 : i64] : vector<10xf32>
          %328 = llvm.call @__nv_fmaf(%325, %326, %327) : (f32, f32, f32) -> f32
          %329 = llvm.insertelement %328, %324[%4 : i64] : vector<10xf32>
          %330 = llvm.extractelement %46[%3 : i64] : vector<10xf32>
          %331 = llvm.extractelement %304[%3 : i64] : vector<10xf32>
          %332 = llvm.extractelement %220[%3 : i64] : vector<10xf32>
          %333 = llvm.call @__nv_fmaf(%330, %331, %332) : (f32, f32, f32) -> f32
          %334 = llvm.insertelement %333, %329[%3 : i64] : vector<10xf32>
          %335 = llvm.extractelement %46[%2 : i64] : vector<10xf32>
          %336 = llvm.extractelement %304[%2 : i64] : vector<10xf32>
          %337 = llvm.extractelement %220[%2 : i64] : vector<10xf32>
          %338 = llvm.call @__nv_fmaf(%335, %336, %337) : (f32, f32, f32) -> f32
          %339 = llvm.insertelement %338, %334[%2 : i64] : vector<10xf32>
          %340 = llvm.extractelement %46[%1 : i64] : vector<10xf32>
          %341 = llvm.extractelement %304[%1 : i64] : vector<10xf32>
          %342 = llvm.extractelement %220[%1 : i64] : vector<10xf32>
          %343 = llvm.call @__nv_fmaf(%340, %341, %342) : (f32, f32, f32) -> f32
          %344 = llvm.insertelement %343, %339[%1 : i64] : vector<10xf32>
          %345 = llvm.extractelement %46[%12 : i64] : vector<10xf32>
          %346 = llvm.extractelement %304[%12 : i64] : vector<10xf32>
          %347 = llvm.extractelement %220[%12 : i64] : vector<10xf32>
          %348 = llvm.call @__nv_fmaf(%345, %346, %347) : (f32, f32, f32) -> f32
          %349 = llvm.insertelement %348, %344[%12 : i64] : vector<10xf32>
          %350 = llvm.extractelement %46[%0 : i64] : vector<10xf32>
          %351 = llvm.extractelement %304[%0 : i64] : vector<10xf32>
          %352 = llvm.extractelement %220[%0 : i64] : vector<10xf32>
          %353 = llvm.call @__nv_fmaf(%350, %351, %352) : (f32, f32, f32) -> f32
          %354 = llvm.insertelement %353, %349[%0 : i64] : vector<10xf32>
          %355 = llvm.extractelement %47[%20 : i64] : vector<10xf32>
          %356 = llvm.extractelement %304[%20 : i64] : vector<10xf32>
          %357 = llvm.extractelement %354[%20 : i64] : vector<10xf32>
          %358 = llvm.call @__nv_fmaf(%355, %356, %357) : (f32, f32, f32) -> f32
          %359 = llvm.insertelement %358, %6[%20 : i64] : vector<10xf32>
          %360 = llvm.extractelement %47[%60 : i64] : vector<10xf32>
          %361 = llvm.extractelement %304[%60 : i64] : vector<10xf32>
          %362 = llvm.extractelement %354[%60 : i64] : vector<10xf32>
          %363 = llvm.call @__nv_fmaf(%360, %361, %362) : (f32, f32, f32) -> f32
          %364 = llvm.insertelement %363, %359[%60 : i64] : vector<10xf32>
          %365 = llvm.extractelement %47[%5 : i64] : vector<10xf32>
          %366 = llvm.extractelement %304[%5 : i64] : vector<10xf32>
          %367 = llvm.extractelement %354[%5 : i64] : vector<10xf32>
          %368 = llvm.call @__nv_fmaf(%365, %366, %367) : (f32, f32, f32) -> f32
          %369 = llvm.insertelement %368, %364[%5 : i64] : vector<10xf32>
          %370 = llvm.extractelement %47[%59 : i64] : vector<10xf32>
          %371 = llvm.extractelement %304[%59 : i64] : vector<10xf32>
          %372 = llvm.extractelement %354[%59 : i64] : vector<10xf32>
          %373 = llvm.call @__nv_fmaf(%370, %371, %372) : (f32, f32, f32) -> f32
          %374 = llvm.insertelement %373, %369[%59 : i64] : vector<10xf32>
          %375 = llvm.extractelement %47[%4 : i64] : vector<10xf32>
          %376 = llvm.extractelement %304[%4 : i64] : vector<10xf32>
          %377 = llvm.extractelement %354[%4 : i64] : vector<10xf32>
          %378 = llvm.call @__nv_fmaf(%375, %376, %377) : (f32, f32, f32) -> f32
          %379 = llvm.insertelement %378, %374[%4 : i64] : vector<10xf32>
          %380 = llvm.extractelement %47[%3 : i64] : vector<10xf32>
          %381 = llvm.extractelement %304[%3 : i64] : vector<10xf32>
          %382 = llvm.extractelement %354[%3 : i64] : vector<10xf32>
          %383 = llvm.call @__nv_fmaf(%380, %381, %382) : (f32, f32, f32) -> f32
          %384 = llvm.insertelement %383, %379[%3 : i64] : vector<10xf32>
          %385 = llvm.extractelement %47[%2 : i64] : vector<10xf32>
          %386 = llvm.extractelement %304[%2 : i64] : vector<10xf32>
          %387 = llvm.extractelement %354[%2 : i64] : vector<10xf32>
          %388 = llvm.call @__nv_fmaf(%385, %386, %387) : (f32, f32, f32) -> f32
          %389 = llvm.insertelement %388, %384[%2 : i64] : vector<10xf32>
          %390 = llvm.extractelement %47[%1 : i64] : vector<10xf32>
          %391 = llvm.extractelement %304[%1 : i64] : vector<10xf32>
          %392 = llvm.extractelement %354[%1 : i64] : vector<10xf32>
          %393 = llvm.call @__nv_fmaf(%390, %391, %392) : (f32, f32, f32) -> f32
          %394 = llvm.insertelement %393, %389[%1 : i64] : vector<10xf32>
          %395 = llvm.extractelement %47[%12 : i64] : vector<10xf32>
          %396 = llvm.extractelement %304[%12 : i64] : vector<10xf32>
          %397 = llvm.extractelement %354[%12 : i64] : vector<10xf32>
          %398 = llvm.call @__nv_fmaf(%395, %396, %397) : (f32, f32, f32) -> f32
          %399 = llvm.insertelement %398, %394[%12 : i64] : vector<10xf32>
          %400 = llvm.extractelement %47[%0 : i64] : vector<10xf32>
          %401 = llvm.extractelement %304[%0 : i64] : vector<10xf32>
          %402 = llvm.extractelement %354[%0 : i64] : vector<10xf32>
          %403 = llvm.call @__nv_fmaf(%400, %401, %402) : (f32, f32, f32) -> f32
          %404 = llvm.insertelement %403, %399[%0 : i64] : vector<10xf32>
          %405 = llvm.extractelement %404[%20 : i64] : vector<10xf32>
          %406 = llvm.extractelement %48[%20 : i64] : vector<10xf32>
          %407 = llvm.extractelement %49[%20 : i64] : vector<10xf32>
          %408 = llvm.call @__nv_fmaf(%405, %406, %407) : (f32, f32, f32) -> f32
          %409 = llvm.insertelement %408, %6[%20 : i64] : vector<10xf32>
          %410 = llvm.extractelement %404[%60 : i64] : vector<10xf32>
          %411 = llvm.extractelement %48[%60 : i64] : vector<10xf32>
          %412 = llvm.extractelement %49[%60 : i64] : vector<10xf32>
          %413 = llvm.call @__nv_fmaf(%410, %411, %412) : (f32, f32, f32) -> f32
          %414 = llvm.insertelement %413, %409[%60 : i64] : vector<10xf32>
          %415 = llvm.extractelement %404[%5 : i64] : vector<10xf32>
          %416 = llvm.extractelement %48[%5 : i64] : vector<10xf32>
          %417 = llvm.extractelement %49[%5 : i64] : vector<10xf32>
          %418 = llvm.call @__nv_fmaf(%415, %416, %417) : (f32, f32, f32) -> f32
          %419 = llvm.insertelement %418, %414[%5 : i64] : vector<10xf32>
          %420 = llvm.extractelement %404[%59 : i64] : vector<10xf32>
          %421 = llvm.extractelement %48[%59 : i64] : vector<10xf32>
          %422 = llvm.extractelement %49[%59 : i64] : vector<10xf32>
          %423 = llvm.call @__nv_fmaf(%420, %421, %422) : (f32, f32, f32) -> f32
          %424 = llvm.insertelement %423, %419[%59 : i64] : vector<10xf32>
          %425 = llvm.extractelement %404[%4 : i64] : vector<10xf32>
          %426 = llvm.extractelement %48[%4 : i64] : vector<10xf32>
          %427 = llvm.extractelement %49[%4 : i64] : vector<10xf32>
          %428 = llvm.call @__nv_fmaf(%425, %426, %427) : (f32, f32, f32) -> f32
          %429 = llvm.insertelement %428, %424[%4 : i64] : vector<10xf32>
          %430 = llvm.extractelement %404[%3 : i64] : vector<10xf32>
          %431 = llvm.extractelement %48[%3 : i64] : vector<10xf32>
          %432 = llvm.extractelement %49[%3 : i64] : vector<10xf32>
          %433 = llvm.call @__nv_fmaf(%430, %431, %432) : (f32, f32, f32) -> f32
          %434 = llvm.insertelement %433, %429[%3 : i64] : vector<10xf32>
          %435 = llvm.extractelement %404[%2 : i64] : vector<10xf32>
          %436 = llvm.extractelement %48[%2 : i64] : vector<10xf32>
          %437 = llvm.extractelement %49[%2 : i64] : vector<10xf32>
          %438 = llvm.call @__nv_fmaf(%435, %436, %437) : (f32, f32, f32) -> f32
          %439 = llvm.insertelement %438, %434[%2 : i64] : vector<10xf32>
          %440 = llvm.extractelement %404[%1 : i64] : vector<10xf32>
          %441 = llvm.extractelement %48[%1 : i64] : vector<10xf32>
          %442 = llvm.extractelement %49[%1 : i64] : vector<10xf32>
          %443 = llvm.call @__nv_fmaf(%440, %441, %442) : (f32, f32, f32) -> f32
          %444 = llvm.insertelement %443, %439[%1 : i64] : vector<10xf32>
          %445 = llvm.extractelement %404[%12 : i64] : vector<10xf32>
          %446 = llvm.extractelement %48[%12 : i64] : vector<10xf32>
          %447 = llvm.extractelement %49[%12 : i64] : vector<10xf32>
          %448 = llvm.call @__nv_fmaf(%445, %446, %447) : (f32, f32, f32) -> f32
          %449 = llvm.insertelement %448, %444[%12 : i64] : vector<10xf32>
          %450 = llvm.extractelement %404[%0 : i64] : vector<10xf32>
          %451 = llvm.extractelement %48[%0 : i64] : vector<10xf32>
          %452 = llvm.extractelement %49[%0 : i64] : vector<10xf32>
          %453 = llvm.call @__nv_fmaf(%450, %451, %452) : (f32, f32, f32) -> f32
          %454 = llvm.insertelement %453, %449[%0 : i64] : vector<10xf32>
          %455 = llvm.extractelement %454[%20 : i64] : vector<10xf32>
          %456 = llvm.extractelement %404[%20 : i64] : vector<10xf32>
          %457 = llvm.extractelement %50[%20 : i64] : vector<10xf32>
          %458 = llvm.call @__nv_fmaf(%455, %456, %457) : (f32, f32, f32) -> f32
          %459 = llvm.insertelement %458, %6[%20 : i64] : vector<10xf32>
          %460 = llvm.extractelement %454[%60 : i64] : vector<10xf32>
          %461 = llvm.extractelement %404[%60 : i64] : vector<10xf32>
          %462 = llvm.extractelement %50[%60 : i64] : vector<10xf32>
          %463 = llvm.call @__nv_fmaf(%460, %461, %462) : (f32, f32, f32) -> f32
          %464 = llvm.insertelement %463, %459[%60 : i64] : vector<10xf32>
          %465 = llvm.extractelement %454[%5 : i64] : vector<10xf32>
          %466 = llvm.extractelement %404[%5 : i64] : vector<10xf32>
          %467 = llvm.extractelement %50[%5 : i64] : vector<10xf32>
          %468 = llvm.call @__nv_fmaf(%465, %466, %467) : (f32, f32, f32) -> f32
          %469 = llvm.insertelement %468, %464[%5 : i64] : vector<10xf32>
          %470 = llvm.extractelement %454[%59 : i64] : vector<10xf32>
          %471 = llvm.extractelement %404[%59 : i64] : vector<10xf32>
          %472 = llvm.extractelement %50[%59 : i64] : vector<10xf32>
          %473 = llvm.call @__nv_fmaf(%470, %471, %472) : (f32, f32, f32) -> f32
          %474 = llvm.insertelement %473, %469[%59 : i64] : vector<10xf32>
          %475 = llvm.extractelement %454[%4 : i64] : vector<10xf32>
          %476 = llvm.extractelement %404[%4 : i64] : vector<10xf32>
          %477 = llvm.extractelement %50[%4 : i64] : vector<10xf32>
          %478 = llvm.call @__nv_fmaf(%475, %476, %477) : (f32, f32, f32) -> f32
          %479 = llvm.insertelement %478, %474[%4 : i64] : vector<10xf32>
          %480 = llvm.extractelement %454[%3 : i64] : vector<10xf32>
          %481 = llvm.extractelement %404[%3 : i64] : vector<10xf32>
          %482 = llvm.extractelement %50[%3 : i64] : vector<10xf32>
          %483 = llvm.call @__nv_fmaf(%480, %481, %482) : (f32, f32, f32) -> f32
          %484 = llvm.insertelement %483, %479[%3 : i64] : vector<10xf32>
          %485 = llvm.extractelement %454[%2 : i64] : vector<10xf32>
          %486 = llvm.extractelement %404[%2 : i64] : vector<10xf32>
          %487 = llvm.extractelement %50[%2 : i64] : vector<10xf32>
          %488 = llvm.call @__nv_fmaf(%485, %486, %487) : (f32, f32, f32) -> f32
          %489 = llvm.insertelement %488, %484[%2 : i64] : vector<10xf32>
          %490 = llvm.extractelement %454[%1 : i64] : vector<10xf32>
          %491 = llvm.extractelement %404[%1 : i64] : vector<10xf32>
          %492 = llvm.extractelement %50[%1 : i64] : vector<10xf32>
          %493 = llvm.call @__nv_fmaf(%490, %491, %492) : (f32, f32, f32) -> f32
          %494 = llvm.insertelement %493, %489[%1 : i64] : vector<10xf32>
          %495 = llvm.extractelement %454[%12 : i64] : vector<10xf32>
          %496 = llvm.extractelement %404[%12 : i64] : vector<10xf32>
          %497 = llvm.extractelement %50[%12 : i64] : vector<10xf32>
          %498 = llvm.call @__nv_fmaf(%495, %496, %497) : (f32, f32, f32) -> f32
          %499 = llvm.insertelement %498, %494[%12 : i64] : vector<10xf32>
          %500 = llvm.extractelement %454[%0 : i64] : vector<10xf32>
          %501 = llvm.extractelement %404[%0 : i64] : vector<10xf32>
          %502 = llvm.extractelement %50[%0 : i64] : vector<10xf32>
          %503 = llvm.call @__nv_fmaf(%500, %501, %502) : (f32, f32, f32) -> f32
          %504 = llvm.insertelement %503, %499[%0 : i64] : vector<10xf32>
          %505 = llvm.extractelement %504[%20 : i64] : vector<10xf32>
          %506 = llvm.extractelement %404[%20 : i64] : vector<10xf32>
          %507 = llvm.extractelement %51[%20 : i64] : vector<10xf32>
          %508 = llvm.call @__nv_fmaf(%505, %506, %507) : (f32, f32, f32) -> f32
          %509 = llvm.insertelement %508, %6[%20 : i64] : vector<10xf32>
          %510 = llvm.extractelement %504[%60 : i64] : vector<10xf32>
          %511 = llvm.extractelement %404[%60 : i64] : vector<10xf32>
          %512 = llvm.extractelement %51[%60 : i64] : vector<10xf32>
          %513 = llvm.call @__nv_fmaf(%510, %511, %512) : (f32, f32, f32) -> f32
          %514 = llvm.insertelement %513, %509[%60 : i64] : vector<10xf32>
          %515 = llvm.extractelement %504[%5 : i64] : vector<10xf32>
          %516 = llvm.extractelement %404[%5 : i64] : vector<10xf32>
          %517 = llvm.extractelement %51[%5 : i64] : vector<10xf32>
          %518 = llvm.call @__nv_fmaf(%515, %516, %517) : (f32, f32, f32) -> f32
          %519 = llvm.insertelement %518, %514[%5 : i64] : vector<10xf32>
          %520 = llvm.extractelement %504[%59 : i64] : vector<10xf32>
          %521 = llvm.extractelement %404[%59 : i64] : vector<10xf32>
          %522 = llvm.extractelement %51[%59 : i64] : vector<10xf32>
          %523 = llvm.call @__nv_fmaf(%520, %521, %522) : (f32, f32, f32) -> f32
          %524 = llvm.insertelement %523, %519[%59 : i64] : vector<10xf32>
          %525 = llvm.extractelement %504[%4 : i64] : vector<10xf32>
          %526 = llvm.extractelement %404[%4 : i64] : vector<10xf32>
          %527 = llvm.extractelement %51[%4 : i64] : vector<10xf32>
          %528 = llvm.call @__nv_fmaf(%525, %526, %527) : (f32, f32, f32) -> f32
          %529 = llvm.insertelement %528, %524[%4 : i64] : vector<10xf32>
          %530 = llvm.extractelement %504[%3 : i64] : vector<10xf32>
          %531 = llvm.extractelement %404[%3 : i64] : vector<10xf32>
          %532 = llvm.extractelement %51[%3 : i64] : vector<10xf32>
          %533 = llvm.call @__nv_fmaf(%530, %531, %532) : (f32, f32, f32) -> f32
          %534 = llvm.insertelement %533, %529[%3 : i64] : vector<10xf32>
          %535 = llvm.extractelement %504[%2 : i64] : vector<10xf32>
          %536 = llvm.extractelement %404[%2 : i64] : vector<10xf32>
          %537 = llvm.extractelement %51[%2 : i64] : vector<10xf32>
          %538 = llvm.call @__nv_fmaf(%535, %536, %537) : (f32, f32, f32) -> f32
          %539 = llvm.insertelement %538, %534[%2 : i64] : vector<10xf32>
          %540 = llvm.extractelement %504[%1 : i64] : vector<10xf32>
          %541 = llvm.extractelement %404[%1 : i64] : vector<10xf32>
          %542 = llvm.extractelement %51[%1 : i64] : vector<10xf32>
          %543 = llvm.call @__nv_fmaf(%540, %541, %542) : (f32, f32, f32) -> f32
          %544 = llvm.insertelement %543, %539[%1 : i64] : vector<10xf32>
          %545 = llvm.extractelement %504[%12 : i64] : vector<10xf32>
          %546 = llvm.extractelement %404[%12 : i64] : vector<10xf32>
          %547 = llvm.extractelement %51[%12 : i64] : vector<10xf32>
          %548 = llvm.call @__nv_fmaf(%545, %546, %547) : (f32, f32, f32) -> f32
          %549 = llvm.insertelement %548, %544[%12 : i64] : vector<10xf32>
          %550 = llvm.extractelement %504[%0 : i64] : vector<10xf32>
          %551 = llvm.extractelement %404[%0 : i64] : vector<10xf32>
          %552 = llvm.extractelement %51[%0 : i64] : vector<10xf32>
          %553 = llvm.call @__nv_fmaf(%550, %551, %552) : (f32, f32, f32) -> f32
          %554 = llvm.insertelement %553, %549[%0 : i64] : vector<10xf32>
          %555 = llvm.extractelement %554[%20 : i64] : vector<10xf32>
          %556 = llvm.extractelement %404[%20 : i64] : vector<10xf32>
          %557 = llvm.extractelement %52[%20 : i64] : vector<10xf32>
          %558 = llvm.call @__nv_fmaf(%555, %556, %557) : (f32, f32, f32) -> f32
          %559 = llvm.insertelement %558, %6[%20 : i64] : vector<10xf32>
          %560 = llvm.extractelement %554[%60 : i64] : vector<10xf32>
          %561 = llvm.extractelement %404[%60 : i64] : vector<10xf32>
          %562 = llvm.extractelement %52[%60 : i64] : vector<10xf32>
          %563 = llvm.call @__nv_fmaf(%560, %561, %562) : (f32, f32, f32) -> f32
          %564 = llvm.insertelement %563, %559[%60 : i64] : vector<10xf32>
          %565 = llvm.extractelement %554[%5 : i64] : vector<10xf32>
          %566 = llvm.extractelement %404[%5 : i64] : vector<10xf32>
          %567 = llvm.extractelement %52[%5 : i64] : vector<10xf32>
          %568 = llvm.call @__nv_fmaf(%565, %566, %567) : (f32, f32, f32) -> f32
          %569 = llvm.insertelement %568, %564[%5 : i64] : vector<10xf32>
          %570 = llvm.extractelement %554[%59 : i64] : vector<10xf32>
          %571 = llvm.extractelement %404[%59 : i64] : vector<10xf32>
          %572 = llvm.extractelement %52[%59 : i64] : vector<10xf32>
          %573 = llvm.call @__nv_fmaf(%570, %571, %572) : (f32, f32, f32) -> f32
          %574 = llvm.insertelement %573, %569[%59 : i64] : vector<10xf32>
          %575 = llvm.extractelement %554[%4 : i64] : vector<10xf32>
          %576 = llvm.extractelement %404[%4 : i64] : vector<10xf32>
          %577 = llvm.extractelement %52[%4 : i64] : vector<10xf32>
          %578 = llvm.call @__nv_fmaf(%575, %576, %577) : (f32, f32, f32) -> f32
          %579 = llvm.insertelement %578, %574[%4 : i64] : vector<10xf32>
          %580 = llvm.extractelement %554[%3 : i64] : vector<10xf32>
          %581 = llvm.extractelement %404[%3 : i64] : vector<10xf32>
          %582 = llvm.extractelement %52[%3 : i64] : vector<10xf32>
          %583 = llvm.call @__nv_fmaf(%580, %581, %582) : (f32, f32, f32) -> f32
          %584 = llvm.insertelement %583, %579[%3 : i64] : vector<10xf32>
          %585 = llvm.extractelement %554[%2 : i64] : vector<10xf32>
          %586 = llvm.extractelement %404[%2 : i64] : vector<10xf32>
          %587 = llvm.extractelement %52[%2 : i64] : vector<10xf32>
          %588 = llvm.call @__nv_fmaf(%585, %586, %587) : (f32, f32, f32) -> f32
          %589 = llvm.insertelement %588, %584[%2 : i64] : vector<10xf32>
          %590 = llvm.extractelement %554[%1 : i64] : vector<10xf32>
          %591 = llvm.extractelement %404[%1 : i64] : vector<10xf32>
          %592 = llvm.extractelement %52[%1 : i64] : vector<10xf32>
          %593 = llvm.call @__nv_fmaf(%590, %591, %592) : (f32, f32, f32) -> f32
          %594 = llvm.insertelement %593, %589[%1 : i64] : vector<10xf32>
          %595 = llvm.extractelement %554[%12 : i64] : vector<10xf32>
          %596 = llvm.extractelement %404[%12 : i64] : vector<10xf32>
          %597 = llvm.extractelement %52[%12 : i64] : vector<10xf32>
          %598 = llvm.call @__nv_fmaf(%595, %596, %597) : (f32, f32, f32) -> f32
          %599 = llvm.insertelement %598, %594[%12 : i64] : vector<10xf32>
          %600 = llvm.extractelement %554[%0 : i64] : vector<10xf32>
          %601 = llvm.extractelement %404[%0 : i64] : vector<10xf32>
          %602 = llvm.extractelement %52[%0 : i64] : vector<10xf32>
          %603 = llvm.call @__nv_fmaf(%600, %601, %602) : (f32, f32, f32) -> f32
          %604 = llvm.insertelement %603, %599[%0 : i64] : vector<10xf32>
          %605 = llvm.extractelement %604[%20 : i64] : vector<10xf32>
          %606 = llvm.extractelement %404[%20 : i64] : vector<10xf32>
          %607 = llvm.extractelement %43[%20 : i64] : vector<10xf32>
          %608 = llvm.call @__nv_fmaf(%605, %606, %607) : (f32, f32, f32) -> f32
          %609 = llvm.insertelement %608, %6[%20 : i64] : vector<10xf32>
          %610 = llvm.extractelement %604[%60 : i64] : vector<10xf32>
          %611 = llvm.extractelement %404[%60 : i64] : vector<10xf32>
          %612 = llvm.extractelement %43[%60 : i64] : vector<10xf32>
          %613 = llvm.call @__nv_fmaf(%610, %611, %612) : (f32, f32, f32) -> f32
          %614 = llvm.insertelement %613, %609[%60 : i64] : vector<10xf32>
          %615 = llvm.extractelement %604[%5 : i64] : vector<10xf32>
          %616 = llvm.extractelement %404[%5 : i64] : vector<10xf32>
          %617 = llvm.extractelement %43[%5 : i64] : vector<10xf32>
          %618 = llvm.call @__nv_fmaf(%615, %616, %617) : (f32, f32, f32) -> f32
          %619 = llvm.insertelement %618, %614[%5 : i64] : vector<10xf32>
          %620 = llvm.extractelement %604[%59 : i64] : vector<10xf32>
          %621 = llvm.extractelement %404[%59 : i64] : vector<10xf32>
          %622 = llvm.extractelement %43[%59 : i64] : vector<10xf32>
          %623 = llvm.call @__nv_fmaf(%620, %621, %622) : (f32, f32, f32) -> f32
          %624 = llvm.insertelement %623, %619[%59 : i64] : vector<10xf32>
          %625 = llvm.extractelement %604[%4 : i64] : vector<10xf32>
          %626 = llvm.extractelement %404[%4 : i64] : vector<10xf32>
          %627 = llvm.extractelement %43[%4 : i64] : vector<10xf32>
          %628 = llvm.call @__nv_fmaf(%625, %626, %627) : (f32, f32, f32) -> f32
          %629 = llvm.insertelement %628, %624[%4 : i64] : vector<10xf32>
          %630 = llvm.extractelement %604[%3 : i64] : vector<10xf32>
          %631 = llvm.extractelement %404[%3 : i64] : vector<10xf32>
          %632 = llvm.extractelement %43[%3 : i64] : vector<10xf32>
          %633 = llvm.call @__nv_fmaf(%630, %631, %632) : (f32, f32, f32) -> f32
          %634 = llvm.insertelement %633, %629[%3 : i64] : vector<10xf32>
          %635 = llvm.extractelement %604[%2 : i64] : vector<10xf32>
          %636 = llvm.extractelement %404[%2 : i64] : vector<10xf32>
          %637 = llvm.extractelement %43[%2 : i64] : vector<10xf32>
          %638 = llvm.call @__nv_fmaf(%635, %636, %637) : (f32, f32, f32) -> f32
          %639 = llvm.insertelement %638, %634[%2 : i64] : vector<10xf32>
          %640 = llvm.extractelement %604[%1 : i64] : vector<10xf32>
          %641 = llvm.extractelement %404[%1 : i64] : vector<10xf32>
          %642 = llvm.extractelement %43[%1 : i64] : vector<10xf32>
          %643 = llvm.call @__nv_fmaf(%640, %641, %642) : (f32, f32, f32) -> f32
          %644 = llvm.insertelement %643, %639[%1 : i64] : vector<10xf32>
          %645 = llvm.extractelement %604[%12 : i64] : vector<10xf32>
          %646 = llvm.extractelement %404[%12 : i64] : vector<10xf32>
          %647 = llvm.extractelement %43[%12 : i64] : vector<10xf32>
          %648 = llvm.call @__nv_fmaf(%645, %646, %647) : (f32, f32, f32) -> f32
          %649 = llvm.insertelement %648, %644[%12 : i64] : vector<10xf32>
          %650 = llvm.extractelement %604[%0 : i64] : vector<10xf32>
          %651 = llvm.extractelement %404[%0 : i64] : vector<10xf32>
          %652 = llvm.extractelement %43[%0 : i64] : vector<10xf32>
          %653 = llvm.call @__nv_fmaf(%650, %651, %652) : (f32, f32, f32) -> f32
          %654 = llvm.insertelement %653, %649[%0 : i64] : vector<10xf32>
          %655 = llvm.fmul %404, %404 : vector<10xf32>
          %656 = llvm.extractelement %654[%20 : i64] : vector<10xf32>
          %657 = llvm.extractelement %655[%20 : i64] : vector<10xf32>
          %658 = llvm.extractelement %404[%20 : i64] : vector<10xf32>
          %659 = llvm.call @__nv_fmaf(%656, %657, %658) : (f32, f32, f32) -> f32
          %660 = llvm.insertelement %659, %6[%20 : i64] : vector<10xf32>
          %661 = llvm.extractelement %654[%60 : i64] : vector<10xf32>
          %662 = llvm.extractelement %655[%60 : i64] : vector<10xf32>
          %663 = llvm.extractelement %404[%60 : i64] : vector<10xf32>
          %664 = llvm.call @__nv_fmaf(%661, %662, %663) : (f32, f32, f32) -> f32
          %665 = llvm.insertelement %664, %660[%60 : i64] : vector<10xf32>
          %666 = llvm.extractelement %654[%5 : i64] : vector<10xf32>
          %667 = llvm.extractelement %655[%5 : i64] : vector<10xf32>
          %668 = llvm.extractelement %404[%5 : i64] : vector<10xf32>
          %669 = llvm.call @__nv_fmaf(%666, %667, %668) : (f32, f32, f32) -> f32
          %670 = llvm.insertelement %669, %665[%5 : i64] : vector<10xf32>
          %671 = llvm.extractelement %654[%59 : i64] : vector<10xf32>
          %672 = llvm.extractelement %655[%59 : i64] : vector<10xf32>
          %673 = llvm.extractelement %404[%59 : i64] : vector<10xf32>
          %674 = llvm.call @__nv_fmaf(%671, %672, %673) : (f32, f32, f32) -> f32
          %675 = llvm.insertelement %674, %670[%59 : i64] : vector<10xf32>
          %676 = llvm.extractelement %654[%4 : i64] : vector<10xf32>
          %677 = llvm.extractelement %655[%4 : i64] : vector<10xf32>
          %678 = llvm.extractelement %404[%4 : i64] : vector<10xf32>
          %679 = llvm.call @__nv_fmaf(%676, %677, %678) : (f32, f32, f32) -> f32
          %680 = llvm.insertelement %679, %675[%4 : i64] : vector<10xf32>
          %681 = llvm.extractelement %654[%3 : i64] : vector<10xf32>
          %682 = llvm.extractelement %655[%3 : i64] : vector<10xf32>
          %683 = llvm.extractelement %404[%3 : i64] : vector<10xf32>
          %684 = llvm.call @__nv_fmaf(%681, %682, %683) : (f32, f32, f32) -> f32
          %685 = llvm.insertelement %684, %680[%3 : i64] : vector<10xf32>
          %686 = llvm.extractelement %654[%2 : i64] : vector<10xf32>
          %687 = llvm.extractelement %655[%2 : i64] : vector<10xf32>
          %688 = llvm.extractelement %404[%2 : i64] : vector<10xf32>
          %689 = llvm.call @__nv_fmaf(%686, %687, %688) : (f32, f32, f32) -> f32
          %690 = llvm.insertelement %689, %685[%2 : i64] : vector<10xf32>
          %691 = llvm.extractelement %654[%1 : i64] : vector<10xf32>
          %692 = llvm.extractelement %655[%1 : i64] : vector<10xf32>
          %693 = llvm.extractelement %404[%1 : i64] : vector<10xf32>
          %694 = llvm.call @__nv_fmaf(%691, %692, %693) : (f32, f32, f32) -> f32
          %695 = llvm.insertelement %694, %690[%1 : i64] : vector<10xf32>
          %696 = llvm.extractelement %654[%12 : i64] : vector<10xf32>
          %697 = llvm.extractelement %655[%12 : i64] : vector<10xf32>
          %698 = llvm.extractelement %404[%12 : i64] : vector<10xf32>
          %699 = llvm.call @__nv_fmaf(%696, %697, %698) : (f32, f32, f32) -> f32
          %700 = llvm.insertelement %699, %695[%12 : i64] : vector<10xf32>
          %701 = llvm.extractelement %654[%0 : i64] : vector<10xf32>
          %702 = llvm.extractelement %655[%0 : i64] : vector<10xf32>
          %703 = llvm.extractelement %404[%0 : i64] : vector<10xf32>
          %704 = llvm.call @__nv_fmaf(%701, %702, %703) : (f32, f32, f32) -> f32
          %705 = llvm.insertelement %704, %700[%0 : i64] : vector<10xf32>
          %706 = llvm.fadd %705, %44 : vector<10xf32>
          %707 = llvm.fptosi %304 : vector<10xf32> to vector<10xi32>
          %708 = llvm.add %707, %58 : vector<10xi32>
          %709 = llvm.shl %708, %57 : vector<10xi32>
          %710 = llvm.bitcast %709 : vector<10xi32> to vector<10xf32>
          %711 = llvm.fmul %706, %710 : vector<10xf32>
          %712 = llvm.extractelement %85[%20 : i64] : vector<1xf32>
          %713 = llvm.insertelement %712, %6[%24 : i32] : vector<10xf32>
          %714 = llvm.shufflevector %713, %6 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %715 = llvm.fdiv %711, %714 : vector<10xf32>
          %716 = llvm.mul %20, %11 : i64
          %717 = llvm.add %716, %20 : i64
          %718 = llvm.getelementptr %arg1[%717] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.store %715, %718 <alignment = 4> : vector<10xf32>, !llvm.ptr<1>
          %719 = llvm.add %78, %23 overflow<nsw> : i32
          llvm.br ^bb4(%719 : i32)
        ^bb9:  // pred: ^bb4
          llvm.return
        }
      }
    }
  }
  util.func private @__predict_memoize_apply(%arg0: !hal.device, %arg1: i64, %arg2: !hal.buffer) -> !hal.command_buffer attributes {inlining_policy = #util.inline.never} {
    %c0 = arith.constant 0 : index
    %c2 = arith.constant 2 : index
    %c0_0 = arith.constant 0 : index
    %c3136 = arith.constant 3136 : index
    %c407040 = arith.constant 407040 : index
    %c576 = arith.constant 576 : index
    %c1 = arith.constant 1 : index
    %c40 = arith.constant 40 : index
    cf.br ^bb1
  ^bb1:  // pred: ^bb0
    %c3 = arith.constant 3 : index
    %cmd = hal.command_buffer.create device(%arg0 : !hal.device) mode("None") categories("Transfer|Dispatch") affinity(%arg1) bindings(%c3) : !hal.command_buffer
    %0 = hal.command_buffer.device<%cmd : !hal.command_buffer> : !hal.device
    %exe = hal.executable.lookup device(%0 : !hal.device) executable(@predict_dispatch_0) : !hal.executable
    %function_id = hal.executable.lookup.function target(%exe : !hal.executable) function(@predict_dispatch_0::@cuda_nvptx_fb::@predict_dispatch_0_vecmat_128x784_f32) : i64
    %c4 = arith.constant 4 : index
    %c1_1 = arith.constant 1 : index
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%exe : !hal.executable)[%function_id] workgroups([%c4, %c1_1, %c1_1]) bindings([
      (%c0 : index)[%c0_0, %c3136], 
      (%arg2 : !hal.buffer)[%c0_0, %c407040], 
      (%c2 : index)[%c0_0, %c576]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    %1 = hal.command_buffer.device<%cmd : !hal.command_buffer> : !hal.device
    %exe_2 = hal.executable.lookup device(%1 : !hal.device) executable(@predict_dispatch_1) : !hal.executable
    %function_id_3 = hal.executable.lookup.function target(%exe_2 : !hal.executable) function(@predict_dispatch_1::@cuda_nvptx_fb::@predict_dispatch_1_vecmat_10x128_f32) : i64
    %c1_4 = arith.constant 1 : index
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%exe_2 : !hal.executable)[%function_id_3] workgroups([%c1_4, %c1_4, %c1_4]) bindings([
      (%c2 : index)[%c0_0, %c576], 
      (%arg2 : !hal.buffer)[%c0_0, %c407040], 
      (%c2 : index)[%c0_0, %c576]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    %2 = hal.command_buffer.device<%cmd : !hal.command_buffer> : !hal.device
    %exe_5 = hal.executable.lookup device(%2 : !hal.device) executable(@predict_dispatch_2) : !hal.executable
    %function_id_6 = hal.executable.lookup.function target(%exe_5 : !hal.executable) function(@predict_dispatch_2::@cuda_nvptx_fb::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store) : i64
    %c1_7 = arith.constant 1 : index
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%exe_5 : !hal.executable)[%function_id_6] workgroups([%c1_7, %c1_7, %c1_7]) bindings([
      (%c2 : index)[%c0_0, %c576], 
      (%c1 : index)[%c0_0, %c40]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    hal.command_buffer.finalize<%cmd : !hal.command_buffer>
    util.return %cmd : !hal.command_buffer
  }
  util.global private @__predict_memoize_result_0_device_0 : !hal.command_buffer
  util.initializer {
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64 = arith.constant -1 : i64
    %__constant_tensor_128x10xf32 = util.global.load immutable @__constant_tensor_128x10xf32 : !hal.buffer
    %0 = util.call @__predict_memoize_apply(%__device_0, %c-1_i64, %__constant_tensor_128x10xf32) : (!hal.device, i64, !hal.buffer) -> !hal.command_buffer
    util.global.store %0, @__predict_memoize_result_0_device_0 : !hal.command_buffer
    util.return
  }
  util.func private @__predict_memoize_lookup(%arg0: !hal.device, %arg1: i64) -> !hal.command_buffer {
    %__device_0 = util.global.load @__device_0 : !hal.device
    %0 = util.cmp.eq %arg0, %__device_0 : !hal.device
    %1 = scf.if %0 -> (!hal.command_buffer) {
      %__predict_memoize_result_0_device_0 = util.global.load @__predict_memoize_result_0_device_0 : !hal.command_buffer
      scf.yield %__predict_memoize_result_0_device_0 : !hal.command_buffer
    } else {
      %2 = util.null : !hal.command_buffer
      scf.yield %2 : !hal.command_buffer
    }
    util.return %1 : !hal.command_buffer
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %c407040 = arith.constant 407040 : index
    %c576 = arith.constant 576 : index
    %c1 = arith.constant 1 : index
    %c28 = arith.constant 28 : index
    %c3136 = arith.constant 3136 : index
    %c0 = arith.constant 0 : index
    %c40 = arith.constant 40 : index
    %__constant_tensor_128x10xf32 = util.global.load immutable @__constant_tensor_128x10xf32 : !hal.buffer
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c28, %c28, %c1]) type(%element_type_f32) encoding(%dense_row_major)
    %buffer = hal.buffer_view.buffer<%arg0 : !hal.buffer_view> : !hal.buffer
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %allocator = hal.device.allocator<%__device_0 : !hal.device> : !hal.allocator
    hal.buffer.assert<%buffer : !hal.buffer> message("tensor") allocator(%allocator : !hal.allocator) minimum_length(%c3136) type(DeviceVisible) usage("TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage")
    %memory_types, %buffer_usage = hal.allocator.resolve_memory_properties for(#hal.device.affinity<@__device_0>) lifetime(external) : i32, i32
    %__device_0_0 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64 = arith.constant -1 : i64
    %0 = util.null : !hal.fence
    %fence = hal.fence.create device(%__device_0_0 : !hal.device) flags("None") : !hal.fence
    %c0_i64 = arith.constant 0 : i64
    %transient_buffer = hal.device.queue.alloca<%__device_0_0 : !hal.device> affinity(%c-1_i64) wait(%0) signal(%fence) pool(%c0_i64) type(%memory_types) usage(%buffer_usage) flags("None") : !hal.buffer{%c40}
    %memory_types_1, %buffer_usage_2 = hal.allocator.resolve_memory_properties for(#hal.device.affinity<@__device_0>) lifetime(transient) : i32, i32
    %__device_0_3 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_4 = arith.constant -1 : i64
    %1 = util.null : !hal.fence
    %fence_5 = hal.fence.create device(%__device_0_3 : !hal.device) flags("None") : !hal.fence
    %c0_i64_6 = arith.constant 0 : i64
    %transient_buffer_7 = hal.device.queue.alloca<%__device_0_3 : !hal.device> affinity(%c-1_i64_4) wait(%1) signal(%fence_5) pool(%c0_i64_6) type(%memory_types_1) usage(%buffer_usage_2) flags("None") : !hal.buffer{%c576}
    %fence_8 = hal.fence.join at([%fence, %fence_5]) flags("None") -> !hal.fence
    %__device_0_9 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_10 = arith.constant -1 : i64
    %c0_11 = arith.constant 0 : index
    %c1_12 = arith.constant 1 : index
    %c2 = arith.constant 2 : index
    %2 = util.call @__predict_memoize_lookup(%__device_0_9, %c-1_i64_10) : (!hal.device, i64) -> !hal.command_buffer
    %fence_13 = hal.fence.create device(%__device_0_9 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.execute.indirect<%__device_0_9 : !hal.device> affinity(%c-1_i64_10) wait(%fence_8) signal(%fence_13) commands(%2) bindings([
      (%buffer : !hal.buffer)[%c0_11, %c3136], 
      (%transient_buffer : !hal.buffer)[%c0_11, %c40], 
      (%transient_buffer_7 : !hal.buffer)[%c0_11, %c576]
    ]) flags("None")
    %memory_types_14, %buffer_usage_15 = hal.allocator.resolve_memory_properties for(#hal.device.affinity<@__device_0>) lifetime(transient) : i32, i32
    %__device_0_16 = util.global.load immutable @__device_0 : !hal.device
    %c-1_i64_17 = arith.constant -1 : i64
    %fence_18 = hal.fence.create device(%__device_0_16 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.dealloca<%__device_0_16 : !hal.device> affinity(%c-1_i64_17) wait(%fence_13) signal(%fence_18) buffer(%transient_buffer_7 : !hal.buffer) flags("None")
    %c-1_i32 = arith.constant -1 : i32
    %status = hal.fence.await until([%fence_18]) timeout_millis(%c-1_i32) flags("None") : i32
    util.status.check_ok %status, "failed to wait on timepoint"
    %dense_row_major_19 = hal.encoding_type<dense_row_major> : i32
    %element_type_f32_20 = hal.element_type<f32> : i32
    %c1_21 = arith.constant 1 : index
    %c10 = arith.constant 10 : index
    %c0_22 = arith.constant 0 : index
    %view = hal.buffer_view.create buffer(%transient_buffer : !hal.buffer)[%c0_22, %c40] shape([%c1_21, %c10]) type(%element_type_f32_20) encoding(%dense_row_major_19) : !hal.buffer_view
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
