// PASS: MaterializeInterfaces
// WHAT: KEY. Turns stream.executable into hal.executable, with one variant for each target (CPU or 
//       CUDA). Kernel arguments become numbered bindings. 
// WHY: Codegen must know which device it compiles for, and in which numbered slot each buffer will 
//       arrive.

// -----// IR Dump After MaterializeInterfacesPass: iree-hal-materialize-interfaces ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  hal.executable private @main_dispatch_0 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @main_dispatch_0_matmul_1x2x4_f32 ordinal(0) layout(#pipeline_layout) count(%arg0: !hal.device) -> (index, index, index) {
        %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
        hal.return %x, %y, %z : index, index, index
      }
      builtin.module {
        func.func @main_dispatch_0_matmul_1x2x4_f32() {
          %cst = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
          %cst_0 = arith.constant 5.000000e-01 : f32
          %cst_1 = arith.constant 0.000000e+00 : f32
          %c0 = arith.constant 0 : index
          %0 = hal.interface.binding.subspan layout(#pipeline_layout) binding(0) alignment(64) offset(%c0) flags("ReadOnly|Indirect") : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>
          %1 = hal.interface.binding.subspan layout(#pipeline_layout) binding(1) alignment(64) offset(%c0) flags(Indirect) : !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
          %2 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
          %3 = tensor.empty() : tensor<1x2xf32>
          %4 = linalg.fill ins(%cst_1 : f32) outs(%3 : tensor<1x2xf32>) -> tensor<1x2xf32>
          %5 = linalg.matmul ins(%2, %cst : tensor<1x4xf32>, tensor<4x2xf32>) outs(%4 : tensor<1x2xf32>) -> tensor<1x2xf32>
          %6 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%5 : tensor<1x2xf32>) outs(%3 : tensor<1x2xf32>) {
          ^bb0(%in: f32, %out: f32):
            %7 = arith.addf %in, %cst_0 : f32
            %8 = arith.maximumf %7, %cst_1 : f32
            linalg.yield %8 : f32
          } -> tensor<1x2xf32>
          iree_tensor_ext.dispatch.tensor.store %6, %1, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
          return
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
    %0 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x4xf32> in !stream.resource<external>{%c16}
    %result, %result_timepoint = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<external>{%c8} => !stream.timepoint
    %1 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%result_timepoint) => with(%0 as %arg1: !stream.resource<external>{%c16}, %result as %arg2: !stream.resource<external>{%c8}) {
      stream.cmd.dispatch @main_dispatch_0::@cuda_nvptx_fb::@main_dispatch_0_matmul_1x2x4_f32 {
        ro %arg1[%c0 for %c16] : !stream.resource<external>{%c16},
        wo %arg2[%c0 for %c8] : !stream.resource<external>{%c8}
      }
    } => !stream.timepoint
    %2 = stream.timepoint.await %1 => %result : !stream.resource<external>{%c8}
    %3 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %2 : tensor<1x2xf32> in !stream.resource<external>{%c8} -> !hal.buffer_view
    util.return %3 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small, CPU) =====
// IN SHORT: prepare the kernel for one real target.
//
// CONCEPT:
//   Until now the kernel was for no particular device. A variant is the kernel for one target.
//   The interface is the agreement between host and kernel: which slot holds which buffer.
//   Both sides use slot numbers, so they can be compiled separately.
//
// BEFORE:
//   stream.executable @main_dispatch_0 {                         // no target yet
//     func.func @kernel(%arg0: !stream.binding, %arg1: !stream.binding) {
//       %in  = stream.binding.subspan %arg0[0]                   // input buffer
//       %out = stream.binding.subspan %arg1[0]                   // output buffer
//       matmul, add, relu
//     }
//   }
//   stream.cmd.dispatch @main_dispatch_0::@kernel
//
// AFTER:
//   hal.executable @main_dispatch_0 {
//     hal.executable.variant @embedded_elf_x86_64 {              // the target (@cuda_nvptx_fb on CUDA)
//       func.func @kernel() {                                    // no arguments any more
//         %in  = hal.interface.binding.subspan binding(0) offset(0)    // slot 0 = input
//         %out = hal.interface.binding.subspan binding(1) offset(0)    // slot 1 = output
//         matmul, add, relu                                      // unchanged
//       }
//     }
//   }
//   stream.cmd.dispatch @main_dispatch_0::@embedded_elf_x86_64::@kernel
//
// WHAT CHANGED:
//   1. stream.executable became hal.executable, with a variant inside for the target.
//   2. The kernel arguments became numbered slots: binding(0) and binding(1).
//   3. The layout was added. It lists the slots, and says that slot 0 is read only.
//   4. The dispatch in @main now also names the variant. The rest of @main is the same.
//
// WHY IT CHANGED:
//   - CPU and CUDA need different code, so codegen must know the target.
//   - Host and kernel are compiled separately. The slot numbers are how they agree on the buffers.
