// PASS: PackDispatchOperands
// WHAT: Converts the numbers passed to a kernel into i32 values. A 64-bit number becomes two i32 
//       values. 
// WHY: The device interface accepts only i32 for these numbers.

// -----// IR Dump After PackDispatchOperandsPass: iree-stream-pack-dispatch-operands ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d0, d1)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  stream.executable private @main_dispatch_0 {
    stream.executable.export public @main_dispatch_0_matmul_1x2x4_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0_matmul_1x2x4_f32(%arg0: !stream.binding {stream.alignment = 64 : index}, %arg1: !stream.binding {stream.alignment = 64 : index}, %arg2: i32, %arg3: i32, %arg4: i32, %arg5: i32) {
        %c32_i64 = arith.constant 32 : i64
        %0 = arith.extui %arg3 : i32 to i64
        %1 = arith.shli %0, %c32_i64 : i64
        %2 = arith.extui %arg2 : i32 to i64
        %3 = arith.ori %2, %1 : i64
        %4 = arith.index_castui %3 {stream.values = [0 : index]} : i64 to index
        %c32_i64_0 = arith.constant 32 : i64
        %5 = arith.extui %arg5 : i32 to i64
        %6 = arith.shli %5, %c32_i64_0 : i64
        %7 = arith.extui %arg4 : i32 to i64
        %8 = arith.ori %7, %6 : i64
        %9 = arith.index_castui %8 {stream.values = [0 : index]} : i64 to index
        %10:2 = util.assume.int 
            %4<umin = 0, umax = 0>, 
            %9<umin = 0, umax = 0>
          : index, index
        %cst = arith.constant 0.000000e+00 : f32
        %cst_1 = arith.constant 5.000000e-01 : f32
        %cst_2 = arith.constant dense<[[1.000000e+00, -1.000000e+00], [2.000000e+00, -2.000000e+00], [3.000000e+00, -3.000000e+00], [4.000000e+00, -4.000000e+00]]> : tensor<4x2xf32>
        %c0 = arith.constant 0 : index
        %11 = stream.binding.subspan %arg0[%10#0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>>
        %12 = stream.binding.subspan %arg1[%10#1] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
        %13 = iree_tensor_ext.dispatch.tensor.load %11, offsets = [0, 0], sizes = [1, 4], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x4xf32>> -> tensor<1x4xf32>
        %14 = tensor.empty() : tensor<1x2xf32>
        %15 = linalg.fill ins(%cst : f32) outs(%14 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %16 = linalg.matmul ins(%13, %cst_2 : tensor<1x4xf32>, tensor<4x2xf32>) outs(%15 : tensor<1x2xf32>) -> tensor<1x2xf32>
        %17 = linalg.generic {indexing_maps = [#map, #map], iterator_types = ["parallel", "parallel"]} ins(%16 : tensor<1x2xf32>) outs(%14 : tensor<1x2xf32>) {
        ^bb0(%in: f32, %out: f32):
          %18 = arith.addf %in, %cst_1 : f32
          %19 = arith.maximumf %18, %cst : f32
          linalg.yield %19 : f32
        } -> tensor<1x2xf32>
        iree_tensor_ext.dispatch.tensor.store %17, %12, offsets = [0, 0], sizes = [1, 2], strides = [1, 1] : tensor<1x2xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x2xf32>>
        return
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
    %c0_0 = arith.constant 0 : index
    %c0_i64 = arith.constant 0 : i64
    %c0_i32 = arith.constant 0 : i32
    %c32_i64 = arith.constant 32 : i64
    %c0_i32_1 = arith.constant 0 : i32
    %c0_i64_2 = arith.constant 0 : i64
    %c0_i32_3 = arith.constant 0 : i32
    %c32_i64_4 = arith.constant 32 : i64
    %c0_i32_5 = arith.constant 0 : i32
    %1 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%result_timepoint) => with(%0 as %arg1: !stream.resource<external>{%c16}, %result as %arg2: !stream.resource<external>{%c8}) {
      stream.cmd.dispatch @main_dispatch_0::@main_dispatch_0_matmul_1x2x4_f32(%c0_i32, %c0_i32_1, %c0_i32_3, %c0_i32_5 : i32, i32, i32, i32) {
        ro %arg1[%c0_0 for %c16] : !stream.resource<external>{%c16},
        wo %arg2[%c0_0 for %c8] : !stream.resource<external>{%c8}
      }
    } => !stream.timepoint
    %2 = stream.timepoint.await %1 => %result : !stream.resource<external>{%c8}
    %3 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %2 : tensor<1x2xf32> in !stream.resource<external>{%c8} -> !hal.buffer_view
    util.return %3 : !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: one 64-bit number becomes two 32-bit numbers.
//
// CONCEPT:
//   Besides buffers, a kernel can get a few small numbers, such as offsets.
//   The device interface passes them as 32-bit values. Larger numbers must be split and joined again.
//
// BEFORE:
//   func.func @kernel(..., %offset: index)
//
// AFTER:
//   func.func @kernel(..., %low: i32, %high: i32)           // one 64-bit number, two halves
//     %offset = %low | (%high << 32)                        // joined again inside the kernel
//
// WHAT CHANGED:
//   1. The 64-bit offset was split into two 32-bit numbers, low and high.
//   2. The kernel joins them again, so it gets the same value.
//
// WHY IT CHANGED:
//   - The device interface accepts only 32-bit numbers for these arguments.
