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
#executable_target_embedded_elf_x86_64 = #hal.executable.target<"llvm-cpu", "embedded-elf-x86_64", {cpu = "znver5", cpu_features = "+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu", data_layout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128", iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = "x86_64-unknown-unknown-eabi-elf"}>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, ReadOnly>, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#pipeline_layout1 = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
module {
  hal.executable private @mnist_linked {
    hal.executable.variant public @embedded_elf_x86_64 target(#executable_target_embedded_elf_x86_64) {
      hal.executable.export public @predict_dispatch_0_vecmat_128x784_f32 ordinal(0) layout(#pipeline_layout) <workgroup_size = [1 : index, 1 : index, 1 : index]>
      hal.executable.export public @predict_dispatch_1_vecmat_10x128_f32 ordinal(1) layout(#pipeline_layout) <workgroup_size = [1 : index, 1 : index, 1 : index]>
      hal.executable.export public @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store ordinal(2) layout(#pipeline_layout1) <workgroup_size = [1 : index, 1 : index, 1 : index]>
      builtin.module {
        llvm.func @predict_dispatch_0_vecmat_128x784_f32(%arg0: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg1: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg2: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}) -> i32 {
          %0 = llvm.mlir.constant(0 : i32) : i32
          %1 = llvm.mlir.poison : vector<16xf32>
          %2 = llvm.mlir.constant(128 : i64) : i64
          %3 = llvm.mlir.constant(64 : i64) : i64
          %4 = llvm.mlir.constant(true) : i1
          %5 = llvm.mlir.constant(15 : i64) : i64
          %6 = llvm.mlir.constant(14 : i64) : i64
          %7 = llvm.mlir.constant(13 : i64) : i64
          %8 = llvm.mlir.constant(12 : i64) : i64
          %9 = llvm.mlir.constant(11 : i64) : i64
          %10 = llvm.mlir.constant(10 : i64) : i64
          %11 = llvm.mlir.constant(9 : i64) : i64
          %12 = llvm.mlir.constant(8 : i64) : i64
          %13 = llvm.mlir.constant(7 : i64) : i64
          %14 = llvm.mlir.constant(6 : i64) : i64
          %15 = llvm.mlir.constant(5 : i64) : i64
          %16 = llvm.mlir.constant(4 : i64) : i64
          %17 = llvm.mlir.constant(3 : i64) : i64
          %18 = llvm.mlir.constant(2 : i64) : i64
          %19 = llvm.mlir.constant(1 : i64) : i64
          %20 = llvm.mlir.constant(dense<0.000000e+00> : vector<16xf32>) : vector<16xf32>
          %21 = llvm.mlir.constant(32 : i64) : i64
          %22 = llvm.mlir.constant(16 : i64) : i64
          %23 = llvm.mlir.constant(784 : i64) : i64
          %24 = llvm.mlir.constant(0 : i64) : i64
          %25 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %26 = llvm.extractvalue %25[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %27 = llvm.load %26 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %4 ["align"(%27, %3 : !llvm.ptr, i64)] : i1
          %28 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %29 = llvm.extractvalue %28[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %30 = llvm.getelementptr %29[1] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %31 = llvm.load %30 : !llvm.ptr -> !llvm.ptr
          %32 = llvm.getelementptr %31[5632] : (!llvm.ptr) -> !llvm.ptr, i8
          llvm.intr.assume %4 ["align"(%32, %3 : !llvm.ptr, i64)] : i1
          %33 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %34 = llvm.extractvalue %33[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %35 = llvm.getelementptr %34[1] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %36 = llvm.load %35 : !llvm.ptr -> !llvm.ptr
          %37 = llvm.getelementptr %36[5120] : (!llvm.ptr) -> !llvm.ptr, i8
          llvm.intr.assume %4 ["align"(%37, %3 : !llvm.ptr, i64)] : i1
          %38 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %39 = llvm.extractvalue %38[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %40 = llvm.getelementptr %39[2] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %41 = llvm.load %40 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %4 ["align"(%41, %3 : !llvm.ptr, i64)] : i1
          %42 = llvm.load %arg2 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_workgroup_state_v0_t", (i32, i32, i16, i16, i32, ptr, i32)>
          %43 = llvm.extractvalue %42[0] : !llvm.struct<"iree_hal_executable_workgroup_state_v0_t", (i32, i32, i16, i16, i32, ptr, i32)> 
          %44 = llvm.zext %43 : i32 to i64
          %45 = llvm.mul %44, %21 overflow<nsw> : i64
          llvm.br ^bb1(%24 : i64)
        ^bb1(%46: i64):  // 2 preds: ^bb0, ^bb5
          %47 = llvm.icmp "slt" %46, %21 : i64
          llvm.cond_br %47, ^bb2, ^bb6
        ^bb2:  // pred: ^bb1
          %48 = llvm.add %46, %45 : i64
          llvm.br ^bb3(%24, %20 : i64, vector<16xf32>)
        ^bb3(%49: i64, %50: vector<16xf32>):  // 2 preds: ^bb2, ^bb4
          %51 = llvm.icmp "slt" %49, %23 : i64
          llvm.cond_br %51, ^bb4, ^bb5
        ^bb4:  // pred: ^bb3
          %52 = llvm.mul %49, %2 : i64
          %53 = llvm.add %52, %48 : i64
          %54 = llvm.getelementptr %32[%53] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %55 = llvm.load %54 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %56 = llvm.add %49, %19 : i64
          %57 = llvm.mul %56, %2 : i64
          %58 = llvm.add %57, %48 : i64
          %59 = llvm.getelementptr %32[%58] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %60 = llvm.load %59 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %61 = llvm.add %49, %18 : i64
          %62 = llvm.mul %61, %2 : i64
          %63 = llvm.add %62, %48 : i64
          %64 = llvm.getelementptr %32[%63] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %65 = llvm.load %64 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %66 = llvm.add %49, %17 : i64
          %67 = llvm.mul %66, %2 : i64
          %68 = llvm.add %67, %48 : i64
          %69 = llvm.getelementptr %32[%68] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %70 = llvm.load %69 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %71 = llvm.add %49, %16 : i64
          %72 = llvm.mul %71, %2 : i64
          %73 = llvm.add %72, %48 : i64
          %74 = llvm.getelementptr %32[%73] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %75 = llvm.load %74 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %76 = llvm.add %49, %15 : i64
          %77 = llvm.mul %76, %2 : i64
          %78 = llvm.add %77, %48 : i64
          %79 = llvm.getelementptr %32[%78] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %80 = llvm.load %79 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %81 = llvm.add %49, %14 : i64
          %82 = llvm.mul %81, %2 : i64
          %83 = llvm.add %82, %48 : i64
          %84 = llvm.getelementptr %32[%83] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %85 = llvm.load %84 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %86 = llvm.add %49, %13 : i64
          %87 = llvm.mul %86, %2 : i64
          %88 = llvm.add %87, %48 : i64
          %89 = llvm.getelementptr %32[%88] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %90 = llvm.load %89 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %91 = llvm.add %49, %12 : i64
          %92 = llvm.mul %91, %2 : i64
          %93 = llvm.add %92, %48 : i64
          %94 = llvm.getelementptr %32[%93] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %95 = llvm.load %94 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %96 = llvm.add %49, %11 : i64
          %97 = llvm.mul %96, %2 : i64
          %98 = llvm.add %97, %48 : i64
          %99 = llvm.getelementptr %32[%98] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %100 = llvm.load %99 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %101 = llvm.add %49, %10 : i64
          %102 = llvm.mul %101, %2 : i64
          %103 = llvm.add %102, %48 : i64
          %104 = llvm.getelementptr %32[%103] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %105 = llvm.load %104 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %106 = llvm.add %49, %9 : i64
          %107 = llvm.mul %106, %2 : i64
          %108 = llvm.add %107, %48 : i64
          %109 = llvm.getelementptr %32[%108] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %110 = llvm.load %109 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %111 = llvm.add %49, %8 : i64
          %112 = llvm.mul %111, %2 : i64
          %113 = llvm.add %112, %48 : i64
          %114 = llvm.getelementptr %32[%113] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %115 = llvm.load %114 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %116 = llvm.add %49, %7 : i64
          %117 = llvm.mul %116, %2 : i64
          %118 = llvm.add %117, %48 : i64
          %119 = llvm.getelementptr %32[%118] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %120 = llvm.load %119 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %121 = llvm.add %49, %6 : i64
          %122 = llvm.mul %121, %2 : i64
          %123 = llvm.add %122, %48 : i64
          %124 = llvm.getelementptr %32[%123] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %125 = llvm.load %124 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %126 = llvm.add %49, %5 : i64
          %127 = llvm.mul %126, %2 : i64
          %128 = llvm.add %127, %48 : i64
          %129 = llvm.getelementptr %32[%128] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %130 = llvm.load %129 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %131 = llvm.getelementptr inbounds|nuw %27[%49] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %132 = llvm.load %131 : !llvm.ptr -> f32
          %133 = llvm.insertelement %132, %1[%0 : i32] : vector<16xf32>
          %134 = llvm.shufflevector %133, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %135 = llvm.intr.fmuladd(%55, %134, %50) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %136 = llvm.getelementptr inbounds|nuw %27[%56] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %137 = llvm.load %136 : !llvm.ptr -> f32
          %138 = llvm.insertelement %137, %1[%0 : i32] : vector<16xf32>
          %139 = llvm.shufflevector %138, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %140 = llvm.intr.fmuladd(%60, %139, %135) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %141 = llvm.getelementptr inbounds|nuw %27[%61] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %142 = llvm.load %141 : !llvm.ptr -> f32
          %143 = llvm.insertelement %142, %1[%0 : i32] : vector<16xf32>
          %144 = llvm.shufflevector %143, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %145 = llvm.intr.fmuladd(%65, %144, %140) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %146 = llvm.getelementptr inbounds|nuw %27[%66] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %147 = llvm.load %146 : !llvm.ptr -> f32
          %148 = llvm.insertelement %147, %1[%0 : i32] : vector<16xf32>
          %149 = llvm.shufflevector %148, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %150 = llvm.intr.fmuladd(%70, %149, %145) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %151 = llvm.getelementptr inbounds|nuw %27[%71] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %152 = llvm.load %151 : !llvm.ptr -> f32
          %153 = llvm.insertelement %152, %1[%0 : i32] : vector<16xf32>
          %154 = llvm.shufflevector %153, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %155 = llvm.intr.fmuladd(%75, %154, %150) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %156 = llvm.getelementptr inbounds|nuw %27[%76] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %157 = llvm.load %156 : !llvm.ptr -> f32
          %158 = llvm.insertelement %157, %1[%0 : i32] : vector<16xf32>
          %159 = llvm.shufflevector %158, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %160 = llvm.intr.fmuladd(%80, %159, %155) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %161 = llvm.getelementptr inbounds|nuw %27[%81] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %162 = llvm.load %161 : !llvm.ptr -> f32
          %163 = llvm.insertelement %162, %1[%0 : i32] : vector<16xf32>
          %164 = llvm.shufflevector %163, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %165 = llvm.intr.fmuladd(%85, %164, %160) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %166 = llvm.getelementptr inbounds|nuw %27[%86] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %167 = llvm.load %166 : !llvm.ptr -> f32
          %168 = llvm.insertelement %167, %1[%0 : i32] : vector<16xf32>
          %169 = llvm.shufflevector %168, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %170 = llvm.intr.fmuladd(%90, %169, %165) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %171 = llvm.getelementptr inbounds|nuw %27[%91] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %172 = llvm.load %171 : !llvm.ptr -> f32
          %173 = llvm.insertelement %172, %1[%0 : i32] : vector<16xf32>
          %174 = llvm.shufflevector %173, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %175 = llvm.intr.fmuladd(%95, %174, %170) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %176 = llvm.getelementptr inbounds|nuw %27[%96] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %177 = llvm.load %176 : !llvm.ptr -> f32
          %178 = llvm.insertelement %177, %1[%0 : i32] : vector<16xf32>
          %179 = llvm.shufflevector %178, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %180 = llvm.intr.fmuladd(%100, %179, %175) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %181 = llvm.getelementptr inbounds|nuw %27[%101] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %182 = llvm.load %181 : !llvm.ptr -> f32
          %183 = llvm.insertelement %182, %1[%0 : i32] : vector<16xf32>
          %184 = llvm.shufflevector %183, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %185 = llvm.intr.fmuladd(%105, %184, %180) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %186 = llvm.getelementptr inbounds|nuw %27[%106] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %187 = llvm.load %186 : !llvm.ptr -> f32
          %188 = llvm.insertelement %187, %1[%0 : i32] : vector<16xf32>
          %189 = llvm.shufflevector %188, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %190 = llvm.intr.fmuladd(%110, %189, %185) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %191 = llvm.getelementptr inbounds|nuw %27[%111] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %192 = llvm.load %191 : !llvm.ptr -> f32
          %193 = llvm.insertelement %192, %1[%0 : i32] : vector<16xf32>
          %194 = llvm.shufflevector %193, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %195 = llvm.intr.fmuladd(%115, %194, %190) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %196 = llvm.getelementptr inbounds|nuw %27[%116] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %197 = llvm.load %196 : !llvm.ptr -> f32
          %198 = llvm.insertelement %197, %1[%0 : i32] : vector<16xf32>
          %199 = llvm.shufflevector %198, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %200 = llvm.intr.fmuladd(%120, %199, %195) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %201 = llvm.getelementptr inbounds|nuw %27[%121] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %202 = llvm.load %201 : !llvm.ptr -> f32
          %203 = llvm.insertelement %202, %1[%0 : i32] : vector<16xf32>
          %204 = llvm.shufflevector %203, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %205 = llvm.intr.fmuladd(%125, %204, %200) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %206 = llvm.getelementptr inbounds|nuw %27[%126] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %207 = llvm.load %206 : !llvm.ptr -> f32
          %208 = llvm.insertelement %207, %1[%0 : i32] : vector<16xf32>
          %209 = llvm.shufflevector %208, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<16xf32> 
          %210 = llvm.intr.fmuladd(%130, %209, %205) : (vector<16xf32>, vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %211 = llvm.add %49, %22 overflow<nsw> : i64
          llvm.br ^bb3(%211, %210 : i64, vector<16xf32>)
        ^bb5:  // pred: ^bb3
          %212 = llvm.getelementptr %37[%48] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %213 = llvm.load %212 <alignment = 4> : !llvm.ptr -> vector<16xf32>
          %214 = llvm.fadd %50, %213 fastmath<contract> : vector<16xf32>
          %215 = llvm.intr.maximum(%214, %20) : (vector<16xf32>, vector<16xf32>) -> vector<16xf32>
          %216 = llvm.getelementptr %41[%48] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          llvm.store %215, %216 <alignment = 4> : vector<16xf32>, !llvm.ptr
          %217 = llvm.add %46, %22 overflow<nsw> : i64
          llvm.br ^bb1(%217 : i64)
        ^bb6:  // pred: ^bb1
          llvm.return %0 : i32
        }
        llvm.mlir.global private constant @__constant_10xf32(dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>) {addr_space = 0 : i32, alignment = 64 : i64, sym_visibility = "private"} : !llvm.array<10 x f32>
        llvm.func @predict_dispatch_1_vecmat_10x128_f32(%arg0: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg1: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg2: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}) -> i32 {
          %0 = llvm.mlir.constant(0 : i32) : i32
          %1 = llvm.mlir.poison : vector<10xf32>
          %2 = llvm.mlir.constant(64 : i64) : i64
          %3 = llvm.mlir.constant(true) : i1
          %4 = llvm.mlir.addressof @__constant_10xf32 : !llvm.ptr
          %5 = llvm.mlir.constant(15 : i64) : i64
          %6 = llvm.mlir.constant(14 : i64) : i64
          %7 = llvm.mlir.constant(13 : i64) : i64
          %8 = llvm.mlir.constant(12 : i64) : i64
          %9 = llvm.mlir.constant(11 : i64) : i64
          %10 = llvm.mlir.constant(9 : i64) : i64
          %11 = llvm.mlir.constant(8 : i64) : i64
          %12 = llvm.mlir.constant(7 : i64) : i64
          %13 = llvm.mlir.constant(6 : i64) : i64
          %14 = llvm.mlir.constant(5 : i64) : i64
          %15 = llvm.mlir.constant(4 : i64) : i64
          %16 = llvm.mlir.constant(3 : i64) : i64
          %17 = llvm.mlir.constant(2 : i64) : i64
          %18 = llvm.mlir.constant(1 : i64) : i64
          %19 = llvm.mlir.constant(10 : i64) : i64
          %20 = llvm.mlir.constant(0 : i64) : i64
          %21 = llvm.mlir.constant(dense<0.000000e+00> : vector<10xf32>) : vector<10xf32>
          %22 = llvm.mlir.constant(16 : i64) : i64
          %23 = llvm.mlir.constant(128 : i64) : i64
          %24 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %25 = llvm.extractvalue %24[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %26 = llvm.load %25 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %3 ["align"(%26, %2 : !llvm.ptr, i64)] : i1
          %27 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %28 = llvm.extractvalue %27[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %29 = llvm.getelementptr %28[1] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %30 = llvm.load %29 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %3 ["align"(%30, %2 : !llvm.ptr, i64)] : i1
          %31 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %32 = llvm.extractvalue %31[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %33 = llvm.getelementptr %32[2] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %34 = llvm.load %33 : !llvm.ptr -> !llvm.ptr
          %35 = llvm.getelementptr %34[512] : (!llvm.ptr) -> !llvm.ptr, i8
          llvm.intr.assume %3 ["align"(%35, %2 : !llvm.ptr, i64)] : i1
          llvm.br ^bb1(%20, %21 : i64, vector<10xf32>)
        ^bb1(%36: i64, %37: vector<10xf32>):  // 2 preds: ^bb0, ^bb2
          %38 = llvm.icmp "slt" %36, %23 : i64
          llvm.cond_br %38, ^bb2, ^bb3
        ^bb2:  // pred: ^bb1
          %39 = llvm.mul %36, %19 : i64
          %40 = llvm.add %39, %20 : i64
          %41 = llvm.getelementptr %30[%40] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %42 = llvm.load %41 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %43 = llvm.add %36, %18 : i64
          %44 = llvm.mul %43, %19 : i64
          %45 = llvm.add %44, %20 : i64
          %46 = llvm.getelementptr %30[%45] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %47 = llvm.load %46 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %48 = llvm.add %36, %17 : i64
          %49 = llvm.mul %48, %19 : i64
          %50 = llvm.add %49, %20 : i64
          %51 = llvm.getelementptr %30[%50] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %52 = llvm.load %51 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %53 = llvm.add %36, %16 : i64
          %54 = llvm.mul %53, %19 : i64
          %55 = llvm.add %54, %20 : i64
          %56 = llvm.getelementptr %30[%55] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %57 = llvm.load %56 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %58 = llvm.add %36, %15 : i64
          %59 = llvm.mul %58, %19 : i64
          %60 = llvm.add %59, %20 : i64
          %61 = llvm.getelementptr %30[%60] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %62 = llvm.load %61 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %63 = llvm.add %36, %14 : i64
          %64 = llvm.mul %63, %19 : i64
          %65 = llvm.add %64, %20 : i64
          %66 = llvm.getelementptr %30[%65] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %67 = llvm.load %66 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %68 = llvm.add %36, %13 : i64
          %69 = llvm.mul %68, %19 : i64
          %70 = llvm.add %69, %20 : i64
          %71 = llvm.getelementptr %30[%70] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %72 = llvm.load %71 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %73 = llvm.add %36, %12 : i64
          %74 = llvm.mul %73, %19 : i64
          %75 = llvm.add %74, %20 : i64
          %76 = llvm.getelementptr %30[%75] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %77 = llvm.load %76 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %78 = llvm.add %36, %11 : i64
          %79 = llvm.mul %78, %19 : i64
          %80 = llvm.add %79, %20 : i64
          %81 = llvm.getelementptr %30[%80] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %82 = llvm.load %81 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %83 = llvm.add %36, %10 : i64
          %84 = llvm.mul %83, %19 : i64
          %85 = llvm.add %84, %20 : i64
          %86 = llvm.getelementptr %30[%85] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %87 = llvm.load %86 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %88 = llvm.add %36, %19 : i64
          %89 = llvm.mul %88, %19 : i64
          %90 = llvm.add %89, %20 : i64
          %91 = llvm.getelementptr %30[%90] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %92 = llvm.load %91 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %93 = llvm.add %36, %9 : i64
          %94 = llvm.mul %93, %19 : i64
          %95 = llvm.add %94, %20 : i64
          %96 = llvm.getelementptr %30[%95] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %97 = llvm.load %96 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %98 = llvm.add %36, %8 : i64
          %99 = llvm.mul %98, %19 : i64
          %100 = llvm.add %99, %20 : i64
          %101 = llvm.getelementptr %30[%100] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %102 = llvm.load %101 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %103 = llvm.add %36, %7 : i64
          %104 = llvm.mul %103, %19 : i64
          %105 = llvm.add %104, %20 : i64
          %106 = llvm.getelementptr %30[%105] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %107 = llvm.load %106 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %108 = llvm.add %36, %6 : i64
          %109 = llvm.mul %108, %19 : i64
          %110 = llvm.add %109, %20 : i64
          %111 = llvm.getelementptr %30[%110] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %112 = llvm.load %111 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %113 = llvm.add %36, %5 : i64
          %114 = llvm.mul %113, %19 : i64
          %115 = llvm.add %114, %20 : i64
          %116 = llvm.getelementptr %30[%115] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %117 = llvm.load %116 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %118 = llvm.getelementptr inbounds|nuw %26[%36] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %119 = llvm.load %118 : !llvm.ptr -> f32
          %120 = llvm.insertelement %119, %1[%0 : i32] : vector<10xf32>
          %121 = llvm.shufflevector %120, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %122 = llvm.intr.fmuladd(%42, %121, %37) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %123 = llvm.getelementptr inbounds|nuw %26[%43] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %124 = llvm.load %123 : !llvm.ptr -> f32
          %125 = llvm.insertelement %124, %1[%0 : i32] : vector<10xf32>
          %126 = llvm.shufflevector %125, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %127 = llvm.intr.fmuladd(%47, %126, %122) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %128 = llvm.getelementptr inbounds|nuw %26[%48] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %129 = llvm.load %128 : !llvm.ptr -> f32
          %130 = llvm.insertelement %129, %1[%0 : i32] : vector<10xf32>
          %131 = llvm.shufflevector %130, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %132 = llvm.intr.fmuladd(%52, %131, %127) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %133 = llvm.getelementptr inbounds|nuw %26[%53] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %134 = llvm.load %133 : !llvm.ptr -> f32
          %135 = llvm.insertelement %134, %1[%0 : i32] : vector<10xf32>
          %136 = llvm.shufflevector %135, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %137 = llvm.intr.fmuladd(%57, %136, %132) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %138 = llvm.getelementptr inbounds|nuw %26[%58] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %139 = llvm.load %138 : !llvm.ptr -> f32
          %140 = llvm.insertelement %139, %1[%0 : i32] : vector<10xf32>
          %141 = llvm.shufflevector %140, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %142 = llvm.intr.fmuladd(%62, %141, %137) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %143 = llvm.getelementptr inbounds|nuw %26[%63] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %144 = llvm.load %143 : !llvm.ptr -> f32
          %145 = llvm.insertelement %144, %1[%0 : i32] : vector<10xf32>
          %146 = llvm.shufflevector %145, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %147 = llvm.intr.fmuladd(%67, %146, %142) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %148 = llvm.getelementptr inbounds|nuw %26[%68] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %149 = llvm.load %148 : !llvm.ptr -> f32
          %150 = llvm.insertelement %149, %1[%0 : i32] : vector<10xf32>
          %151 = llvm.shufflevector %150, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %152 = llvm.intr.fmuladd(%72, %151, %147) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %153 = llvm.getelementptr inbounds|nuw %26[%73] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %154 = llvm.load %153 : !llvm.ptr -> f32
          %155 = llvm.insertelement %154, %1[%0 : i32] : vector<10xf32>
          %156 = llvm.shufflevector %155, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %157 = llvm.intr.fmuladd(%77, %156, %152) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %158 = llvm.getelementptr inbounds|nuw %26[%78] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %159 = llvm.load %158 : !llvm.ptr -> f32
          %160 = llvm.insertelement %159, %1[%0 : i32] : vector<10xf32>
          %161 = llvm.shufflevector %160, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %162 = llvm.intr.fmuladd(%82, %161, %157) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %163 = llvm.getelementptr inbounds|nuw %26[%83] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %164 = llvm.load %163 : !llvm.ptr -> f32
          %165 = llvm.insertelement %164, %1[%0 : i32] : vector<10xf32>
          %166 = llvm.shufflevector %165, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %167 = llvm.intr.fmuladd(%87, %166, %162) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %168 = llvm.getelementptr inbounds|nuw %26[%88] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %169 = llvm.load %168 : !llvm.ptr -> f32
          %170 = llvm.insertelement %169, %1[%0 : i32] : vector<10xf32>
          %171 = llvm.shufflevector %170, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %172 = llvm.intr.fmuladd(%92, %171, %167) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %173 = llvm.getelementptr inbounds|nuw %26[%93] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %174 = llvm.load %173 : !llvm.ptr -> f32
          %175 = llvm.insertelement %174, %1[%0 : i32] : vector<10xf32>
          %176 = llvm.shufflevector %175, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %177 = llvm.intr.fmuladd(%97, %176, %172) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %178 = llvm.getelementptr inbounds|nuw %26[%98] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %179 = llvm.load %178 : !llvm.ptr -> f32
          %180 = llvm.insertelement %179, %1[%0 : i32] : vector<10xf32>
          %181 = llvm.shufflevector %180, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %182 = llvm.intr.fmuladd(%102, %181, %177) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %183 = llvm.getelementptr inbounds|nuw %26[%103] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %184 = llvm.load %183 : !llvm.ptr -> f32
          %185 = llvm.insertelement %184, %1[%0 : i32] : vector<10xf32>
          %186 = llvm.shufflevector %185, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %187 = llvm.intr.fmuladd(%107, %186, %182) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %188 = llvm.getelementptr inbounds|nuw %26[%108] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %189 = llvm.load %188 : !llvm.ptr -> f32
          %190 = llvm.insertelement %189, %1[%0 : i32] : vector<10xf32>
          %191 = llvm.shufflevector %190, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %192 = llvm.intr.fmuladd(%112, %191, %187) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %193 = llvm.getelementptr inbounds|nuw %26[%113] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %194 = llvm.load %193 : !llvm.ptr -> f32
          %195 = llvm.insertelement %194, %1[%0 : i32] : vector<10xf32>
          %196 = llvm.shufflevector %195, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %197 = llvm.intr.fmuladd(%117, %196, %192) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %198 = llvm.add %36, %22 overflow<nsw> : i64
          llvm.br ^bb1(%198, %197 : i64, vector<10xf32>)
        ^bb3:  // pred: ^bb1
          %199 = llvm.load %4 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %200 = llvm.fadd %37, %199 fastmath<contract> : vector<10xf32>
          llvm.store %200, %35 <alignment = 4> : vector<10xf32>, !llvm.ptr
          llvm.return %0 : i32
        }
        llvm.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%arg0: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg1: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}, %arg2: !llvm.ptr {llvm.align = 16 : i64, llvm.noalias, llvm.nonnull, llvm.noundef}) -> i32 {
          %0 = llvm.mlir.constant(0 : i32) : i32
          %1 = llvm.mlir.poison : vector<10xf32>
          %2 = llvm.mlir.constant(64 : i64) : i64
          %3 = llvm.mlir.constant(true) : i1
          %4 = llvm.mlir.constant(10 : i64) : i64
          %5 = llvm.mlir.constant(dense<127> : vector<10xi32>) : vector<10xi32>
          %6 = llvm.mlir.constant(dense<23> : vector<10xi32>) : vector<10xi32>
          %7 = llvm.mlir.constant(dense<1.270000e+02> : vector<10xf32>) : vector<10xf32>
          %8 = llvm.mlir.constant(dense<-1.270000e+02> : vector<10xf32>) : vector<10xf32>
          %9 = llvm.mlir.constant(dense<8.880000e+01> : vector<10xf32>) : vector<10xf32>
          %10 = llvm.mlir.constant(dense<-8.780000e+01> : vector<10xf32>) : vector<10xf32>
          %11 = llvm.mlir.constant(dense<0.166666657> : vector<10xf32>) : vector<10xf32>
          %12 = llvm.mlir.constant(dense<0.0416657962> : vector<10xf32>) : vector<10xf32>
          %13 = llvm.mlir.constant(dense<0.00833345205> : vector<10xf32>) : vector<10xf32>
          %14 = llvm.mlir.constant(dense<0.00139819994> : vector<10xf32>) : vector<10xf32>
          %15 = llvm.mlir.constant(dense<1.98756912E-4> : vector<10xf32>) : vector<10xf32>
          %16 = llvm.mlir.constant(dense<2.12194442E-4> : vector<10xf32>) : vector<10xf32>
          %17 = llvm.mlir.constant(dense<-0.693359375> : vector<10xf32>) : vector<10xf32>
          %18 = llvm.mlir.constant(dense<1.44269502> : vector<10xf32>) : vector<10xf32>
          %19 = llvm.mlir.constant(dense<1.000000e+00> : vector<10xf32>) : vector<10xf32>
          %20 = llvm.mlir.constant(dense<5.000000e-01> : vector<10xf32>) : vector<10xf32>
          %21 = llvm.mlir.constant(0.000000e+00 : f32) : f32
          %22 = llvm.mlir.constant(-3.40282347E+38 : f32) : f32
          %23 = llvm.mlir.constant(0 : i64) : i64
          %24 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %25 = llvm.extractvalue %24[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %26 = llvm.load %25 : !llvm.ptr -> !llvm.ptr
          %27 = llvm.getelementptr %26[512] : (!llvm.ptr) -> !llvm.ptr, i8
          llvm.intr.assume %3 ["align"(%27, %2 : !llvm.ptr, i64)] : i1
          %28 = llvm.load %arg1 : !llvm.ptr -> !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)>
          %29 = llvm.extractvalue %28[10] : !llvm.struct<"iree_hal_executable_dispatch_state_v0_t", (i32, i32, i16, i16, i32, i32, i16, i8, i8, ptr, ptr, ptr)> 
          %30 = llvm.getelementptr %29[1] : (!llvm.ptr) -> !llvm.ptr, !llvm.ptr
          %31 = llvm.load %30 : !llvm.ptr -> !llvm.ptr
          llvm.intr.assume %3 ["align"(%31, %2 : !llvm.ptr, i64)] : i1
          %32 = llvm.mul %23, %4 : i64
          %33 = llvm.add %32, %23 : i64
          %34 = llvm.getelementptr %27[%33] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          %35 = llvm.load %34 <alignment = 4> : !llvm.ptr -> vector<10xf32>
          %36 = llvm.intr.vector.reduce.fmax(%35) : (vector<10xf32>) -> f32
          %37 = llvm.intr.maxnum(%36, %22) : (f32, f32) -> f32
          %38 = llvm.insertelement %37, %1[%0 : i32] : vector<10xf32>
          %39 = llvm.shufflevector %38, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %40 = llvm.fsub %35, %39 fastmath<contract> : vector<10xf32>
          %41 = llvm.fcmp "uge" %40, %10 : vector<10xf32>
          %42 = llvm.select %41, %40, %10 : vector<10xi1>, vector<10xf32>
          %43 = llvm.fcmp "ule" %42, %9 : vector<10xf32>
          %44 = llvm.select %43, %42, %9 : vector<10xi1>, vector<10xf32>
          %45 = llvm.intr.fma(%44, %18, %20) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %46 = llvm.intr.floor(%45) : (vector<10xf32>) -> vector<10xf32>
          %47 = llvm.fcmp "uge" %46, %8 : vector<10xf32>
          %48 = llvm.select %47, %46, %8 : vector<10xi1>, vector<10xf32>
          %49 = llvm.fcmp "ule" %48, %7 : vector<10xf32>
          %50 = llvm.select %49, %48, %7 : vector<10xi1>, vector<10xf32>
          %51 = llvm.intr.fma(%17, %50, %44) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %52 = llvm.intr.fma(%16, %50, %51) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %53 = llvm.intr.fma(%52, %15, %14) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %54 = llvm.intr.fma(%53, %52, %13) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %55 = llvm.intr.fma(%54, %52, %12) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %56 = llvm.intr.fma(%55, %52, %11) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %57 = llvm.intr.fma(%56, %52, %20) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %58 = llvm.fmul %52, %52 fastmath<contract> : vector<10xf32>
          %59 = llvm.intr.fma(%57, %58, %52) : (vector<10xf32>, vector<10xf32>, vector<10xf32>) -> vector<10xf32>
          %60 = llvm.fadd %59, %19 fastmath<contract> : vector<10xf32>
          %61 = llvm.fptosi %50 : vector<10xf32> to vector<10xi32>
          %62 = llvm.add %61, %5 : vector<10xi32>
          %63 = llvm.shl %62, %6 : vector<10xi32>
          %64 = llvm.bitcast %63 : vector<10xi32> to vector<10xf32>
          %65 = llvm.fmul %60, %64 fastmath<contract> : vector<10xf32>
          %66 = llvm.intr.vector.reduce.fadd(%21, %65) : (f32, vector<10xf32>) -> f32
          %67 = llvm.insertelement %66, %1[%0 : i32] : vector<10xf32>
          %68 = llvm.shufflevector %67, %1 [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] : vector<10xf32> 
          %69 = llvm.fdiv %65, %68 : vector<10xf32>
          %70 = llvm.getelementptr %31[%33] : (!llvm.ptr, i64) -> !llvm.ptr, f32
          llvm.store %69, %70 <alignment = 4> : vector<10xf32>, !llvm.ptr
          llvm.return %0 : i32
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
      %ok, %value = hal.device.query<%device_n : !hal.device> key("hal.device.id" :: "local*") : i1, i1 = false
      %4 = scf.if %value -> (i1) {
        %ok_0, %value_1 = hal.device.query<%device_n : !hal.device> key("hal.executable.format" :: "embedded-elf-x86_64") : i1, i1 = false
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
      util.status.check_ok %c18_i32, "HAL device `__device_0` not found or unavailable: #hal.device.target<\22local\22, [#hal.executable.target<\22llvm-cpu\22, \22embedded-elf-x86_64\22, {cpu = \22znver5\22, cpu_features = \22+adx,+aes,+avx,+avx2,+avx512bf16,+avx512bitalg,+avx512bw,+avx512cd,+avx512dq,+avx512f,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,+avxvnni,+bmi,+bmi2,+clflushopt,+clwb,+clzero,+crc32,+cx16,+cx8,+f16c,+fma,+fsgsbase,+fxsr,+gfni,+invpcid,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,+mwaitx,+pclmul,+pku,+popcnt,+prefetchi,+prfchw,+rdpid,+rdpru,+rdrnd,+rdseed,+sahf,+sha,+shstk,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,+vaes,+vpclmulqdq,+wbnoinvd,+x87,+xsave,+xsavec,+xsaveopt,+xsaves,+64bit,+adx,+aes,-amx-avx512,-amx-bf16,-amx-complex,-amx-fp16,-amx-fp8,-amx-int8,-amx-movrs,-amx-tile,+avx,-avx10.1,-avx10.2,-avx10.3,-avx10v2aux,-avx10vpmldsabflydq,+avx2,+avx512bf16,+avx512bitalg,-avx512bmm,+avx512bw,+avx512cd,+avx512dq,+avx512f,-avx512fp16,+avx512ifma,+avx512vbmi,+avx512vbmi2,+avx512vl,+avx512vnni,+avx512vp2intersect,+avx512vpopcntdq,-avxifma,-avxneconvert,+avxvnni,-avxvnniint16,-avxvnniint8,+bmi,+bmi2,-ccmp,-cf,-cldemote,+clflushopt,+clwb,+clzero,+cmov,-cmpccxadd,+crc32,+cx16,+cx8,-egpr,-enqcmd,+f16c,+fma,-fma4,+fsgsbase,+fxsr,+gfni,-hreset,+invpcid,-jmpabs,-kl,-lwp,+lzcnt,+mmx,+movbe,+movdir64b,+movdiri,-movrs,+mwaitx,-ndd,-nf,+pclmul,-pconfig,+pku,+popcnt,-ppx,+prefetchi,+prfchw,-ptwrite,-push2pop2,-raoint,+rdpid,+rdpru,+rdrnd,+rdseed,-rtm,+sahf,-serialize,-sgx,+sha,-sha512,+shstk,-sm3,-sm4,+sse,+sse2,+sse3,+sse4.1,+sse4.2,+sse4a,+ssse3,-tbm,-tsxldtrk,-uintr,-usermsr,+vaes,+vpclmulqdq,-waitpkg,+wbnoinvd,-widekl,-xop,+xsave,+xsavec,+xsaveopt,+xsaves,-zu\22, data_layout = \22e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128\22, iree.encoding.resolver = #iree_cpu.cpu_encoding_resolver<>, max_stack_allocation_size = 32768 : i64, native_vector_size = 64 : i64, target_triple = \22x86_64-unknown-unknown-eabi-elf\22}>]>"
    }
    util.global.store %1#2, @__device_0 : !hal.device
    util.return
  }
  util.global private @__device_0_query_0_hal_executable_format_embedded_elf_x86_64 : i1
  util.initializer {
    %__device_0 = util.global.load @__device_0 : !hal.device
    %ok, %value = hal.device.query<%__device_0 : !hal.device> key("hal.executable.format" :: "embedded-elf-x86_64") : i1, i1 = false
    util.global.store %value, @__device_0_query_0_hal_executable_format_embedded_elf_x86_64 : i1
    util.return
  }
  util.global private @__device_0_executable_0_mnist_linked : !hal.executable
  util.initializer {
    %c-1_i64 = arith.constant -1 : i64
    %c-1 = arith.constant -1 : index
    %c0 = arith.constant 0 : index
    %c14_i32 = arith.constant 14 : i32
    %0 = util.null : !hal.executable
    %__device_0_query_0_hal_executable_format_embedded_elf_x86_64 = util.global.load @__device_0_query_0_hal_executable_format_embedded_elf_x86_64 : i1
    %__device_0 = util.global.load @__device_0 : !hal.device
    %1 = arith.select %__device_0_query_0_hal_executable_format_embedded_elf_x86_64, %c0, %c-1 : index
    %2 = arith.cmpi eq, %1, %c0 : index
    %3 = scf.if %2 -> (!hal.executable) {
      %executable = hal.executable.create device(%__device_0 : !hal.device) affinity(%c-1_i64) target(@mnist_linked::@embedded_elf_x86_64) : !hal.executable
      scf.yield %executable : !hal.executable
    } else {
      util.status.check_ok %c14_i32, "HAL device `__device_0` does not support any variant of executable `mnist_linked`; available formats: [embedded-elf-x86_64]"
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
    %function_id = hal.executable.lookup.function target(%__device_0_executable_0_mnist_linked : !hal.executable) function(@mnist_linked::@embedded_elf_x86_64::@predict_dispatch_0_vecmat_128x784_f32) : i64
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%__device_0_executable_0_mnist_linked : !hal.executable)[%function_id] workgroups([%c4, %c1, %c1]) bindings([
      (%c0 : index)[%c0, %c3136], 
      (%arg2 : !hal.buffer)[%c0, %c407040], 
      (%c2 : index)[%c0, %c576]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    %function_id_0 = hal.executable.lookup.function target(%__device_0_executable_0_mnist_linked : !hal.executable) function(@mnist_linked::@embedded_elf_x86_64::@predict_dispatch_1_vecmat_10x128_f32) : i64
    hal.command_buffer.dispatch<%cmd : !hal.command_buffer> target(%__device_0_executable_0_mnist_linked : !hal.executable)[%function_id_0] workgroups([%c1, %c1, %c1]) bindings([
      (%c2 : index)[%c0, %c576], 
      (%arg2 : !hal.buffer)[%c0, %c407040], 
      (%c2 : index)[%c0, %c576]
    ]) flags("None")
    hal.command_buffer.execution_barrier<%cmd : !hal.command_buffer> source("Dispatch|Transfer|CommandRetire") target("CommandIssue|Dispatch|Transfer") flags("None")
    %function_id_1 = hal.executable.lookup.function target(%__device_0_executable_0_mnist_linked : !hal.executable) function(@mnist_linked::@embedded_elf_x86_64::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store) : i64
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
