// PASS: AnnotateDispatchArguments
// WHAT: Adds known facts to the kernel arguments, such as alignment = 64 and possible values. 
// WHY: Codegen sees only the kernel, so facts from the host side must be written there.

// -----// IR Dump After AnnotateDispatchArgumentsPass: iree-stream-annotate-dispatch-arguments ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  stream.executable private @main_dispatch_0 {
    stream.executable.export public @main_dispatch_0_matmul_512x512x512_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0_matmul_512x512x512_f32(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: !stream.binding {stream.alignment = 64 : index}, %arg3: index {stream.values = [0 : index]}, %arg4: index {stream.values = [0 : index]}, %arg5: index {stream.values = [0 : index]}) {
        %cst = arith.constant 0.000000e+00 : f32
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%arg3] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<512x512xf32>>
        %1 = stream.binding.subspan %arg1[%arg4] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<512x512xf32>>
        %2 = stream.binding.subspan %arg2[%arg5] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<512x512xf32>>
        %3 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [512, 512], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<512x512xf32>> -> tensor<512x512xf32>
        %4 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [512, 512], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<512x512xf32>> -> tensor<512x512xf32>
        %5 = tensor.empty() : tensor<512x512xf32>
        %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<512x512xf32>) -> tensor<512x512xf32>
        %7 = linalg.matmul ins(%3, %4 : tensor<512x512xf32>, tensor<512x512xf32>) outs(%6 : tensor<512x512xf32>) -> tensor<512x512xf32>
        iree_tensor_ext.dispatch.tensor.store %7, %2, offsets = [0, 0], sizes = [512, 512], strides = [1, 1] : tensor<512x512xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<512x512xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<512x512xf32>, %input1: tensor<512x512xf32>) -> (%output0: tensor<512x512xf32>)"}} {
    %c0 = arith.constant 0 : index
    %c1048576 = arith.constant 1048576 : index
    %c512 = arith.constant 512 : index
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c512, %c512]) type(%element_type_f32) encoding(%dense_row_major)
    %0 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<512x512xf32> in !stream.resource<external>{%c1048576}
    hal.buffer_view.assert<%arg1 : !hal.buffer_view> message("input1") shape([%c512, %c512]) type(%element_type_f32) encoding(%dense_row_major)
    %1 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg1 : !hal.buffer_view -> tensor<512x512xf32> in !stream.resource<external>{%c1048576}
    %result, %result_timepoint = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<external>{%c1048576} => !stream.timepoint
    %c0_0 = arith.constant 0 : index
    %2 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%result_timepoint) => with(%0 as %arg2: !stream.resource<external>{%c1048576}, %1 as %arg3: !stream.resource<external>{%c1048576}, %result as %arg4: !stream.resource<external>{%c1048576}) {
      stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_512x512x512_f32(%c0, %c0, %c0 : index, index, index) {
        ro %arg2[%c0_0 for %c1048576] : !stream.resource<external>{%c1048576},
        ro %arg3[%c0_0 for %c1048576] : !stream.resource<external>{%c1048576},
        wo %arg4[%c0_0 for %c1048576] : !stream.resource<external>{%c1048576}
      }
    } => !stream.timepoint
    %3 = stream.timepoint.await %2 => %result : !stream.resource<external>{%c1048576}
    %4 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %3 : tensor<512x512xf32> in !stream.resource<external>{%c1048576} -> !hal.buffer_view
    util.return %4 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: write known facts on the kernel arguments.
//
// CONCEPT:
//   Host code and kernel code are compiled separately from here on.
//   Facts that only the host knows, such as alignment, are written on the kernel's arguments.
//   Alignment means the address is a multiple of a number, here 64.
//
// BEFORE:
//   func.func @kernel(%arg0: !stream.binding, %arg1: !stream.binding)
//
// AFTER:
//   func.func @kernel(%arg0: !stream.binding {stream.alignment = 64},
//                     %arg1: !stream.binding {stream.alignment = 64})
//
// WHAT CHANGED:
//   1. A note was added to each argument: the buffer address is a multiple of 64.
//   2. Only information was added. The computation is unchanged.
//
// WHY IT CHANGED:
//   - Codegen looks at the kernel only, and cannot see how the host allocated the memory.
//   - When it knows the alignment, it can use faster memory instructions.
