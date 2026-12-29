// PASS: InitializeDevices
// WHAT: KEY. Adds startup code that goes through the available devices, picks the one that matches 
//       the target, and stores it in a global. 
// WHY: Until now @__device_0 was only a description of a device. The program needs a real one.

// -----// IR Dump After InitializeDevicesPass: iree-hal-initialize-devices{target-registry=unknown} ('builtin.module' operation) //----- //
#composite_of_407040b = #util.composite<407040xi8, [
    dense_resource<__elided__> : tensor<128x10xf32>,
    dense_resource<__elided__> : tensor<128xf32>,
    dense_resource<__elided__> : tensor<784x128xf32>,
]>
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, ReadOnly>, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#pipeline_layout1 = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
module {
  hal.executable private @mnist_linked {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_0_vecmat_128x784_f32 ordinal(0) layout(#pipeline_layout) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32>
      hal.executable.export public @predict_dispatch_1_vecmat_10x128_f32 ordinal(1) layout(#pipeline_layout) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32>
      hal.executable.export public @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store ordinal(2) layout(#pipeline_layout1) <workgroup_size = [32 : index, 1 : index, 1 : index], subgroup_size = 32, workgroup_local_memory = 12>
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
        llvm.mlir.global external @__dynamic_shared_memory__() {addr_space = 3 : i32, alignment = 16 : i64} : !llvm.array<0 x i8>
        llvm.mlir.global private @__shared_memory__() {addr_space = 3 : i32, alignment = 4 : i64} : !llvm.array<3 x f32>
        llvm.func @__nv_fmaf(f32, f32, f32) -> f32
        llvm.func @__nv_floorf(f32) -> f32
        llvm.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%arg0: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef, llvm.readonly}, %arg1: !llvm.ptr<1> {llvm.align = 16 : i32, llvm.noalias, llvm.nonnull, llvm.noundef}) attributes {gpu.known_block_size = array<i32: 32, 1, 1>} {
          %0 = llvm.mlir.constant(1 : i64) : i64
          %1 = llvm.mlir.constant(3 : i64) : i64
          %2 = llvm.mlir.constant(dense<127> : vector<10xi32>) : vector<10xi32>
          %3 = llvm.mlir.constant(dense<23> : vector<10xi32>) : vector<10xi32>
          %4 = llvm.mlir.constant(dense<1.270000e+02> : vector<10xf32>) : vector<10xf32>
          %5 = llvm.mlir.constant(dense<-1.270000e+02> : vector<10xf32>) : vector<10xf32>
          %6 = llvm.mlir.constant(dense<8.880000e+01> : vector<10xf32>) : vector<10xf32>
          %7 = llvm.mlir.constant(dense<-8.780000e+01> : vector<10xf32>) : vector<10xf32>
          %8 = llvm.mlir.constant(dense<0.166666657> : vector<10xf32>) : vector<10xf32>
          %9 = llvm.mlir.constant(dense<0.0416657962> : vector<10xf32>) : vector<10xf32>
          %10 = llvm.mlir.constant(dense<0.00833345205> : vector<10xf32>) : vector<10xf32>
          %11 = llvm.mlir.constant(dense<0.00139819994> : vector<10xf32>) : vector<10xf32>
          %12 = llvm.mlir.constant(dense<1.98756912E-4> : vector<10xf32>) : vector<10xf32>
          %13 = llvm.mlir.constant(dense<2.12194442E-4> : vector<10xf32>) : vector<10xf32>
          %14 = llvm.mlir.constant(dense<-0.693359375> : vector<10xf32>) : vector<10xf32>
          %15 = llvm.mlir.constant(dense<1.44269502> : vector<10xf32>) : vector<10xf32>
          %16 = llvm.mlir.constant(dense<1.000000e+00> : vector<10xf32>) : vector<10xf32>
          %17 = llvm.mlir.constant(dense<5.000000e-01> : vector<10xf32>) : vector<10xf32>
          %18 = llvm.mlir.constant(dense<127> : vector<2xi32>) : vector<2xi32>
          %19 = llvm.mlir.constant(dense<23> : vector<2xi32>) : vector<2xi32>
          %20 = llvm.mlir.constant(dense<1.270000e+02> : vector<2xf32>) : vector<2xf32>
          %21 = llvm.mlir.constant(dense<-1.270000e+02> : vector<2xf32>) : vector<2xf32>
          %22 = llvm.mlir.constant(dense<8.880000e+01> : vector<2xf32>) : vector<2xf32>
          %23 = llvm.mlir.constant(dense<-8.780000e+01> : vector<2xf32>) : vector<2xf32>
          %24 = llvm.mlir.constant(dense<0.166666657> : vector<2xf32>) : vector<2xf32>
          %25 = llvm.mlir.constant(dense<0.0416657962> : vector<2xf32>) : vector<2xf32>
          %26 = llvm.mlir.constant(dense<0.00833345205> : vector<2xf32>) : vector<2xf32>
          %27 = llvm.mlir.constant(dense<0.00139819994> : vector<2xf32>) : vector<2xf32>
          %28 = llvm.mlir.constant(dense<1.98756912E-4> : vector<2xf32>) : vector<2xf32>
          %29 = llvm.mlir.constant(dense<2.12194442E-4> : vector<2xf32>) : vector<2xf32>
          %30 = llvm.mlir.constant(dense<-0.693359375> : vector<2xf32>) : vector<2xf32>
          %31 = llvm.mlir.constant(dense<1.44269502> : vector<2xf32>) : vector<2xf32>
          %32 = llvm.mlir.constant(dense<1.000000e+00> : vector<2xf32>) : vector<2xf32>
          %33 = llvm.mlir.constant(dense<5.000000e-01> : vector<2xf32>) : vector<2xf32>
          %34 = llvm.mlir.constant(2 : i32) : i32
          %35 = llvm.mlir.constant(10 : i32) : i32
          %36 = llvm.mlir.constant(0 : i32) : i32
          %37 = llvm.mlir.constant(32 : i32) : i32
          %38 = llvm.mlir.constant(1 : i32) : i32
          %39 = llvm.mlir.constant(-3.40282347E+38 : f32) : f32
          %40 = llvm.mlir.constant(512 : i64) : i64
          %41 = llvm.mlir.constant(dense<0.000000e+00> : vector<1xf32>) : vector<1xf32>
          %42 = llvm.mlir.constant(9 : i64) : i64
          %43 = llvm.mlir.constant(7 : i64) : i64
          %44 = llvm.mlir.constant(6 : i64) : i64
          %45 = llvm.mlir.constant(5 : i64) : i64
          %46 = llvm.mlir.constant(4 : i64) : i64
          %47 = llvm.mlir.constant(2 : i64) : i64
          %48 = llvm.mlir.poison : vector<10xf32>
          %49 = llvm.mlir.poison : vector<2xf32>
          %50 = llvm.mlir.poison : vector<1xf32>
          %51 = llvm.mlir.constant(64 : i64) : i64
          %52 = llvm.mlir.constant(true) : i1
          %53 = llvm.mlir.constant(10 : i64) : i64
          %54 = llvm.mlir.constant(8 : i64) : i64
          %55 = llvm.mlir.constant(32 : i64) : i64
          %56 = llvm.mlir.addressof @__dynamic_shared_memory__ : !llvm.ptr<3>
          %57 = llvm.mlir.constant(0 : i64) : i64
          %58 = nvvm.read.ptx.sreg.tid.x range <i32, 0, 32> : i32
          %59 = llvm.sext %58 : i32 to i64
          %60 = llvm.mul %40, %54 : i64
          %61 = llvm.udiv %60, %55 : i64
          %62 = llvm.getelementptr %arg0[%61] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.intr.assume %52 ["align"(%62, %51 : !llvm.ptr<1>, i64)] : i1
          llvm.intr.assume %52 ["align"(%arg1, %51 : !llvm.ptr<1>, i64)] : i1
          %63 = llvm.trunc %59 : i64 to i32
          llvm.br ^bb1(%63 : i32)
        ^bb1(%64: i32):  // 2 preds: ^bb0, ^bb2
          %65 = llvm.icmp "slt" %64, %38 : i32
          llvm.cond_br %65, ^bb2, ^bb3
        ^bb2:  // pred: ^bb1
          %66 = llvm.getelementptr %arg0[%61] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %67 = llvm.mul %57, %53 : i64
          %68 = llvm.add %67, %57 : i64
          %69 = llvm.getelementptr %66[%68] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %70 = llvm.load %69 <alignment = 4> : !llvm.ptr<1> -> vector<10xf32>
          %71 = llvm.intr.vector.reduce.fmax(%70) : (vector<10xf32>) -> f32
          %72 = llvm.intr.maxnum(%71, %39) : (f32, f32) -> f32
          %73 = llvm.insertelement %72, %50[%36 : i32] : vector<1xf32>
          llvm.store %73, %56 <alignment = 4> : vector<1xf32>, !llvm.ptr<3>
          %74 = llvm.add %64, %37 overflow<nsw> : i32
          llvm.br ^bb1(%74 : i32)
        ^bb3:  // pred: ^bb1
          nvvm.barrier
          llvm.br ^bb4(%63 : i32)
        ^bb4(%75: i32):  // 2 preds: ^bb3, ^bb8
          %76 = llvm.icmp "slt" %75, %38 : i32
          llvm.cond_br %76, ^bb5, ^bb9
        ^bb5:  // pred: ^bb4
          %77 = llvm.load %56 <alignment = 4> : !llvm.ptr<3> -> vector<1xf32>
          %78 = llvm.extractelement %77[%57 : i64] : vector<1xf32>
          %79 = llvm.insertelement %78, %49[%36 : i32] : vector<2xf32>
          %80 = llvm.shufflevector %79, %49 [0, 0] : vector<2xf32> 
          llvm.br ^bb6(%36, %41 : i32, vector<1xf32>)
        ^bb6(%81: i32, %82: vector<1xf32>):  // 2 preds: ^bb5, ^bb7
          %83 = llvm.icmp "slt" %81, %35 : i32
          llvm.cond_br %83, ^bb7, ^bb8
        ^bb7:  // pred: ^bb6
          %84 = llvm.zext %81 : i32 to i64
          %85 = llvm.getelementptr %arg0[%61] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %86 = llvm.mul %57, %53 : i64
          %87 = llvm.add %86, %84 : i64
          %88 = llvm.getelementptr %85[%87] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %89 = llvm.load %88 <alignment = 4> : !llvm.ptr<1> -> vector<2xf32>
          %90 = llvm.fsub %89, %80 : vector<2xf32>
          %91 = llvm.fcmp "uge" %90, %23 : vector<2xf32>
          %92 = llvm.select %91, %90, %23 : vector<2xi1>, vector<2xf32>
          %93 = llvm.fcmp "ule" %92, %22 : vector<2xf32>
          %94 = llvm.select %93, %92, %22 : vector<2xi1>, vector<2xf32>
          %95 = llvm.extractelement %94[%57 : i64] : vector<2xf32>
          %96 = llvm.extractelement %31[%57 : i64] : vector<2xf32>
          %97 = llvm.extractelement %33[%57 : i64] : vector<2xf32>
          %98 = llvm.call @__nv_fmaf(%95, %96, %97) : (f32, f32, f32) -> f32
          %99 = llvm.insertelement %98, %49[%57 : i64] : vector<2xf32>
          %100 = llvm.extractelement %94[%0 : i64] : vector<2xf32>
          %101 = llvm.extractelement %31[%0 : i64] : vector<2xf32>
          %102 = llvm.extractelement %33[%0 : i64] : vector<2xf32>
          %103 = llvm.call @__nv_fmaf(%100, %101, %102) : (f32, f32, f32) -> f32
          %104 = llvm.insertelement %103, %99[%0 : i64] : vector<2xf32>
          %105 = llvm.extractelement %104[%57 : i64] : vector<2xf32>
          %106 = llvm.call @__nv_floorf(%105) : (f32) -> f32
          %107 = llvm.insertelement %106, %49[%57 : i64] : vector<2xf32>
          %108 = llvm.extractelement %104[%0 : i64] : vector<2xf32>
          %109 = llvm.call @__nv_floorf(%108) : (f32) -> f32
          %110 = llvm.insertelement %109, %107[%0 : i64] : vector<2xf32>
          %111 = llvm.fcmp "uge" %110, %21 : vector<2xf32>
          %112 = llvm.select %111, %110, %21 : vector<2xi1>, vector<2xf32>
          %113 = llvm.fcmp "ule" %112, %20 : vector<2xf32>
          %114 = llvm.select %113, %112, %20 : vector<2xi1>, vector<2xf32>
          %115 = llvm.extractelement %30[%57 : i64] : vector<2xf32>
          %116 = llvm.extractelement %114[%57 : i64] : vector<2xf32>
          %117 = llvm.extractelement %94[%57 : i64] : vector<2xf32>
          %118 = llvm.call @__nv_fmaf(%115, %116, %117) : (f32, f32, f32) -> f32
          %119 = llvm.insertelement %118, %49[%57 : i64] : vector<2xf32>
          %120 = llvm.extractelement %30[%0 : i64] : vector<2xf32>
          %121 = llvm.extractelement %114[%0 : i64] : vector<2xf32>
          %122 = llvm.extractelement %94[%0 : i64] : vector<2xf32>
          %123 = llvm.call @__nv_fmaf(%120, %121, %122) : (f32, f32, f32) -> f32
          %124 = llvm.insertelement %123, %119[%0 : i64] : vector<2xf32>
          %125 = llvm.extractelement %29[%57 : i64] : vector<2xf32>
          %126 = llvm.extractelement %114[%57 : i64] : vector<2xf32>
          %127 = llvm.extractelement %124[%57 : i64] : vector<2xf32>
          %128 = llvm.call @__nv_fmaf(%125, %126, %127) : (f32, f32, f32) -> f32
          %129 = llvm.insertelement %128, %49[%57 : i64] : vector<2xf32>
          %130 = llvm.extractelement %29[%0 : i64] : vector<2xf32>
          %131 = llvm.extractelement %114[%0 : i64] : vector<2xf32>
          %132 = llvm.extractelement %124[%0 : i64] : vector<2xf32>
          %133 = llvm.call @__nv_fmaf(%130, %131, %132) : (f32, f32, f32) -> f32
          %134 = llvm.insertelement %133, %129[%0 : i64] : vector<2xf32>
          %135 = llvm.extractelement %134[%57 : i64] : vector<2xf32>
          %136 = llvm.extractelement %28[%57 : i64] : vector<2xf32>
          %137 = llvm.extractelement %27[%57 : i64] : vector<2xf32>
          %138 = llvm.call @__nv_fmaf(%135, %136, %137) : (f32, f32, f32) -> f32
          %139 = llvm.insertelement %138, %49[%57 : i64] : vector<2xf32>
          %140 = llvm.extractelement %134[%0 : i64] : vector<2xf32>
          %141 = llvm.extractelement %28[%0 : i64] : vector<2xf32>
          %142 = llvm.extractelement %27[%0 : i64] : vector<2xf32>
          %143 = llvm.call @__nv_fmaf(%140, %141, %142) : (f32, f32, f32) -> f32
          %144 = llvm.insertelement %143, %139[%0 : i64] : vector<2xf32>
          %145 = llvm.extractelement %144[%57 : i64] : vector<2xf32>
          %146 = llvm.extractelement %134[%57 : i64] : vector<2xf32>
          %147 = llvm.extractelement %26[%57 : i64] : vector<2xf32>
          %148 = llvm.call @__nv_fmaf(%145, %146, %147) : (f32, f32, f32) -> f32
          %149 = llvm.insertelement %148, %49[%57 : i64] : vector<2xf32>
          %150 = llvm.extractelement %144[%0 : i64] : vector<2xf32>
          %151 = llvm.extractelement %134[%0 : i64] : vector<2xf32>
          %152 = llvm.extractelement %26[%0 : i64] : vector<2xf32>
          %153 = llvm.call @__nv_fmaf(%150, %151, %152) : (f32, f32, f32) -> f32
          %154 = llvm.insertelement %153, %149[%0 : i64] : vector<2xf32>
          %155 = llvm.extractelement %154[%57 : i64] : vector<2xf32>
          %156 = llvm.extractelement %134[%57 : i64] : vector<2xf32>
          %157 = llvm.extractelement %25[%57 : i64] : vector<2xf32>
          %158 = llvm.call @__nv_fmaf(%155, %156, %157) : (f32, f32, f32) -> f32
          %159 = llvm.insertelement %158, %49[%57 : i64] : vector<2xf32>
          %160 = llvm.extractelement %154[%0 : i64] : vector<2xf32>
          %161 = llvm.extractelement %134[%0 : i64] : vector<2xf32>
          %162 = llvm.extractelement %25[%0 : i64] : vector<2xf32>
          %163 = llvm.call @__nv_fmaf(%160, %161, %162) : (f32, f32, f32) -> f32
          %164 = llvm.insertelement %163, %159[%0 : i64] : vector<2xf32>
          %165 = llvm.extractelement %164[%57 : i64] : vector<2xf32>
          %166 = llvm.extractelement %134[%57 : i64] : vector<2xf32>
          %167 = llvm.extractelement %24[%57 : i64] : vector<2xf32>
          %168 = llvm.call @__nv_fmaf(%165, %166, %167) : (f32, f32, f32) -> f32
          %169 = llvm.insertelement %168, %49[%57 : i64] : vector<2xf32>
          %170 = llvm.extractelement %164[%0 : i64] : vector<2xf32>
          %171 = llvm.extractelement %134[%0 : i64] : vector<2xf32>
          %172 = llvm.extractelement %24[%0 : i64] : vector<2xf32>
          %173 = llvm.call @__nv_fmaf(%170, %171, %172) : (f32, f32, f32) -> f32
          %174 = llvm.insertelement %173, %169[%0 : i64] : vector<2xf32>
          %175 = llvm.extractelement %174[%57 : i64] : vector<2xf32>
          %176 = llvm.extractelement %134[%57 : i64] : vector<2xf32>
          %177 = llvm.extractelement %33[%57 : i64] : vector<2xf32>
          %178 = llvm.call @__nv_fmaf(%175, %176, %177) : (f32, f32, f32) -> f32
          %179 = llvm.insertelement %178, %49[%57 : i64] : vector<2xf32>
          %180 = llvm.extractelement %174[%0 : i64] : vector<2xf32>
          %181 = llvm.extractelement %134[%0 : i64] : vector<2xf32>
          %182 = llvm.extractelement %33[%0 : i64] : vector<2xf32>
          %183 = llvm.call @__nv_fmaf(%180, %181, %182) : (f32, f32, f32) -> f32
          %184 = llvm.insertelement %183, %179[%0 : i64] : vector<2xf32>
          %185 = llvm.fmul %134, %134 : vector<2xf32>
          %186 = llvm.extractelement %184[%57 : i64] : vector<2xf32>
          %187 = llvm.extractelement %185[%57 : i64] : vector<2xf32>
          %188 = llvm.extractelement %134[%57 : i64] : vector<2xf32>
          %189 = llvm.call @__nv_fmaf(%186, %187, %188) : (f32, f32, f32) -> f32
          %190 = llvm.insertelement %189, %49[%57 : i64] : vector<2xf32>
          %191 = llvm.extractelement %184[%0 : i64] : vector<2xf32>
          %192 = llvm.extractelement %185[%0 : i64] : vector<2xf32>
          %193 = llvm.extractelement %134[%0 : i64] : vector<2xf32>
          %194 = llvm.call @__nv_fmaf(%191, %192, %193) : (f32, f32, f32) -> f32
          %195 = llvm.insertelement %194, %190[%0 : i64] : vector<2xf32>
          %196 = llvm.fadd %195, %32 : vector<2xf32>
          %197 = llvm.fptosi %114 : vector<2xf32> to vector<2xi32>
          %198 = llvm.add %197, %18 : vector<2xi32>
          %199 = llvm.shl %198, %19 : vector<2xi32>
          %200 = llvm.bitcast %199 : vector<2xi32> to vector<2xf32>
          %201 = llvm.fmul %196, %200 : vector<2xf32>
          %202 = llvm.extractelement %82[%57 : i64] : vector<1xf32>
          %203 = llvm.intr.vector.reduce.fadd(%202, %201) : (f32, vector<2xf32>) -> f32
          %204 = llvm.insertelement %203, %50[%36 : i32] : vector<1xf32>
          %205 = llvm.add %81, %34 overflow<nsw> : i32
          llvm.br ^bb6(%205, %204 : i32, vector<1xf32>)
        ^bb8:  // pred: ^bb6
          %206 = llvm.getelementptr %arg0[%61] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %207 = llvm.mul %57, %53 : i64
          %208 = llvm.add %207, %57 : i64
          %209 = llvm.getelementptr %206[%208] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          %210 = llvm.load %209 <alignment = 4> : !llvm.ptr<1> -> vector<10xf32>
          %211 = llvm.insertelement %78, %48[%36 : i32] : vector<10xf32>
          %212 = llvm.shufflevector %211, %48 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %213 = llvm.fsub %210, %212 : vector<10xf32>
          %214 = llvm.fcmp "uge" %213, %7 : vector<10xf32>
          %215 = llvm.select %214, %213, %7 : vector<10xi1>, vector<10xf32>
          %216 = llvm.fcmp "ule" %215, %6 : vector<10xf32>
          %217 = llvm.select %216, %215, %6 : vector<10xi1>, vector<10xf32>
          %218 = llvm.extractelement %217[%57 : i64] : vector<10xf32>
          %219 = llvm.extractelement %15[%57 : i64] : vector<10xf32>
          %220 = llvm.extractelement %17[%57 : i64] : vector<10xf32>
          %221 = llvm.call @__nv_fmaf(%218, %219, %220) : (f32, f32, f32) -> f32
          %222 = llvm.insertelement %221, %48[%57 : i64] : vector<10xf32>
          %223 = llvm.extractelement %217[%0 : i64] : vector<10xf32>
          %224 = llvm.extractelement %15[%0 : i64] : vector<10xf32>
          %225 = llvm.extractelement %17[%0 : i64] : vector<10xf32>
          %226 = llvm.call @__nv_fmaf(%223, %224, %225) : (f32, f32, f32) -> f32
          %227 = llvm.insertelement %226, %222[%0 : i64] : vector<10xf32>
          %228 = llvm.extractelement %217[%47 : i64] : vector<10xf32>
          %229 = llvm.extractelement %15[%47 : i64] : vector<10xf32>
          %230 = llvm.extractelement %17[%47 : i64] : vector<10xf32>
          %231 = llvm.call @__nv_fmaf(%228, %229, %230) : (f32, f32, f32) -> f32
          %232 = llvm.insertelement %231, %227[%47 : i64] : vector<10xf32>
          %233 = llvm.extractelement %217[%1 : i64] : vector<10xf32>
          %234 = llvm.extractelement %15[%1 : i64] : vector<10xf32>
          %235 = llvm.extractelement %17[%1 : i64] : vector<10xf32>
          %236 = llvm.call @__nv_fmaf(%233, %234, %235) : (f32, f32, f32) -> f32
          %237 = llvm.insertelement %236, %232[%1 : i64] : vector<10xf32>
          %238 = llvm.extractelement %217[%46 : i64] : vector<10xf32>
          %239 = llvm.extractelement %15[%46 : i64] : vector<10xf32>
          %240 = llvm.extractelement %17[%46 : i64] : vector<10xf32>
          %241 = llvm.call @__nv_fmaf(%238, %239, %240) : (f32, f32, f32) -> f32
          %242 = llvm.insertelement %241, %237[%46 : i64] : vector<10xf32>
          %243 = llvm.extractelement %217[%45 : i64] : vector<10xf32>
          %244 = llvm.extractelement %15[%45 : i64] : vector<10xf32>
          %245 = llvm.extractelement %17[%45 : i64] : vector<10xf32>
          %246 = llvm.call @__nv_fmaf(%243, %244, %245) : (f32, f32, f32) -> f32
          %247 = llvm.insertelement %246, %242[%45 : i64] : vector<10xf32>
          %248 = llvm.extractelement %217[%44 : i64] : vector<10xf32>
          %249 = llvm.extractelement %15[%44 : i64] : vector<10xf32>
          %250 = llvm.extractelement %17[%44 : i64] : vector<10xf32>
          %251 = llvm.call @__nv_fmaf(%248, %249, %250) : (f32, f32, f32) -> f32
          %252 = llvm.insertelement %251, %247[%44 : i64] : vector<10xf32>
          %253 = llvm.extractelement %217[%43 : i64] : vector<10xf32>
          %254 = llvm.extractelement %15[%43 : i64] : vector<10xf32>
          %255 = llvm.extractelement %17[%43 : i64] : vector<10xf32>
          %256 = llvm.call @__nv_fmaf(%253, %254, %255) : (f32, f32, f32) -> f32
          %257 = llvm.insertelement %256, %252[%43 : i64] : vector<10xf32>
          %258 = llvm.extractelement %217[%54 : i64] : vector<10xf32>
          %259 = llvm.extractelement %15[%54 : i64] : vector<10xf32>
          %260 = llvm.extractelement %17[%54 : i64] : vector<10xf32>
          %261 = llvm.call @__nv_fmaf(%258, %259, %260) : (f32, f32, f32) -> f32
          %262 = llvm.insertelement %261, %257[%54 : i64] : vector<10xf32>
          %263 = llvm.extractelement %217[%42 : i64] : vector<10xf32>
          %264 = llvm.extractelement %15[%42 : i64] : vector<10xf32>
          %265 = llvm.extractelement %17[%42 : i64] : vector<10xf32>
          %266 = llvm.call @__nv_fmaf(%263, %264, %265) : (f32, f32, f32) -> f32
          %267 = llvm.insertelement %266, %262[%42 : i64] : vector<10xf32>
          %268 = llvm.extractelement %267[%57 : i64] : vector<10xf32>
          %269 = llvm.call @__nv_floorf(%268) : (f32) -> f32
          %270 = llvm.insertelement %269, %48[%57 : i64] : vector<10xf32>
          %271 = llvm.extractelement %267[%0 : i64] : vector<10xf32>
          %272 = llvm.call @__nv_floorf(%271) : (f32) -> f32
          %273 = llvm.insertelement %272, %270[%0 : i64] : vector<10xf32>
          %274 = llvm.extractelement %267[%47 : i64] : vector<10xf32>
          %275 = llvm.call @__nv_floorf(%274) : (f32) -> f32
          %276 = llvm.insertelement %275, %273[%47 : i64] : vector<10xf32>
          %277 = llvm.extractelement %267[%1 : i64] : vector<10xf32>
          %278 = llvm.call @__nv_floorf(%277) : (f32) -> f32
          %279 = llvm.insertelement %278, %276[%1 : i64] : vector<10xf32>
          %280 = llvm.extractelement %267[%46 : i64] : vector<10xf32>
          %281 = llvm.call @__nv_floorf(%280) : (f32) -> f32
          %282 = llvm.insertelement %281, %279[%46 : i64] : vector<10xf32>
          %283 = llvm.extractelement %267[%45 : i64] : vector<10xf32>
          %284 = llvm.call @__nv_floorf(%283) : (f32) -> f32
          %285 = llvm.insertelement %284, %282[%45 : i64] : vector<10xf32>
          %286 = llvm.extractelement %267[%44 : i64] : vector<10xf32>
          %287 = llvm.call @__nv_floorf(%286) : (f32) -> f32
          %288 = llvm.insertelement %287, %285[%44 : i64] : vector<10xf32>
          %289 = llvm.extractelement %267[%43 : i64] : vector<10xf32>
          %290 = llvm.call @__nv_floorf(%289) : (f32) -> f32
          %291 = llvm.insertelement %290, %288[%43 : i64] : vector<10xf32>
          %292 = llvm.extractelement %267[%54 : i64] : vector<10xf32>
          %293 = llvm.call @__nv_floorf(%292) : (f32) -> f32
          %294 = llvm.insertelement %293, %291[%54 : i64] : vector<10xf32>
          %295 = llvm.extractelement %267[%42 : i64] : vector<10xf32>
          %296 = llvm.call @__nv_floorf(%295) : (f32) -> f32
          %297 = llvm.insertelement %296, %294[%42 : i64] : vector<10xf32>
          %298 = llvm.fcmp "uge" %297, %5 : vector<10xf32>
          %299 = llvm.select %298, %297, %5 : vector<10xi1>, vector<10xf32>
          %300 = llvm.fcmp "ule" %299, %4 : vector<10xf32>
          %301 = llvm.select %300, %299, %4 : vector<10xi1>, vector<10xf32>
          %302 = llvm.extractelement %14[%57 : i64] : vector<10xf32>
          %303 = llvm.extractelement %301[%57 : i64] : vector<10xf32>
          %304 = llvm.extractelement %217[%57 : i64] : vector<10xf32>
          %305 = llvm.call @__nv_fmaf(%302, %303, %304) : (f32, f32, f32) -> f32
          %306 = llvm.insertelement %305, %48[%57 : i64] : vector<10xf32>
          %307 = llvm.extractelement %14[%0 : i64] : vector<10xf32>
          %308 = llvm.extractelement %301[%0 : i64] : vector<10xf32>
          %309 = llvm.extractelement %217[%0 : i64] : vector<10xf32>
          %310 = llvm.call @__nv_fmaf(%307, %308, %309) : (f32, f32, f32) -> f32
          %311 = llvm.insertelement %310, %306[%0 : i64] : vector<10xf32>
          %312 = llvm.extractelement %14[%47 : i64] : vector<10xf32>
          %313 = llvm.extractelement %301[%47 : i64] : vector<10xf32>
          %314 = llvm.extractelement %217[%47 : i64] : vector<10xf32>
          %315 = llvm.call @__nv_fmaf(%312, %313, %314) : (f32, f32, f32) -> f32
          %316 = llvm.insertelement %315, %311[%47 : i64] : vector<10xf32>
          %317 = llvm.extractelement %14[%1 : i64] : vector<10xf32>
          %318 = llvm.extractelement %301[%1 : i64] : vector<10xf32>
          %319 = llvm.extractelement %217[%1 : i64] : vector<10xf32>
          %320 = llvm.call @__nv_fmaf(%317, %318, %319) : (f32, f32, f32) -> f32
          %321 = llvm.insertelement %320, %316[%1 : i64] : vector<10xf32>
          %322 = llvm.extractelement %14[%46 : i64] : vector<10xf32>
          %323 = llvm.extractelement %301[%46 : i64] : vector<10xf32>
          %324 = llvm.extractelement %217[%46 : i64] : vector<10xf32>
          %325 = llvm.call @__nv_fmaf(%322, %323, %324) : (f32, f32, f32) -> f32
          %326 = llvm.insertelement %325, %321[%46 : i64] : vector<10xf32>
          %327 = llvm.extractelement %14[%45 : i64] : vector<10xf32>
          %328 = llvm.extractelement %301[%45 : i64] : vector<10xf32>
          %329 = llvm.extractelement %217[%45 : i64] : vector<10xf32>
          %330 = llvm.call @__nv_fmaf(%327, %328, %329) : (f32, f32, f32) -> f32
          %331 = llvm.insertelement %330, %326[%45 : i64] : vector<10xf32>
          %332 = llvm.extractelement %14[%44 : i64] : vector<10xf32>
          %333 = llvm.extractelement %301[%44 : i64] : vector<10xf32>
          %334 = llvm.extractelement %217[%44 : i64] : vector<10xf32>
          %335 = llvm.call @__nv_fmaf(%332, %333, %334) : (f32, f32, f32) -> f32
          %336 = llvm.insertelement %335, %331[%44 : i64] : vector<10xf32>
          %337 = llvm.extractelement %14[%43 : i64] : vector<10xf32>
          %338 = llvm.extractelement %301[%43 : i64] : vector<10xf32>
          %339 = llvm.extractelement %217[%43 : i64] : vector<10xf32>
          %340 = llvm.call @__nv_fmaf(%337, %338, %339) : (f32, f32, f32) -> f32
          %341 = llvm.insertelement %340, %336[%43 : i64] : vector<10xf32>
          %342 = llvm.extractelement %14[%54 : i64] : vector<10xf32>
          %343 = llvm.extractelement %301[%54 : i64] : vector<10xf32>
          %344 = llvm.extractelement %217[%54 : i64] : vector<10xf32>
          %345 = llvm.call @__nv_fmaf(%342, %343, %344) : (f32, f32, f32) -> f32
          %346 = llvm.insertelement %345, %341[%54 : i64] : vector<10xf32>
          %347 = llvm.extractelement %14[%42 : i64] : vector<10xf32>
          %348 = llvm.extractelement %301[%42 : i64] : vector<10xf32>
          %349 = llvm.extractelement %217[%42 : i64] : vector<10xf32>
          %350 = llvm.call @__nv_fmaf(%347, %348, %349) : (f32, f32, f32) -> f32
          %351 = llvm.insertelement %350, %346[%42 : i64] : vector<10xf32>
          %352 = llvm.extractelement %13[%57 : i64] : vector<10xf32>
          %353 = llvm.extractelement %301[%57 : i64] : vector<10xf32>
          %354 = llvm.extractelement %351[%57 : i64] : vector<10xf32>
          %355 = llvm.call @__nv_fmaf(%352, %353, %354) : (f32, f32, f32) -> f32
          %356 = llvm.insertelement %355, %48[%57 : i64] : vector<10xf32>
          %357 = llvm.extractelement %13[%0 : i64] : vector<10xf32>
          %358 = llvm.extractelement %301[%0 : i64] : vector<10xf32>
          %359 = llvm.extractelement %351[%0 : i64] : vector<10xf32>
          %360 = llvm.call @__nv_fmaf(%357, %358, %359) : (f32, f32, f32) -> f32
          %361 = llvm.insertelement %360, %356[%0 : i64] : vector<10xf32>
          %362 = llvm.extractelement %13[%47 : i64] : vector<10xf32>
          %363 = llvm.extractelement %301[%47 : i64] : vector<10xf32>
          %364 = llvm.extractelement %351[%47 : i64] : vector<10xf32>
          %365 = llvm.call @__nv_fmaf(%362, %363, %364) : (f32, f32, f32) -> f32
          %366 = llvm.insertelement %365, %361[%47 : i64] : vector<10xf32>
          %367 = llvm.extractelement %13[%1 : i64] : vector<10xf32>
          %368 = llvm.extractelement %301[%1 : i64] : vector<10xf32>
          %369 = llvm.extractelement %351[%1 : i64] : vector<10xf32>
          %370 = llvm.call @__nv_fmaf(%367, %368, %369) : (f32, f32, f32) -> f32
          %371 = llvm.insertelement %370, %366[%1 : i64] : vector<10xf32>
          %372 = llvm.extractelement %13[%46 : i64] : vector<10xf32>
          %373 = llvm.extractelement %301[%46 : i64] : vector<10xf32>
          %374 = llvm.extractelement %351[%46 : i64] : vector<10xf32>
          %375 = llvm.call @__nv_fmaf(%372, %373, %374) : (f32, f32, f32) -> f32
          %376 = llvm.insertelement %375, %371[%46 : i64] : vector<10xf32>
          %377 = llvm.extractelement %13[%45 : i64] : vector<10xf32>
          %378 = llvm.extractelement %301[%45 : i64] : vector<10xf32>
          %379 = llvm.extractelement %351[%45 : i64] : vector<10xf32>
          %380 = llvm.call @__nv_fmaf(%377, %378, %379) : (f32, f32, f32) -> f32
          %381 = llvm.insertelement %380, %376[%45 : i64] : vector<10xf32>
          %382 = llvm.extractelement %13[%44 : i64] : vector<10xf32>
          %383 = llvm.extractelement %301[%44 : i64] : vector<10xf32>
          %384 = llvm.extractelement %351[%44 : i64] : vector<10xf32>
          %385 = llvm.call @__nv_fmaf(%382, %383, %384) : (f32, f32, f32) -> f32
          %386 = llvm.insertelement %385, %381[%44 : i64] : vector<10xf32>
          %387 = llvm.extractelement %13[%43 : i64] : vector<10xf32>
          %388 = llvm.extractelement %301[%43 : i64] : vector<10xf32>
          %389 = llvm.extractelement %351[%43 : i64] : vector<10xf32>
          %390 = llvm.call @__nv_fmaf(%387, %388, %389) : (f32, f32, f32) -> f32
          %391 = llvm.insertelement %390, %386[%43 : i64] : vector<10xf32>
          %392 = llvm.extractelement %13[%54 : i64] : vector<10xf32>
          %393 = llvm.extractelement %301[%54 : i64] : vector<10xf32>
          %394 = llvm.extractelement %351[%54 : i64] : vector<10xf32>
          %395 = llvm.call @__nv_fmaf(%392, %393, %394) : (f32, f32, f32) -> f32
          %396 = llvm.insertelement %395, %391[%54 : i64] : vector<10xf32>
          %397 = llvm.extractelement %13[%42 : i64] : vector<10xf32>
          %398 = llvm.extractelement %301[%42 : i64] : vector<10xf32>
          %399 = llvm.extractelement %351[%42 : i64] : vector<10xf32>
          %400 = llvm.call @__nv_fmaf(%397, %398, %399) : (f32, f32, f32) -> f32
          %401 = llvm.insertelement %400, %396[%42 : i64] : vector<10xf32>
          %402 = llvm.extractelement %401[%57 : i64] : vector<10xf32>
          %403 = llvm.extractelement %12[%57 : i64] : vector<10xf32>
          %404 = llvm.extractelement %11[%57 : i64] : vector<10xf32>
          %405 = llvm.call @__nv_fmaf(%402, %403, %404) : (f32, f32, f32) -> f32
          %406 = llvm.insertelement %405, %48[%57 : i64] : vector<10xf32>
          %407 = llvm.extractelement %401[%0 : i64] : vector<10xf32>
          %408 = llvm.extractelement %12[%0 : i64] : vector<10xf32>
          %409 = llvm.extractelement %11[%0 : i64] : vector<10xf32>
          %410 = llvm.call @__nv_fmaf(%407, %408, %409) : (f32, f32, f32) -> f32
          %411 = llvm.insertelement %410, %406[%0 : i64] : vector<10xf32>
          %412 = llvm.extractelement %401[%47 : i64] : vector<10xf32>
          %413 = llvm.extractelement %12[%47 : i64] : vector<10xf32>
          %414 = llvm.extractelement %11[%47 : i64] : vector<10xf32>
          %415 = llvm.call @__nv_fmaf(%412, %413, %414) : (f32, f32, f32) -> f32
          %416 = llvm.insertelement %415, %411[%47 : i64] : vector<10xf32>
          %417 = llvm.extractelement %401[%1 : i64] : vector<10xf32>
          %418 = llvm.extractelement %12[%1 : i64] : vector<10xf32>
          %419 = llvm.extractelement %11[%1 : i64] : vector<10xf32>
          %420 = llvm.call @__nv_fmaf(%417, %418, %419) : (f32, f32, f32) -> f32
          %421 = llvm.insertelement %420, %416[%1 : i64] : vector<10xf32>
          %422 = llvm.extractelement %401[%46 : i64] : vector<10xf32>
          %423 = llvm.extractelement %12[%46 : i64] : vector<10xf32>
          %424 = llvm.extractelement %11[%46 : i64] : vector<10xf32>
          %425 = llvm.call @__nv_fmaf(%422, %423, %424) : (f32, f32, f32) -> f32
          %426 = llvm.insertelement %425, %421[%46 : i64] : vector<10xf32>
          %427 = llvm.extractelement %401[%45 : i64] : vector<10xf32>
          %428 = llvm.extractelement %12[%45 : i64] : vector<10xf32>
          %429 = llvm.extractelement %11[%45 : i64] : vector<10xf32>
          %430 = llvm.call @__nv_fmaf(%427, %428, %429) : (f32, f32, f32) -> f32
          %431 = llvm.insertelement %430, %426[%45 : i64] : vector<10xf32>
          %432 = llvm.extractelement %401[%44 : i64] : vector<10xf32>
          %433 = llvm.extractelement %12[%44 : i64] : vector<10xf32>
          %434 = llvm.extractelement %11[%44 : i64] : vector<10xf32>
          %435 = llvm.call @__nv_fmaf(%432, %433, %434) : (f32, f32, f32) -> f32
          %436 = llvm.insertelement %435, %431[%44 : i64] : vector<10xf32>
          %437 = llvm.extractelement %401[%43 : i64] : vector<10xf32>
          %438 = llvm.extractelement %12[%43 : i64] : vector<10xf32>
          %439 = llvm.extractelement %11[%43 : i64] : vector<10xf32>
          %440 = llvm.call @__nv_fmaf(%437, %438, %439) : (f32, f32, f32) -> f32
          %441 = llvm.insertelement %440, %436[%43 : i64] : vector<10xf32>
          %442 = llvm.extractelement %401[%54 : i64] : vector<10xf32>
          %443 = llvm.extractelement %12[%54 : i64] : vector<10xf32>
          %444 = llvm.extractelement %11[%54 : i64] : vector<10xf32>
          %445 = llvm.call @__nv_fmaf(%442, %443, %444) : (f32, f32, f32) -> f32
          %446 = llvm.insertelement %445, %441[%54 : i64] : vector<10xf32>
          %447 = llvm.extractelement %401[%42 : i64] : vector<10xf32>
          %448 = llvm.extractelement %12[%42 : i64] : vector<10xf32>
          %449 = llvm.extractelement %11[%42 : i64] : vector<10xf32>
          %450 = llvm.call @__nv_fmaf(%447, %448, %449) : (f32, f32, f32) -> f32
          %451 = llvm.insertelement %450, %446[%42 : i64] : vector<10xf32>
          %452 = llvm.extractelement %451[%57 : i64] : vector<10xf32>
          %453 = llvm.extractelement %401[%57 : i64] : vector<10xf32>
          %454 = llvm.extractelement %10[%57 : i64] : vector<10xf32>
          %455 = llvm.call @__nv_fmaf(%452, %453, %454) : (f32, f32, f32) -> f32
          %456 = llvm.insertelement %455, %48[%57 : i64] : vector<10xf32>
          %457 = llvm.extractelement %451[%0 : i64] : vector<10xf32>
          %458 = llvm.extractelement %401[%0 : i64] : vector<10xf32>
          %459 = llvm.extractelement %10[%0 : i64] : vector<10xf32>
          %460 = llvm.call @__nv_fmaf(%457, %458, %459) : (f32, f32, f32) -> f32
          %461 = llvm.insertelement %460, %456[%0 : i64] : vector<10xf32>
          %462 = llvm.extractelement %451[%47 : i64] : vector<10xf32>
          %463 = llvm.extractelement %401[%47 : i64] : vector<10xf32>
          %464 = llvm.extractelement %10[%47 : i64] : vector<10xf32>
          %465 = llvm.call @__nv_fmaf(%462, %463, %464) : (f32, f32, f32) -> f32
          %466 = llvm.insertelement %465, %461[%47 : i64] : vector<10xf32>
          %467 = llvm.extractelement %451[%1 : i64] : vector<10xf32>
          %468 = llvm.extractelement %401[%1 : i64] : vector<10xf32>
          %469 = llvm.extractelement %10[%1 : i64] : vector<10xf32>
          %470 = llvm.call @__nv_fmaf(%467, %468, %469) : (f32, f32, f32) -> f32
          %471 = llvm.insertelement %470, %466[%1 : i64] : vector<10xf32>
          %472 = llvm.extractelement %451[%46 : i64] : vector<10xf32>
          %473 = llvm.extractelement %401[%46 : i64] : vector<10xf32>
          %474 = llvm.extractelement %10[%46 : i64] : vector<10xf32>
          %475 = llvm.call @__nv_fmaf(%472, %473, %474) : (f32, f32, f32) -> f32
          %476 = llvm.insertelement %475, %471[%46 : i64] : vector<10xf32>
          %477 = llvm.extractelement %451[%45 : i64] : vector<10xf32>
          %478 = llvm.extractelement %401[%45 : i64] : vector<10xf32>
          %479 = llvm.extractelement %10[%45 : i64] : vector<10xf32>
          %480 = llvm.call @__nv_fmaf(%477, %478, %479) : (f32, f32, f32) -> f32
          %481 = llvm.insertelement %480, %476[%45 : i64] : vector<10xf32>
          %482 = llvm.extractelement %451[%44 : i64] : vector<10xf32>
          %483 = llvm.extractelement %401[%44 : i64] : vector<10xf32>
          %484 = llvm.extractelement %10[%44 : i64] : vector<10xf32>
          %485 = llvm.call @__nv_fmaf(%482, %483, %484) : (f32, f32, f32) -> f32
          %486 = llvm.insertelement %485, %481[%44 : i64] : vector<10xf32>
          %487 = llvm.extractelement %451[%43 : i64] : vector<10xf32>
          %488 = llvm.extractelement %401[%43 : i64] : vector<10xf32>
          %489 = llvm.extractelement %10[%43 : i64] : vector<10xf32>
          %490 = llvm.call @__nv_fmaf(%487, %488, %489) : (f32, f32, f32) -> f32
          %491 = llvm.insertelement %490, %486[%43 : i64] : vector<10xf32>
          %492 = llvm.extractelement %451[%54 : i64] : vector<10xf32>
          %493 = llvm.extractelement %401[%54 : i64] : vector<10xf32>
          %494 = llvm.extractelement %10[%54 : i64] : vector<10xf32>
          %495 = llvm.call @__nv_fmaf(%492, %493, %494) : (f32, f32, f32) -> f32
          %496 = llvm.insertelement %495, %491[%54 : i64] : vector<10xf32>
          %497 = llvm.extractelement %451[%42 : i64] : vector<10xf32>
          %498 = llvm.extractelement %401[%42 : i64] : vector<10xf32>
          %499 = llvm.extractelement %10[%42 : i64] : vector<10xf32>
          %500 = llvm.call @__nv_fmaf(%497, %498, %499) : (f32, f32, f32) -> f32
          %501 = llvm.insertelement %500, %496[%42 : i64] : vector<10xf32>
          %502 = llvm.extractelement %501[%57 : i64] : vector<10xf32>
          %503 = llvm.extractelement %401[%57 : i64] : vector<10xf32>
          %504 = llvm.extractelement %9[%57 : i64] : vector<10xf32>
          %505 = llvm.call @__nv_fmaf(%502, %503, %504) : (f32, f32, f32) -> f32
          %506 = llvm.insertelement %505, %48[%57 : i64] : vector<10xf32>
          %507 = llvm.extractelement %501[%0 : i64] : vector<10xf32>
          %508 = llvm.extractelement %401[%0 : i64] : vector<10xf32>
          %509 = llvm.extractelement %9[%0 : i64] : vector<10xf32>
          %510 = llvm.call @__nv_fmaf(%507, %508, %509) : (f32, f32, f32) -> f32
          %511 = llvm.insertelement %510, %506[%0 : i64] : vector<10xf32>
          %512 = llvm.extractelement %501[%47 : i64] : vector<10xf32>
          %513 = llvm.extractelement %401[%47 : i64] : vector<10xf32>
          %514 = llvm.extractelement %9[%47 : i64] : vector<10xf32>
          %515 = llvm.call @__nv_fmaf(%512, %513, %514) : (f32, f32, f32) -> f32
          %516 = llvm.insertelement %515, %511[%47 : i64] : vector<10xf32>
          %517 = llvm.extractelement %501[%1 : i64] : vector<10xf32>
          %518 = llvm.extractelement %401[%1 : i64] : vector<10xf32>
          %519 = llvm.extractelement %9[%1 : i64] : vector<10xf32>
          %520 = llvm.call @__nv_fmaf(%517, %518, %519) : (f32, f32, f32) -> f32
          %521 = llvm.insertelement %520, %516[%1 : i64] : vector<10xf32>
          %522 = llvm.extractelement %501[%46 : i64] : vector<10xf32>
          %523 = llvm.extractelement %401[%46 : i64] : vector<10xf32>
          %524 = llvm.extractelement %9[%46 : i64] : vector<10xf32>
          %525 = llvm.call @__nv_fmaf(%522, %523, %524) : (f32, f32, f32) -> f32
          %526 = llvm.insertelement %525, %521[%46 : i64] : vector<10xf32>
          %527 = llvm.extractelement %501[%45 : i64] : vector<10xf32>
          %528 = llvm.extractelement %401[%45 : i64] : vector<10xf32>
          %529 = llvm.extractelement %9[%45 : i64] : vector<10xf32>
          %530 = llvm.call @__nv_fmaf(%527, %528, %529) : (f32, f32, f32) -> f32
          %531 = llvm.insertelement %530, %526[%45 : i64] : vector<10xf32>
          %532 = llvm.extractelement %501[%44 : i64] : vector<10xf32>
          %533 = llvm.extractelement %401[%44 : i64] : vector<10xf32>
          %534 = llvm.extractelement %9[%44 : i64] : vector<10xf32>
          %535 = llvm.call @__nv_fmaf(%532, %533, %534) : (f32, f32, f32) -> f32
          %536 = llvm.insertelement %535, %531[%44 : i64] : vector<10xf32>
          %537 = llvm.extractelement %501[%43 : i64] : vector<10xf32>
          %538 = llvm.extractelement %401[%43 : i64] : vector<10xf32>
          %539 = llvm.extractelement %9[%43 : i64] : vector<10xf32>
          %540 = llvm.call @__nv_fmaf(%537, %538, %539) : (f32, f32, f32) -> f32
          %541 = llvm.insertelement %540, %536[%43 : i64] : vector<10xf32>
          %542 = llvm.extractelement %501[%54 : i64] : vector<10xf32>
          %543 = llvm.extractelement %401[%54 : i64] : vector<10xf32>
          %544 = llvm.extractelement %9[%54 : i64] : vector<10xf32>
          %545 = llvm.call @__nv_fmaf(%542, %543, %544) : (f32, f32, f32) -> f32
          %546 = llvm.insertelement %545, %541[%54 : i64] : vector<10xf32>
          %547 = llvm.extractelement %501[%42 : i64] : vector<10xf32>
          %548 = llvm.extractelement %401[%42 : i64] : vector<10xf32>
          %549 = llvm.extractelement %9[%42 : i64] : vector<10xf32>
          %550 = llvm.call @__nv_fmaf(%547, %548, %549) : (f32, f32, f32) -> f32
          %551 = llvm.insertelement %550, %546[%42 : i64] : vector<10xf32>
          %552 = llvm.extractelement %551[%57 : i64] : vector<10xf32>
          %553 = llvm.extractelement %401[%57 : i64] : vector<10xf32>
          %554 = llvm.extractelement %8[%57 : i64] : vector<10xf32>
          %555 = llvm.call @__nv_fmaf(%552, %553, %554) : (f32, f32, f32) -> f32
          %556 = llvm.insertelement %555, %48[%57 : i64] : vector<10xf32>
          %557 = llvm.extractelement %551[%0 : i64] : vector<10xf32>
          %558 = llvm.extractelement %401[%0 : i64] : vector<10xf32>
          %559 = llvm.extractelement %8[%0 : i64] : vector<10xf32>
          %560 = llvm.call @__nv_fmaf(%557, %558, %559) : (f32, f32, f32) -> f32
          %561 = llvm.insertelement %560, %556[%0 : i64] : vector<10xf32>
          %562 = llvm.extractelement %551[%47 : i64] : vector<10xf32>
          %563 = llvm.extractelement %401[%47 : i64] : vector<10xf32>
          %564 = llvm.extractelement %8[%47 : i64] : vector<10xf32>
          %565 = llvm.call @__nv_fmaf(%562, %563, %564) : (f32, f32, f32) -> f32
          %566 = llvm.insertelement %565, %561[%47 : i64] : vector<10xf32>
          %567 = llvm.extractelement %551[%1 : i64] : vector<10xf32>
          %568 = llvm.extractelement %401[%1 : i64] : vector<10xf32>
          %569 = llvm.extractelement %8[%1 : i64] : vector<10xf32>
          %570 = llvm.call @__nv_fmaf(%567, %568, %569) : (f32, f32, f32) -> f32
          %571 = llvm.insertelement %570, %566[%1 : i64] : vector<10xf32>
          %572 = llvm.extractelement %551[%46 : i64] : vector<10xf32>
          %573 = llvm.extractelement %401[%46 : i64] : vector<10xf32>
          %574 = llvm.extractelement %8[%46 : i64] : vector<10xf32>
          %575 = llvm.call @__nv_fmaf(%572, %573, %574) : (f32, f32, f32) -> f32
          %576 = llvm.insertelement %575, %571[%46 : i64] : vector<10xf32>
          %577 = llvm.extractelement %551[%45 : i64] : vector<10xf32>
          %578 = llvm.extractelement %401[%45 : i64] : vector<10xf32>
          %579 = llvm.extractelement %8[%45 : i64] : vector<10xf32>
          %580 = llvm.call @__nv_fmaf(%577, %578, %579) : (f32, f32, f32) -> f32
          %581 = llvm.insertelement %580, %576[%45 : i64] : vector<10xf32>
          %582 = llvm.extractelement %551[%44 : i64] : vector<10xf32>
          %583 = llvm.extractelement %401[%44 : i64] : vector<10xf32>
          %584 = llvm.extractelement %8[%44 : i64] : vector<10xf32>
          %585 = llvm.call @__nv_fmaf(%582, %583, %584) : (f32, f32, f32) -> f32
          %586 = llvm.insertelement %585, %581[%44 : i64] : vector<10xf32>
          %587 = llvm.extractelement %551[%43 : i64] : vector<10xf32>
          %588 = llvm.extractelement %401[%43 : i64] : vector<10xf32>
          %589 = llvm.extractelement %8[%43 : i64] : vector<10xf32>
          %590 = llvm.call @__nv_fmaf(%587, %588, %589) : (f32, f32, f32) -> f32
          %591 = llvm.insertelement %590, %586[%43 : i64] : vector<10xf32>
          %592 = llvm.extractelement %551[%54 : i64] : vector<10xf32>
          %593 = llvm.extractelement %401[%54 : i64] : vector<10xf32>
          %594 = llvm.extractelement %8[%54 : i64] : vector<10xf32>
          %595 = llvm.call @__nv_fmaf(%592, %593, %594) : (f32, f32, f32) -> f32
          %596 = llvm.insertelement %595, %591[%54 : i64] : vector<10xf32>
          %597 = llvm.extractelement %551[%42 : i64] : vector<10xf32>
          %598 = llvm.extractelement %401[%42 : i64] : vector<10xf32>
          %599 = llvm.extractelement %8[%42 : i64] : vector<10xf32>
          %600 = llvm.call @__nv_fmaf(%597, %598, %599) : (f32, f32, f32) -> f32
          %601 = llvm.insertelement %600, %596[%42 : i64] : vector<10xf32>
          %602 = llvm.extractelement %601[%57 : i64] : vector<10xf32>
          %603 = llvm.extractelement %401[%57 : i64] : vector<10xf32>
          %604 = llvm.extractelement %17[%57 : i64] : vector<10xf32>
          %605 = llvm.call @__nv_fmaf(%602, %603, %604) : (f32, f32, f32) -> f32
          %606 = llvm.insertelement %605, %48[%57 : i64] : vector<10xf32>
          %607 = llvm.extractelement %601[%0 : i64] : vector<10xf32>
          %608 = llvm.extractelement %401[%0 : i64] : vector<10xf32>
          %609 = llvm.extractelement %17[%0 : i64] : vector<10xf32>
          %610 = llvm.call @__nv_fmaf(%607, %608, %609) : (f32, f32, f32) -> f32
          %611 = llvm.insertelement %610, %606[%0 : i64] : vector<10xf32>
          %612 = llvm.extractelement %601[%47 : i64] : vector<10xf32>
          %613 = llvm.extractelement %401[%47 : i64] : vector<10xf32>
          %614 = llvm.extractelement %17[%47 : i64] : vector<10xf32>
          %615 = llvm.call @__nv_fmaf(%612, %613, %614) : (f32, f32, f32) -> f32
          %616 = llvm.insertelement %615, %611[%47 : i64] : vector<10xf32>
          %617 = llvm.extractelement %601[%1 : i64] : vector<10xf32>
          %618 = llvm.extractelement %401[%1 : i64] : vector<10xf32>
          %619 = llvm.extractelement %17[%1 : i64] : vector<10xf32>
          %620 = llvm.call @__nv_fmaf(%617, %618, %619) : (f32, f32, f32) -> f32
          %621 = llvm.insertelement %620, %616[%1 : i64] : vector<10xf32>
          %622 = llvm.extractelement %601[%46 : i64] : vector<10xf32>
          %623 = llvm.extractelement %401[%46 : i64] : vector<10xf32>
          %624 = llvm.extractelement %17[%46 : i64] : vector<10xf32>
          %625 = llvm.call @__nv_fmaf(%622, %623, %624) : (f32, f32, f32) -> f32
          %626 = llvm.insertelement %625, %621[%46 : i64] : vector<10xf32>
          %627 = llvm.extractelement %601[%45 : i64] : vector<10xf32>
          %628 = llvm.extractelement %401[%45 : i64] : vector<10xf32>
          %629 = llvm.extractelement %17[%45 : i64] : vector<10xf32>
          %630 = llvm.call @__nv_fmaf(%627, %628, %629) : (f32, f32, f32) -> f32
          %631 = llvm.insertelement %630, %626[%45 : i64] : vector<10xf32>
          %632 = llvm.extractelement %601[%44 : i64] : vector<10xf32>
          %633 = llvm.extractelement %401[%44 : i64] : vector<10xf32>
          %634 = llvm.extractelement %17[%44 : i64] : vector<10xf32>
          %635 = llvm.call @__nv_fmaf(%632, %633, %634) : (f32, f32, f32) -> f32
          %636 = llvm.insertelement %635, %631[%44 : i64] : vector<10xf32>
          %637 = llvm.extractelement %601[%43 : i64] : vector<10xf32>
          %638 = llvm.extractelement %401[%43 : i64] : vector<10xf32>
          %639 = llvm.extractelement %17[%43 : i64] : vector<10xf32>
          %640 = llvm.call @__nv_fmaf(%637, %638, %639) : (f32, f32, f32) -> f32
          %641 = llvm.insertelement %640, %636[%43 : i64] : vector<10xf32>
          %642 = llvm.extractelement %601[%54 : i64] : vector<10xf32>
          %643 = llvm.extractelement %401[%54 : i64] : vector<10xf32>
          %644 = llvm.extractelement %17[%54 : i64] : vector<10xf32>
          %645 = llvm.call @__nv_fmaf(%642, %643, %644) : (f32, f32, f32) -> f32
          %646 = llvm.insertelement %645, %641[%54 : i64] : vector<10xf32>
          %647 = llvm.extractelement %601[%42 : i64] : vector<10xf32>
          %648 = llvm.extractelement %401[%42 : i64] : vector<10xf32>
          %649 = llvm.extractelement %17[%42 : i64] : vector<10xf32>
          %650 = llvm.call @__nv_fmaf(%647, %648, %649) : (f32, f32, f32) -> f32
          %651 = llvm.insertelement %650, %646[%42 : i64] : vector<10xf32>
          %652 = llvm.fmul %401, %401 : vector<10xf32>
          %653 = llvm.extractelement %651[%57 : i64] : vector<10xf32>
          %654 = llvm.extractelement %652[%57 : i64] : vector<10xf32>
          %655 = llvm.extractelement %401[%57 : i64] : vector<10xf32>
          %656 = llvm.call @__nv_fmaf(%653, %654, %655) : (f32, f32, f32) -> f32
          %657 = llvm.insertelement %656, %48[%57 : i64] : vector<10xf32>
          %658 = llvm.extractelement %651[%0 : i64] : vector<10xf32>
          %659 = llvm.extractelement %652[%0 : i64] : vector<10xf32>
          %660 = llvm.extractelement %401[%0 : i64] : vector<10xf32>
          %661 = llvm.call @__nv_fmaf(%658, %659, %660) : (f32, f32, f32) -> f32
          %662 = llvm.insertelement %661, %657[%0 : i64] : vector<10xf32>
          %663 = llvm.extractelement %651[%47 : i64] : vector<10xf32>
          %664 = llvm.extractelement %652[%47 : i64] : vector<10xf32>
          %665 = llvm.extractelement %401[%47 : i64] : vector<10xf32>
          %666 = llvm.call @__nv_fmaf(%663, %664, %665) : (f32, f32, f32) -> f32
          %667 = llvm.insertelement %666, %662[%47 : i64] : vector<10xf32>
          %668 = llvm.extractelement %651[%1 : i64] : vector<10xf32>
          %669 = llvm.extractelement %652[%1 : i64] : vector<10xf32>
          %670 = llvm.extractelement %401[%1 : i64] : vector<10xf32>
          %671 = llvm.call @__nv_fmaf(%668, %669, %670) : (f32, f32, f32) -> f32
          %672 = llvm.insertelement %671, %667[%1 : i64] : vector<10xf32>
          %673 = llvm.extractelement %651[%46 : i64] : vector<10xf32>
          %674 = llvm.extractelement %652[%46 : i64] : vector<10xf32>
          %675 = llvm.extractelement %401[%46 : i64] : vector<10xf32>
          %676 = llvm.call @__nv_fmaf(%673, %674, %675) : (f32, f32, f32) -> f32
          %677 = llvm.insertelement %676, %672[%46 : i64] : vector<10xf32>
          %678 = llvm.extractelement %651[%45 : i64] : vector<10xf32>
          %679 = llvm.extractelement %652[%45 : i64] : vector<10xf32>
          %680 = llvm.extractelement %401[%45 : i64] : vector<10xf32>
          %681 = llvm.call @__nv_fmaf(%678, %679, %680) : (f32, f32, f32) -> f32
          %682 = llvm.insertelement %681, %677[%45 : i64] : vector<10xf32>
          %683 = llvm.extractelement %651[%44 : i64] : vector<10xf32>
          %684 = llvm.extractelement %652[%44 : i64] : vector<10xf32>
          %685 = llvm.extractelement %401[%44 : i64] : vector<10xf32>
          %686 = llvm.call @__nv_fmaf(%683, %684, %685) : (f32, f32, f32) -> f32
          %687 = llvm.insertelement %686, %682[%44 : i64] : vector<10xf32>
          %688 = llvm.extractelement %651[%43 : i64] : vector<10xf32>
          %689 = llvm.extractelement %652[%43 : i64] : vector<10xf32>
          %690 = llvm.extractelement %401[%43 : i64] : vector<10xf32>
          %691 = llvm.call @__nv_fmaf(%688, %689, %690) : (f32, f32, f32) -> f32
          %692 = llvm.insertelement %691, %687[%43 : i64] : vector<10xf32>
          %693 = llvm.extractelement %651[%54 : i64] : vector<10xf32>
          %694 = llvm.extractelement %652[%54 : i64] : vector<10xf32>
          %695 = llvm.extractelement %401[%54 : i64] : vector<10xf32>
          %696 = llvm.call @__nv_fmaf(%693, %694, %695) : (f32, f32, f32) -> f32
          %697 = llvm.insertelement %696, %692[%54 : i64] : vector<10xf32>
          %698 = llvm.extractelement %651[%42 : i64] : vector<10xf32>
          %699 = llvm.extractelement %652[%42 : i64] : vector<10xf32>
          %700 = llvm.extractelement %401[%42 : i64] : vector<10xf32>
          %701 = llvm.call @__nv_fmaf(%698, %699, %700) : (f32, f32, f32) -> f32
          %702 = llvm.insertelement %701, %697[%42 : i64] : vector<10xf32>
          %703 = llvm.fadd %702, %16 : vector<10xf32>
          %704 = llvm.fptosi %301 : vector<10xf32> to vector<10xi32>
          %705 = llvm.add %704, %2 : vector<10xi32>
          %706 = llvm.shl %705, %3 : vector<10xi32>
          %707 = llvm.bitcast %706 : vector<10xi32> to vector<10xf32>
          %708 = llvm.fmul %703, %707 : vector<10xf32>
          %709 = llvm.extractelement %82[%57 : i64] : vector<1xf32>
          %710 = llvm.insertelement %709, %48[%36 : i32] : vector<10xf32>
          %711 = llvm.shufflevector %710, %48 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %712 = llvm.fdiv %708, %711 : vector<10xf32>
          %713 = llvm.mul %57, %53 : i64
          %714 = llvm.add %713, %57 : i64
          %715 = llvm.getelementptr %arg1[%714] : (!llvm.ptr<1>, i64) -> !llvm.ptr<1>, f32
          llvm.store %712, %715 <alignment = 4> : vector<10xf32>, !llvm.ptr<1>
          %716 = llvm.add %75, %37 overflow<nsw> : i32
          llvm.br ^bb4(%716 : i32)
        ^bb9:  // pred: ^bb4
          llvm.return
        }
      }
    }
  }
  util.global private @__device_0 : !hal.device
  util.initializer {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %0 = util.null : !hal.device
    %device_count = hal.devices.count : index
    %1:3 = scf.while (%arg0 = %c0, %arg1 = %c0, %arg2 = %0) : (index, index, !hal.device) -> (index, index, !hal.device) {
      %4 = util.cmp.eq %arg2, %0 : !hal.device
      %5 = arith.cmpi slt, %arg0, %device_count : index
      %6 = arith.andi %4, %5 : i1
      scf.condition(%6) %arg0, %arg1, %arg2 : index, index, !hal.device
    } do {
    ^bb0(%arg0: index, %arg1: index, %arg2: !hal.device):
      %device_n = hal.devices.get %arg0 : !hal.device
      %ok, %value = hal.device.query<%device_n : !hal.device> key("hal.device.id" :: "cuda") : i1, i1 = false
      %4 = scf.if %value -> (i1) {
        %ok_0, %value_1 = hal.device.query<%device_n : !hal.device> key("hal.executable.format" :: "cuda-nvptx-fb") : i1, i1 = false
        scf.yield %value_1 : i1
      } else {
        %false = arith.constant false
        scf.yield %false : i1
      }
      %5 = arith.cmpi eq, %arg1, %c0 : index
      %6 = arith.select %4, %c1, %c0 : index
      %7 = arith.addi %arg1, %6 : index
      %8 = arith.andi %4, %5 : i1
      %9 = arith.select %8, %device_n, %0 : !hal.device
      %10 = arith.addi %arg0, %c1 : index
      scf.yield %10, %7, %9 : index, index, !hal.device
    }
    %2 = util.null : !hal.device
    %3 = util.cmp.eq %1#2, %2 : !hal.device
    scf.if %3 {
      %c18_i32 = arith.constant 18 : i32
      util.status.check_ok %c18_i32, "HAL device `__device_0` not found or unavailable: #hal.device.target<\22cuda\22, [#hal.executable.target<\22cuda\22, \22cuda-nvptx-fb\22, {iree_codegen.target_info = #iree_gpu.target<arch = \22sm_120\22, features = \22+ptx87\22, wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>]>"
    }
    util.global.store %1#2, @__device_0 : !hal.device
    util.return
  }
  util.global private @__device_0_query_0_hal_executable_format_cuda_nvptx_fb : i1
  util.initializer {
    %__device_0 = util.global.load @__device_0 : !hal.device
    %ok, %value = hal.device.query<%__device_0 : !hal.device> key("hal.executable.format" :: "cuda-nvptx-fb") : i1, i1 = false
    util.global.store %value, @__device_0_query_0_hal_executable_format_cuda_nvptx_fb : i1
    util.return
  }
  util.global private @__device_0_executable_0_mnist_linked : !hal.executable
  util.initializer {
    %c-1_i64 = arith.constant -1 : i64
    %c-1 = arith.constant -1 : index
    %c0 = arith.constant 0 : index
    %c14_i32 = arith.constant 14 : i32
    %0 = util.null : !hal.executable
    %__device_0_query_0_hal_executable_format_cuda_nvptx_fb = util.global.load @__device_0_query_0_hal_executable_format_cuda_nvptx_fb : i1
    %__device_0 = util.global.load @__device_0 : !hal.device
    %1 = arith.select %__device_0_query_0_hal_executable_format_cuda_nvptx_fb, %c0, %c-1 : index
    %2 = arith.cmpi eq, %1, %c0 : index
    %3 = scf.if %2 -> (!hal.executable) {
      %executable = hal.executable.create device(%__device_0 : !hal.device) affinity(%c-1_i64) target(@mnist_linked::@cuda_nvptx_fb) : !hal.executable
      scf.yield %executable : !hal.executable
    } else {
      util.status.check_ok %c14_i32, "HAL device `__device_0` does not support any variant of executable `mnist_linked`; available formats: [cuda-nvptx-fb]"
      scf.yield %0 : !hal.executable
    }
    util.global.store %3, @__device_0_executable_0_mnist_linked : !hal.executable
    util.return
  }
  util.global private @__constant_tensor_128x10xf32 : !hal.buffer
  util.initializer {
    %c-1_i32 = arith.constant -1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c-1_i64 = arith.constant -1 : i64
    %c0 = arith.constant 0 : index
    %c0_i64 = arith.constant 0 : i64
    %0 = util.null : !hal.fence
    %buffer_cst = util.buffer.constant <alignment = 64> : !util.buffer = #composite_of_407040b
    %c407040 = arith.constant 407040 : index
    %buffer_usage = hal.buffer_usage<"TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage|SharingImmutable"> : i32
    %memory_type = hal.memory_type<"DeviceVisible|DeviceLocal"> : i32
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %allocator = hal.device.allocator<%__device_0 : !hal.device> : !hal.allocator
    %did_import, %mapped = hal.allocator.import<%allocator : !hal.allocator> source(%buffer_cst : !util.buffer)[%c0, %c407040] affinity(%c-1_i64) type(%memory_type) usage(%buffer_usage) : i1, !hal.buffer
    cf.cond_br %did_import, ^bb2(%0, %mapped : !hal.fence, !hal.buffer), ^bb1
  ^bb1:  // pred: ^bb0
    %buffer = hal.allocator.allocate<%allocator : !hal.allocator> affinity(%c-1_i64) type(%memory_type) usage(%buffer_usage) : !hal.buffer{%c407040}
    %memory_file = hal.ex.file.from_memory device(%__device_0 : !hal.device) affinity(%c-1_i64) access(Read) buffer(%buffer_cst : !util.buffer)[%c0 for %c407040] flags(%c0_i32) : !hal.file
    %fence = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.read<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%0) signal(%fence) source(%memory_file : !hal.file)[%c0_i64] target(%buffer : !hal.buffer)[%c0] length(%c407040) flags("None")
    cf.br ^bb2(%fence, %buffer : !hal.fence, !hal.buffer)
  ^bb2(%1: !hal.fence, %2: !hal.buffer):  // 2 preds: ^bb0, ^bb1
    %status = hal.fence.await until([%1]) timeout_millis(%c-1_i32) flags("None") : i32
    util.status.check_ok %status, "failed to wait on timepoint"
    util.global.store %2, @__constant_tensor_128x10xf32 : !hal.buffer
    util.return
  }
  util.func private @__predict_memoize_apply(%arg0: !hal.device, %arg1: i64, %arg2: !hal.buffer) -> !hal.command_buffer attributes {inlining_policy = #util.inline.never} {
    %c40 = arith.constant 40 : index
    %c1 = arith.constant 1 : index
    %c576 = arith.constant 576 : index
    %c407040 = arith.constant 407040 : index
    %c3136 = arith.constant 3136 : index
    %c2 = arith.constant 2 : index
    %c0 = arith.constant 0 : index
    %c3 = arith.constant 3 : index
    %c4 = arith.constant 4 : index
    %__device_0_executable_0_mnist_linked = util.global.load immutable @__device_0_executable_0_mnist_linked : !hal.executable
    %cmd = hal.command_buffer.create device(%arg0 : !hal.device) mode("None") categories("Transfer|Dispatch") affinity(%arg1) bindings(%c3) : !hal.command_buffer
    %function_id = hal.executable.lookup.function target(%__device_0_executable_0_mnist_linked : !hal.executable) function(@mnist_linked::@cuda_nvptx_fb::@predict_dispatch_0_vecmat_128x784_f32) : i64
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%__device_0_executable_0_mnist_linked : !hal.executable)[%function_id] workgroups([%c4, %c1, %c1]) bindings([
      (%c0 : index)[%c0, %c3136], 
      (%arg2 : !hal.buffer)[%c0, %c407040], 
      (%c2 : index)[%c0, %c576]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    %function_id_0 = hal.executable.lookup.function target(%__device_0_executable_0_mnist_linked : !hal.executable) function(@mnist_linked::@cuda_nvptx_fb::@predict_dispatch_1_vecmat_10x128_f32) : i64
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%__device_0_executable_0_mnist_linked : !hal.executable)[%function_id_0] workgroups([%c1, %c1, %c1]) bindings([
      (%c2 : index)[%c0, %c576], 
      (%arg2 : !hal.buffer)[%c0, %c407040], 
      (%c2 : index)[%c0, %c576]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    %function_id_1 = hal.executable.lookup.function target(%__device_0_executable_0_mnist_linked : !hal.executable) function(@mnist_linked::@cuda_nvptx_fb::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store) : i64
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%__device_0_executable_0_mnist_linked : !hal.executable)[%function_id_1] workgroups([%c1, %c1, %c1]) bindings([
      (%c2 : index)[%c0, %c576], 
      (%c1 : index)[%c0, %c40]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    hal.command_buffer.finalize<%cmd : !hal.command_buffer>
    util.return %cmd : !hal.command_buffer
  }
  util.global private @__predict_memoize_result_0_device_0 : !hal.command_buffer
  util.initializer {
    %c-1_i64 = arith.constant -1 : i64
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %__constant_tensor_128x10xf32 = util.global.load immutable @__constant_tensor_128x10xf32 : !hal.buffer
    %0 = util.call @__predict_memoize_apply(%__device_0, %c-1_i64, %__constant_tensor_128x10xf32) : (!hal.device, i64, !hal.buffer) -> !hal.command_buffer
    util.global.store %0, @__predict_memoize_result_0_device_0 : !hal.command_buffer
    util.return
  }
  util.func private @__predict_memoize_lookup(%arg0: !hal.device, %arg1: i64) -> !hal.command_buffer {
    %0 = util.null : !hal.command_buffer
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %1 = util.cmp.eq %arg0, %__device_0 : !hal.device
    %2 = scf.if %1 -> (!hal.command_buffer) {
      %__predict_memoize_result_0_device_0 = util.global.load immutable @__predict_memoize_result_0_device_0 : !hal.command_buffer
      scf.yield %__predict_memoize_result_0_device_0 : !hal.command_buffer
    } else {
      scf.yield %0 : !hal.command_buffer
    }
    util.return %2 : !hal.command_buffer
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %c10 = arith.constant 10 : index
    %c-1_i32 = arith.constant -1 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = util.null : !hal.fence
    %c-1_i64 = arith.constant -1 : i64
    %c576 = arith.constant 576 : index
    %c1 = arith.constant 1 : index
    %c28 = arith.constant 28 : index
    %c3136 = arith.constant 3136 : index
    %c0 = arith.constant 0 : index
    %c40 = arith.constant 40 : index
    %memory_type = hal.memory_type<"DeviceVisible|DeviceLocal"> : i32
    %buffer_usage = hal.buffer_usage<"TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage"> : i32
    %__device_0 = util.global.load immutable @__device_0 : !hal.device
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c28, %c28, %c1]) type(%element_type_f32) encoding(%dense_row_major)
    %buffer = hal.buffer_view.buffer<%arg0 : !hal.buffer_view> : !hal.buffer
    %allocator = hal.device.allocator<%__device_0 : !hal.device> : !hal.allocator
    hal.buffer.assert<%buffer : !hal.buffer> message("tensor") allocator(%allocator : !hal.allocator) minimum_length(%c3136) type(DeviceVisible) usage("TransferSource|TransferTarget|Transfer|DispatchStorageRead|DispatchStorageWrite|DispatchStorage")
    %fence = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    %transient_buffer = hal.device.queue.alloca<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%0) signal(%fence) pool(%c0_i64) type(%memory_type) usage(%buffer_usage) flags("None") : !hal.buffer{%c40}
    %fence_0 = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    %transient_buffer_1 = hal.device.queue.alloca<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%0) signal(%fence_0) pool(%c0_i64) type(%memory_type) usage(%buffer_usage) flags("None") : !hal.buffer{%c576}
    %fence_2 = hal.fence.join at([%fence, %fence_0]) flags("None") -> !hal.fence
    %1 = util.call @__predict_memoize_lookup(%__device_0, %c-1_i64) : (!hal.device, i64) -> !hal.command_buffer
    %fence_3 = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.execute.indirect<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%fence_2) signal(%fence_3) commands(%1) bindings([
      (%buffer : !hal.buffer)[%c0, %c3136], 
      (%transient_buffer : !hal.buffer)[%c0, %c40], 
      (%transient_buffer_1 : !hal.buffer)[%c0, %c576]
    ]) flags("None")
    %fence_4 = hal.fence.create device(%__device_0 : !hal.device) flags("None") : !hal.fence
    hal.device.queue.dealloca<%__device_0 : !hal.device> affinity(%c-1_i64) wait(%fence_3) signal(%fence_4) buffer(%transient_buffer_1 : !hal.buffer) flags("None")
    %status = hal.fence.await until([%fence_4]) timeout_millis(%c-1_i32) flags("None") : i32
    util.status.check_ok %status, "failed to wait on timepoint"
    %view = hal.buffer_view.create buffer(%transient_buffer : !hal.buffer)[%c0, %c40] shape([%c1, %c10]) type(%element_type_f32) encoding(%dense_row_major) : !hal.buffer_view
    util.return %view : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small, CPU) =====
// IN SHORT: the program searches for a matching device at startup.
//
// CONCEPT:
//   When compiling, a device is only a description: "a local CPU that can run embedded-elf-x86_64".
//   When running, the user gives real devices, for example with --device=local-task.
//   This code compares them with the description and keeps the first match.
//
// BEFORE:
//   util.global @__device_0 = #device_target_local               // only a description
//
// AFTER:
//   util.global @__device_0 : !hal.device                        // will hold a real device
//   util.initializer {
//     for each device from hal.devices.get:
//       hal.device.query "is it local?" and "can it run embedded-elf-x86_64?"
//     if none was found: stop with an error
//     util.global.store %found, @__device_0
//   }
//
// WHAT CHANGED:
//   1. The description of the device was replaced by code that searches for it.
//   2. The first device that matches is stored in @__device_0.
//
// WHY IT CHANGED:
//   - The compiler does not know which devices exist on the machine that runs the model.
//   - So the search must happen at startup. On CUDA it looks for a "cuda" device.
