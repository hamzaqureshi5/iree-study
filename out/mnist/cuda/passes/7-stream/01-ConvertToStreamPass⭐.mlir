// PASS: ConvertToStream
// WHAT: KEY. Turns tensors into !stream.resource (memory with a size) and flow.dispatch into 
//       stream.tensor.dispatch. The * in resource<*> means "use not known yet". 
// WHY: The device works on memory, not on tensors. This is the step from flow to stream.

// -----// IR Dump After ConvertToStreamPass: iree-stream-conversion ('builtin.module' operation) //----- //
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0) -> (d0)>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  stream.executable private @predict_dispatch_0 {
    stream.executable.export public @predict_dispatch_0_vecmat_128x784_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_0_vecmat_128x784_f32(%arg0: !stream.binding, %arg1: !stream.binding, %arg2: !stream.binding, %arg3: !stream.binding) {
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>>
        %2 = stream.binding.subspan %arg2[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>
        %3 = stream.binding.subspan %arg3[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
        %cst = arith.constant 0.000000e+00 : f32
        %4 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0], sizes = [784], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784xf32>> -> tensor<784xf32>
        %5 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [784, 128], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<784x128xf32>> -> tensor<784x128xf32>
        %6 = iree_tensor_ext.dispatch.tensor.load %2, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %7 = tensor.empty() : tensor<128xf32>
        %8 = linalg.fill ins(%cst : f32) outs(%7 : tensor<128xf32>) -> tensor<128xf32>
        %9 = linalg.vecmat ins(%4, %5 : tensor<784xf32>, tensor<784x128xf32>) outs(%8 : tensor<128xf32>) -> tensor<128xf32>
        %10 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%9, %6 : tensor<128xf32>, tensor<128xf32>) outs(%7 : tensor<128xf32>) {
        ^bb0(%in: f32, %in_0: f32, %out: f32):
          %11 = arith.addf %in, %in_0 : f32
          %12 = arith.maximumf %11, %cst : f32
          linalg.yield %12 : f32
        } -> tensor<128xf32>
        iree_tensor_ext.dispatch.tensor.store %10, %3, offsets = [0], sizes = [128], strides = [1] : tensor<128xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<128xf32>>
        return
      }
    }
  }
  stream.executable private @predict_dispatch_1 {
    stream.executable.export public @predict_dispatch_1_vecmat_10x128_f32 workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_1_vecmat_10x128_f32(%arg0: !stream.binding, %arg1: !stream.binding, %arg2: !stream.binding) {
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>>
        %2 = stream.binding.subspan %arg2[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
        %cst = arith.constant 0.000000e+00 : f32
        %cst_0 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
        %3 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0], sizes = [128], strides = [1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128xf32>> -> tensor<128xf32>
        %4 = iree_tensor_ext.dispatch.tensor.load %1, offsets = [0, 0], sizes = [128, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<128x10xf32>> -> tensor<128x10xf32>
        %5 = tensor.empty() : tensor<10xf32>
        %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<10xf32>) -> tensor<10xf32>
        %7 = linalg.vecmat ins(%3, %4 : tensor<128xf32>, tensor<128x10xf32>) outs(%6 : tensor<10xf32>) -> tensor<10xf32>
        %8 = linalg.generic {indexing_maps = [#map, #map, #map], iterator_types = ["parallel"]} ins(%7, %cst_0 : tensor<10xf32>, tensor<10xf32>) outs(%5 : tensor<10xf32>) {
        ^bb0(%in: f32, %in_1: f32, %out: f32):
          %9 = arith.addf %in, %in_1 : f32
          linalg.yield %9 : f32
        } -> tensor<10xf32>
        iree_tensor_ext.dispatch.tensor.store %8, %2, offsets = [0], sizes = [10], strides = [1] : tensor<10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<10xf32>>
        return
      }
    }
  }
  stream.executable private @predict_dispatch_2 {
    stream.executable.export public @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store workgroups() -> (index, index, index) {
      %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
      stream.return %x, %y, %z : index, index, index
    }
    builtin.module {
      func.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%arg0: !stream.binding, %arg1: !stream.binding) {
        %c0 = arith.constant 0 : index
        %0 = stream.binding.subspan %arg0[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>>
        %1 = stream.binding.subspan %arg1[%c0] : !stream.binding -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        %2 = iree_tensor_ext.dispatch.tensor.load %0, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : !iree_tensor_ext.dispatch.tensor<readonly:tensor<1x10xf32>> -> tensor<1x10xf32>
        %3 = tensor.empty() : tensor<1x10xf32>
        %4 = linalg.softmax dimension(1) ins(%2 : tensor<1x10xf32>) outs(%3 : tensor<1x10xf32>) -> tensor<1x10xf32>
        iree_tensor_ext.dispatch.tensor.store %4, %1, offsets = [0, 0], sizes = [1, 10], strides = [1, 1] : tensor<1x10xf32> -> !iree_tensor_ext.dispatch.tensor<writeonly:tensor<1x10xf32>>
        return
      }
    }
  }
  util.global private @__constant_tensor_128x10xf32 : !stream.resource<constant>
  util.global private @__constant_tensor_128x10xf32__size : index
  util.initializer {
    %cst = stream.tensor.constant on(#hal.device.affinity<@__device_0>) : tensor<128x10xf32> in !stream.resource<constant> = dense_resource<__elided__> : tensor<128x10xf32>
    %0 = stream.resource.size %cst : !stream.resource<constant>
    util.global.store %cst, @__constant_tensor_128x10xf32 : !stream.resource<constant>
    util.global.store %0, @__constant_tensor_128x10xf32__size : index
    util.return
  }
  util.global private @__constant_tensor_128xf32 : !stream.resource<constant>
  util.global private @__constant_tensor_128xf32__size : index
  util.initializer {
    %cst = stream.tensor.constant on(#hal.device.affinity<@__device_0>) : tensor<128xf32> in !stream.resource<constant> = dense_resource<__elided__> : tensor<128xf32>
    %0 = stream.resource.size %cst : !stream.resource<constant>
    util.global.store %cst, @__constant_tensor_128xf32 : !stream.resource<constant>
    util.global.store %0, @__constant_tensor_128xf32__size : index
    util.return
  }
  util.global private @__constant_tensor_784x128xf32 : !stream.resource<constant>
  util.global private @__constant_tensor_784x128xf32__size : index
  util.initializer {
    %cst = stream.tensor.constant on(#hal.device.affinity<@__device_0>) : tensor<784x128xf32> in !stream.resource<constant> = dense_resource<__elided__> : tensor<784x128xf32>
    %0 = stream.resource.size %cst : !stream.resource<constant>
    util.global.store %cst, @__constant_tensor_784x128xf32 : !stream.resource<constant>
    util.global.store %0, @__constant_tensor_784x128xf32__size : index
    util.return
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %__constant_tensor_128x10xf32 = util.global.load @__constant_tensor_128x10xf32 : !stream.resource<constant>
    %__constant_tensor_128x10xf32__size = util.global.load @__constant_tensor_128x10xf32__size : index
    %0 = stream.async.transfer %__constant_tensor_128x10xf32 : !stream.resource<constant>{%__constant_tensor_128x10xf32__size} from(#hal.device.affinity<@__device_0>) -> to(#hal.device.affinity<@__device_0>) !stream.resource<*>{%__constant_tensor_128x10xf32__size}
    %__constant_tensor_128xf32 = util.global.load @__constant_tensor_128xf32 : !stream.resource<constant>
    %__constant_tensor_128xf32__size = util.global.load @__constant_tensor_128xf32__size : index
    %1 = stream.async.transfer %__constant_tensor_128xf32 : !stream.resource<constant>{%__constant_tensor_128xf32__size} from(#hal.device.affinity<@__device_0>) -> to(#hal.device.affinity<@__device_0>) !stream.resource<*>{%__constant_tensor_128xf32__size}
    %__constant_tensor_784x128xf32 = util.global.load @__constant_tensor_784x128xf32 : !stream.resource<constant>
    %__constant_tensor_784x128xf32__size = util.global.load @__constant_tensor_784x128xf32__size : index
    %2 = stream.async.transfer %__constant_tensor_784x128xf32 : !stream.resource<constant>{%__constant_tensor_784x128xf32__size} from(#hal.device.affinity<@__device_0>) -> to(#hal.device.affinity<@__device_0>) !stream.resource<*>{%__constant_tensor_784x128xf32__size}
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    %c1 = arith.constant 1 : index
    %c28 = arith.constant 28 : index
    %c28_0 = arith.constant 28 : index
    %c1_1 = arith.constant 1 : index
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c28, %c28_0, %c1_1]) type(%element_type_f32) encoding(%dense_row_major)
    %3 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<1x28x28x1xf32> : index
    %4 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x28x28x1xf32> in !stream.resource<external>{%3}
    %5 = stream.async.cast on(#hal.device.affinity<@__device_0>) %4 : !stream.resource<external>{%3} -> !stream.resource<*>{%3}
    %6 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<784xf32> : index
    %7 = stream.tensor.clone on(#hal.device.affinity<@__device_0>) %5 : tensor<1x28x28x1xf32> in !stream.resource<*>{%3} -> tensor<784xf32> in !stream.resource<*>{%6}
    %8 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<128xf32> : index
    %9 = stream.tensor.dispatch on(#hal.device.affinity<@__device_0>) @predict_dispatch_0::@predict_dispatch_0_vecmat_128x784_f32(%7, %2, %1) : (tensor<784xf32> in !stream.resource<*>{%6}, tensor<784x128xf32> in !stream.resource<*>{%__constant_tensor_784x128xf32__size}, tensor<128xf32> in !stream.resource<*>{%__constant_tensor_128xf32__size}) -> tensor<128xf32> in !stream.resource<*>{%8}
    %10 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<10xf32> : index
    %11 = stream.tensor.dispatch on(#hal.device.affinity<@__device_0>) @predict_dispatch_1::@predict_dispatch_1_vecmat_10x128_f32(%9, %0) : (tensor<128xf32> in !stream.resource<*>{%8}, tensor<128x10xf32> in !stream.resource<*>{%__constant_tensor_128x10xf32__size}) -> tensor<10xf32> in !stream.resource<*>{%10}
    %12 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<1x10xf32> : index
    %13 = stream.tensor.clone on(#hal.device.affinity<@__device_0>) %11 : tensor<10xf32> in !stream.resource<*>{%10} -> tensor<1x10xf32> in !stream.resource<*>{%12}
    %14 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<1x10xf32> : index
    %15 = stream.tensor.dispatch on(#hal.device.affinity<@__device_0>) @predict_dispatch_2::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store(%13) : (tensor<1x10xf32> in !stream.resource<*>{%12}) -> tensor<1x10xf32> in !stream.resource<*>{%14}
    %16 = stream.async.cast on(#hal.device.affinity<@__device_0>) %15 : !stream.resource<*>{%14} -> !stream.resource<external>{%14}
    %17 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %16 : tensor<1x10xf32> in !stream.resource<external>{%14} -> !hal.buffer_view
    util.return %17 : !hal.buffer_view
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
