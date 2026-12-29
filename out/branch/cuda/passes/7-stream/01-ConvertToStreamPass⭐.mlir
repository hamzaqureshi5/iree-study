// PASS: ConvertToStream
// WHAT: KEY. Turns tensors into !stream.resource (memory with a size) and flow.dispatch into 
//       stream.tensor.dispatch. The * in resource<*> means "use not known yet". 
// WHY: The device works on memory, not on tensors. This is the step from flow to stream.

// -----// IR Dump After ConvertToStreamPass: iree-stream-conversion ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  stream.executable private @main_dispatch_0 {
    stream.executable.export public @main_dispatch_0_matmul_64x64x64_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @main_dispatch_0_matmul_64x64x64_f32(%arg0: !stream.binding, %arg1: !stream.binding, %arg2: !stream.binding) {
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>>
        %2 = stream.binding.subspan %arg2[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        %cst = arith.constant 0.000000e+00 : f32
        %3 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %4 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<64x64xf32>> -> tensor<64x64xf32>
        %5 = tensor.empty() : tensor<64x64xf32>
        %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<64x64xf32>) -> tensor<64x64xf32>
        %7 = linalg.matmul ins(%3, %4 : tensor<64x64xf32>, tensor<64x64xf32>) outs(%6 : tensor<64x64xf32>) -> tensor<64x64xf32>
        iree_tensor_ext.dispatch.tensor.store %7, %2, offsets = [0, 0], sizes = [64, 64], strides = [1, 1] : tensor<64x64xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<64x64xf32>>
        return
      }
    }
  }
  util.func public @main(%arg0: !hal.buffer_view, %arg1: !hal.buffer_view, %arg2: !hal.buffer_view) -> (!hal.buffer_view, !hal.buffer_view) attributes {iree.abi.stub, iree.reflection = {iree.abi.declaration = "sync func @main(%input0: tensor<64x64xf32>, %input1: tensor<64x64xf32>, %input2: tensor<128x64xf32>) -> (%output0: tensor<64x64xf32>, %output1: tensor<128x64xf32>)"}} {
    %c0 = arith.constant 0 : index
    %c32 = arith.constant 32 : index
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    %c64 = arith.constant 64 : index
    %c64_0 = arith.constant 64 : index
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c64, %c64_0]) type(%element_type_f32) encoding(%dense_row_major)
    %0 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<64x64xf32> : index
    %1 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<64x64xf32> in !stream.resource<external>{%0}
    %2 = stream.async.cast on(#hal.device.affinity<@__device_0>) %1 : !stream.resource<external>{%0} -> !stream.resource<*>{%0}
    %element_type_f32_1 = hal.element_type<f32> : i32
    %dense_row_major_2 = hal.encoding_type<dense_row_major> : i32
    %c64_3 = arith.constant 64 : index
    %c64_4 = arith.constant 64 : index
    hal.buffer_view.assert<%arg1 : !hal.buffer_view> message("input1") shape([%c64_3, %c64_4]) type(%element_type_f32_1) encoding(%dense_row_major_2)
    %3 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<64x64xf32> : index
    %4 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg1 : !hal.buffer_view -> tensor<64x64xf32> in !stream.resource<external>{%3}
    %5 = stream.async.cast on(#hal.device.affinity<@__device_0>) %4 : !stream.resource<external>{%3} -> !stream.resource<*>{%3}
    %element_type_f32_5 = hal.element_type<f32> : i32
    %dense_row_major_6 = hal.encoding_type<dense_row_major> : i32
    %c128 = arith.constant 128 : index
    %c64_7 = arith.constant 64 : index
    hal.buffer_view.assert<%arg2 : !hal.buffer_view> message("input2") shape([%c128, %c64_7]) type(%element_type_f32_5) encoding(%dense_row_major_6)
    %6 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<128x64xf32> : index
    %7 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg2 : !hal.buffer_view -> tensor<128x64xf32> in !stream.resource<external>{%6}
    %8 = stream.async.cast on(#hal.device.affinity<@__device_0>) %7 : !stream.resource<external>{%6} -> !stream.resource<*>{%6}
    %9 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<64x64xf32> : index
    %10 = stream.tensor.dispatch on(#hal.device.affinity<@__device_0>) @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%2, %5) : (tensor<64x64xf32> in !stream.resource<*>{%0}, tensor<64x64xf32> in !stream.resource<*>{%3}) -> tensor<64x64xf32> in !stream.resource<*>{%9}
    %11 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<64x64xf32> : index
    %12 = stream.tensor.dispatch on(#hal.device.affinity<@__device_0>) @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%5, %2) : (tensor<64x64xf32> in !stream.resource<*>{%3}, tensor<64x64xf32> in !stream.resource<*>{%0}) -> tensor<64x64xf32> in !stream.resource<*>{%11}
    %13 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<64x64xf32> : index
    %14 = stream.tensor.dispatch on(#hal.device.affinity<@__device_0>) @main_dispatch_0::@main_dispatch_0_matmul_64x64x64_f32(%10, %12) : (tensor<64x64xf32> in !stream.resource<*>{%9}, tensor<64x64xf32> in !stream.resource<*>{%11}) -> tensor<64x64xf32> in !stream.resource<*>{%13}
    %15 = stream.tensor.update on(#hal.device.affinity<@__device_0>) %10, %8[%c32, %c0] : tensor<64x64xf32> in !stream.resource<*>{%9} -> tensor<128x64xf32> in %8 as !stream.resource<*>{%6}
    %16 = stream.async.cast on(#hal.device.affinity<@__device_0>) %14 : !stream.resource<*>{%13} -> !stream.resource<external>{%13}
    %17 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %16 : tensor<64x64xf32> in !stream.resource<external>{%13} -> !hal.buffer_view
    %18 = stream.async.cast on(#hal.device.affinity<@__device_0>) %15 : !stream.resource<*>{%6} -> !stream.resource<external>{%6}
    %19 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %18 : tensor<128x64xf32> in !stream.resource<external>{%6} -> !hal.buffer_view
    util.return %17, %19 : !hal.buffer_view, !hal.buffer_view
  }
}



// ===== EXAMPLE: what this pass does (small) =====
// IN SHORT: tensors become memory.
//
// CONCEPT:
//   A tensor is a value: it has a shape, but no place in memory.
//   A device works with memory, so the stream dialect uses resources: a number of bytes with a purpose.
//   From here the compiler can plan memory and the order of work.
//
// BEFORE:
//   %in  = hal.tensor.import %arg0        -> tensor<1x4xf32>     // a value with a shape
//   %out = flow.dispatch @kernel(%in)     -> tensor<1x2xf32>
//
// AFTER:
//   %size = stream.tensor.sizeof tensor<1x4xf32>                 // how many bytes?
//   %in   = stream.tensor.import %arg0    -> resource<external>{%size}   // memory of that size
//   %a    = stream.async.cast %in         -> resource<*>{%size}  // * = use not decided yet
//   %out  = stream.tensor.dispatch @kernel(%a) -> resource<*>
//
// WHAT CHANGED:
//   1. Each tensor became a resource, which is memory with a size.
//   2. sizeof was added to ask for the size. The number comes in a later pass.
//   3. flow.dispatch became stream.tensor.dispatch. The kernel does the same work.
//
// WHY IT CHANGED:
//   - The device does not know tensors. It only reads and writes memory.
//   - To plan memory, the compiler must first show it in the IR.
