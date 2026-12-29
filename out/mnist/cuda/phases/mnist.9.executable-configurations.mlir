#composite_of_407040b = #util.composite<407040xi8, [
    dense_resource<__elided__> : tensor<128x10xf32>,
    dense_resource<__elided__> : tensor<128xf32>,
    dense_resource<__elided__> : tensor<784x128xf32>,
]>
#executable_target_cuda_nvptx_fb = #hal.executable.target<"cuda", "cuda-nvptx-fb", {iree_codegen.target_info = #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <compute = fp64|fp32|fp16|int64|int32|int16|int8, storage = b64|b32|b16|b8, subgroup = shuffle|arithmetic, dot = dp4xi8toi32, mma = [<NV_MMA_SYNC_F32_16x8x16_F16>, <NV_MMA_SYNC_F16_16x8x16_F16>, <NV_MMA_SYNC_F32_16x8x16_BF16>, <NV_MMA_SYNC_F32_16x8x32_F8E4M3FN>, <NV_MMA_SYNC_F32_16x8x32_F8E5M2>, <NV_WMMA_F32_16x16x16_F16>, <NV_WMMA_F16_16x16x16_F16>], subgroup_size_choices = [32], max_workgroup_sizes = [1024, 1024, 64], max_thread_count_per_workgroup = 1024, max_workgroup_memory_bytes = 101376, max_workgroup_counts = [2147483647, 65535, 65535]>>}>
#map = affine_map<(d0, d1) -> (d1)>
#map1 = affine_map<(d0, d1) -> (d1, d0)>
#map2 = affine_map<(d0, d1) -> (d0)>
#map3 = affine_map<(d0) -> (d0)>
#map4 = affine_map<(d0, d1) -> (d0, d1)>
#pipeline_layout = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, ReadOnly>, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#pipeline_layout1 = #hal.pipeline.layout<bindings = [#hal.pipeline.binding<storage_buffer, "ReadOnly|Indirect">, #hal.pipeline.binding<storage_buffer, Indirect>], flags = Indirect>
#translation = #iree_codegen.translation_info<pipeline = #iree_gpu.pipeline<TileAndFuse> workgroup_size = [32, 1, 1] subgroup_size = 32>
#device_target_cuda = #hal.device.target<"cuda", [#executable_target_cuda_nvptx_fb]> : !hal.device
module attributes {stream.affinity.default = #hal.device.affinity<@__device_0>} {
  util.global private @__device_0 = #device_target_cuda
  util.global private @__constant_tensor_128x10xf32 : !stream.resource<constant>
  util.initializer {
    %c0 = arith.constant 0 : index
    %c0_i64 = arith.constant 0 : i64
    %0 = stream.timepoint.immediate => !stream.timepoint
    %buffer_cst = util.buffer.constant <alignment = 64> : !util.buffer = #composite_of_407040b
    %c407040 = arith.constant 407040 : index
    %did_map, %result = stream.resource.try_map on(#hal.device.affinity<@__device_0>) %buffer_cst[%c0] : !util.buffer -> i1, !stream.resource<constant>{%c407040}
    cf.cond_br %did_map, ^bb2(%0, %result : !stream.timepoint, !stream.resource<constant>), ^bb1
  ^bb1:  // pred: ^bb0
    %1 = stream.resource.alloc uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<constant>{%c407040}
    %file = stream.file.constant on(#hal.device.affinity<@__device_0>) %buffer_cst[%c0 for %c407040] : !util.buffer{%c407040} -> !stream.file
    %2 = stream.file.read on(#hal.device.affinity<@__device_0>) await(%0) => %file[%c0_i64], %1[%c0], %c407040 : !stream.file -> !stream.resource<constant>{%c407040} => !stream.timepoint
    cf.br ^bb2(%2, %1 : !stream.timepoint, !stream.resource<constant>)
  ^bb2(%3: !stream.timepoint, %4: !stream.resource<constant>):  // 2 preds: ^bb0, ^bb1
    %5 = stream.timepoint.await sync %3 => %4 : !stream.resource<constant>{%c407040}
    util.global.store %5, @__constant_tensor_128x10xf32 : !stream.resource<constant>
    util.return
  }
  hal.executable private @predict_dispatch_0 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_0_vecmat_128x784_f32 ordinal(0) layout(#pipeline_layout) count(%arg0: !hal.device) -> (index, index, index) {
        %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
        hal.return %x, %y, %z : index, index, index
      }
      builtin.module {
        func.func @predict_dispatch_0_vecmat_128x784_f32() attributes {translation_info = #translation} {
          %cst = arith.constant 0.000000e+00 : f32
          %c0 = arith.constant 0 : index
          %c5632 = arith.constant 5632 : index
          %c5120 = arith.constant 5120 : index
          %0 = hal.interface.binding.subspan layout(#pipeline_layout) binding(0) alignment(64) offset(%c0) flags("ReadOnly|Indirect") : memref<784xf32, #hal.descriptor_type<storage_buffer>>
          %1 = hal.interface.binding.subspan layout(#pipeline_layout) binding(1) alignment(64) offset(%c5632) flags(ReadOnly) : memref<784x128xf32, strided<[128, 1], offset: ?>, #hal.descriptor_type<storage_buffer>>
          %2 = hal.interface.binding.subspan layout(#pipeline_layout) binding(1) alignment(64) offset(%c5120) flags(ReadOnly) : memref<128xf32, strided<[1], offset: ?>, #hal.descriptor_type<storage_buffer>>
          %3 = hal.interface.binding.subspan layout(#pipeline_layout) binding(2) alignment(64) offset(%c0) flags(Indirect) : memref<128xf32, #hal.descriptor_type<storage_buffer>>
          %4 = iree_codegen.load_from_buffer %0 : memref<784xf32, #hal.descriptor_type<storage_buffer>> -> tensor<784xf32>
          %5 = iree_codegen.load_from_buffer %1 : memref<784x128xf32, strided<[128, 1], offset: ?>, #hal.descriptor_type<storage_buffer>> -> tensor<784x128xf32>
          %6 = iree_codegen.load_from_buffer %2 : memref<128xf32, strided<[1], offset: ?>, #hal.descriptor_type<storage_buffer>> -> tensor<128xf32>
          %7 = tensor.empty() : tensor<128xf32>
          %8 = linalg.fill ins(%cst : f32) outs(%7 : tensor<128xf32>) -> tensor<128xf32>
          %9 = linalg.generic {indexing_maps = [#map, #map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%4, %5 : tensor<784xf32>, tensor<784x128xf32>) outs(%8 : tensor<128xf32>) attrs =  {linalg.memoized_indexing_maps = [#map, #map1, #map2], lowering_config = #iree_gpu.lowering_config<{reduction = [0, 4], thread = [1, 0], workgroup = [32, 0]}>} {
          ^bb0(%in: f32, %in_0: f32, %out: f32):
            %11 = arith.mulf %in, %in_0 : f32
            %12 = arith.addf %out, %11 : f32
            linalg.yield %12 : f32
          } -> tensor<128xf32>
          %10 = linalg.generic {indexing_maps = [#map3, #map3, #map3], iterator_types = ["parallel"]} ins(%9, %6 : tensor<128xf32>, tensor<128xf32>) outs(%7 : tensor<128xf32>) {
          ^bb0(%in: f32, %in_0: f32, %out: f32):
            %11 = arith.addf %in, %in_0 : f32
            %12 = arith.maximumf %11, %cst : f32
            linalg.yield %12 : f32
          } -> tensor<128xf32>
          iree_codegen.store_to_buffer %10, %3 : tensor<128xf32> into memref<128xf32, #hal.descriptor_type<storage_buffer>>
          return
        }
        iree_codegen.dispatch_config @predict_dispatch_0_vecmat_128x784_f32 {
        ^bb0(%arg0: !hal.device):
          %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
          iree_codegen.yield %x, %y, %z : index, index, index
        }
      }
    }
  }
  hal.executable private @predict_dispatch_1 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_1_vecmat_10x128_f32 ordinal(0) layout(#pipeline_layout) count(%arg0: !hal.device) -> (index, index, index) {
        %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
        hal.return %x, %y, %z : index, index, index
      }
      builtin.module {
        func.func @predict_dispatch_1_vecmat_10x128_f32() attributes {translation_info = #translation} {
          %cst = arith.constant 0.000000e+00 : f32
          %cst_0 = arith.constant dense<[-0.11818973, 0.115988247, 0.0210834835, -0.0308276638, 0.0101165017, 0.119799189, 0.00523598073, 0.117924452, -0.217200637, -0.0239296928]> : tensor<10xf32>
          %c0 = arith.constant 0 : index
          %c512 = arith.constant 512 : index
          %0 = hal.interface.binding.subspan layout(#pipeline_layout) binding(0) alignment(64) offset(%c0) flags("ReadOnly|Indirect") : memref<128xf32, #hal.descriptor_type<storage_buffer>>
          %1 = hal.interface.binding.subspan layout(#pipeline_layout) binding(1) alignment(64) offset(%c0) flags(ReadOnly) : memref<128x10xf32, #hal.descriptor_type<storage_buffer>>
          %2 = hal.interface.binding.subspan layout(#pipeline_layout) binding(2) alignment(64) offset(%c512) flags(Indirect) : memref<10xf32, strided<[1], offset: ?>, #hal.descriptor_type<storage_buffer>>
          %3 = iree_codegen.load_from_buffer %0 : memref<128xf32, #hal.descriptor_type<storage_buffer>> -> tensor<128xf32>
          %4 = iree_codegen.load_from_buffer %1 : memref<128x10xf32, #hal.descriptor_type<storage_buffer>> -> tensor<128x10xf32>
          %5 = tensor.empty() : tensor<10xf32>
          %6 = linalg.fill ins(%cst : f32) outs(%5 : tensor<10xf32>) -> tensor<10xf32>
          %7 = linalg.generic {indexing_maps = [#map, #map1, #map2], iterator_types = ["parallel", "reduction"]} ins(%3, %4 : tensor<128xf32>, tensor<128x10xf32>) outs(%6 : tensor<10xf32>) attrs =  {linalg.memoized_indexing_maps = [#map, #map1, #map2], lowering_config = #iree_gpu.lowering_config<{reduction = [0, 4], thread = [1, 0], workgroup = [32, 0]}>} {
          ^bb0(%in: f32, %in_1: f32, %out: f32):
            %9 = arith.mulf %in, %in_1 : f32
            %10 = arith.addf %out, %9 : f32
            linalg.yield %10 : f32
          } -> tensor<10xf32>
          %8 = linalg.generic {indexing_maps = [#map3, #map3, #map3], iterator_types = ["parallel"]} ins(%7, %cst_0 : tensor<10xf32>, tensor<10xf32>) outs(%5 : tensor<10xf32>) {
          ^bb0(%in: f32, %in_1: f32, %out: f32):
            %9 = arith.addf %in, %in_1 : f32
            linalg.yield %9 : f32
          } -> tensor<10xf32>
          iree_codegen.store_to_buffer %8, %2 : tensor<10xf32> into memref<10xf32, strided<[1], offset: ?>, #hal.descriptor_type<storage_buffer>>
          return
        }
        iree_codegen.dispatch_config @predict_dispatch_1_vecmat_10x128_f32 {
        ^bb0(%arg0: !hal.device):
          %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
          iree_codegen.yield %x, %y, %z : index, index, index
        }
      }
    }
  }
  hal.executable private @predict_dispatch_2 {
    hal.executable.variant public @cuda_nvptx_fb target(#executable_target_cuda_nvptx_fb) {
      hal.executable.export public @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store ordinal(0) layout(#pipeline_layout1) count(%arg0: !hal.device) -> (index, index, index) {
        %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
        hal.return %x, %y, %z : index, index, index
      }
      builtin.module {
        func.func @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store() attributes {translation_info = #translation} {
          %cst = arith.constant 0.000000e+00 : f32
          %cst_0 = arith.constant -3.40282347E+38 : f32
          %c512 = arith.constant 512 : index
          %c0 = arith.constant 0 : index
          %0 = hal.interface.binding.subspan layout(#pipeline_layout1) binding(0) alignment(64) offset(%c512) flags("ReadOnly|Indirect") : memref<1x10xf32, strided<[10, 1], offset: ?>, #hal.descriptor_type<storage_buffer>>
          %1 = hal.interface.binding.subspan layout(#pipeline_layout1) binding(1) alignment(64) offset(%c0) flags(Indirect) : memref<1x10xf32, #hal.descriptor_type<storage_buffer>>
          %2 = iree_codegen.load_from_buffer %0 : memref<1x10xf32, strided<[10, 1], offset: ?>, #hal.descriptor_type<storage_buffer>> -> tensor<1x10xf32>
          %3 = tensor.empty() : tensor<1x10xf32>
          %4 = tensor.empty() : tensor<1xf32>
          %5 = linalg.fill ins(%cst_0 : f32) outs(%4 : tensor<1xf32>) -> tensor<1xf32>
          %6 = linalg.generic {indexing_maps = [#map4, #map2], iterator_types = ["parallel", "reduction"]} ins(%2 : tensor<1x10xf32>) outs(%5 : tensor<1xf32>) {
          ^bb0(%in: f32, %out: f32):
            %10 = arith.maxnumf %in, %out : f32
            linalg.yield %10 : f32
          } -> tensor<1xf32>
          %7 = linalg.fill ins(%cst : f32) outs(%4 : tensor<1xf32>) -> tensor<1xf32>
          %8 = linalg.generic {indexing_maps = [#map4, #map2, #map2], iterator_types = ["parallel", "reduction"]} ins(%2, %6 : tensor<1x10xf32>, tensor<1xf32>) outs(%7 : tensor<1xf32>) attrs =  {lowering_config = #iree_gpu.lowering_config<{reduction = [0, 2], thread = [1, 0], workgroup = [32, 0]}>} {
          ^bb0(%in: f32, %in_1: f32, %out: f32):
            %10 = arith.subf %in, %in_1 : f32
            %11 = math.exp %10 : f32
            %12 = arith.addf %11, %out : f32
            linalg.yield %12 : f32
          } -> tensor<1xf32>
          %9 = linalg.generic {indexing_maps = [#map4, #map2, #map2, #map4], iterator_types = ["parallel", "parallel"]} ins(%2, %6, %8 : tensor<1x10xf32>, tensor<1xf32>, tensor<1xf32>) outs(%3 : tensor<1x10xf32>) {
          ^bb0(%in: f32, %in_1: f32, %in_2: f32, %out: f32):
            %10 = arith.subf %in, %in_1 : f32
            %11 = math.exp %10 : f32
            %12 = arith.divf %11, %in_2 : f32
            linalg.yield %12 : f32
          } -> tensor<1x10xf32>
          iree_codegen.store_to_buffer %9, %1 : tensor<1x10xf32> into memref<1x10xf32, #hal.descriptor_type<storage_buffer>>
          return
        }
        iree_codegen.dispatch_config @predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store {
        ^bb0(%arg0: !hal.device):
          %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
          iree_codegen.yield %x, %y, %z : index, index, index
        }
      }
    }
  }
  util.func public @predict(%arg0: !hal.buffer_view) -> !hal.buffer_view attributes {iree.abi.stub, iree.reflection = {abi = "sip", abiv = 1 : i32, iree.abi.declaration = "sync func @predict(%input0: tensor<1x28x28x1xf32>) -> (%output0: tensor<1x10xf32>)", sip = "I8!S5!k0_0R3!_0"}} {
    %c407040 = arith.constant 407040 : index
    %c576 = arith.constant 576 : index
    %c1 = arith.constant 1 : index
    %c28 = arith.constant 28 : index
    %c3136 = arith.constant 3136 : index
    %c0 = arith.constant 0 : index
    %c40 = arith.constant 40 : index
    %__constant_tensor_128x10xf32 = util.global.load immutable @__constant_tensor_128x10xf32 : !stream.resource<constant>
    %element_type_f32 = hal.element_type<f32> : i32
    %dense_row_major = hal.encoding_type<dense_row_major> : i32
    hal.buffer_view.assert<%arg0 : !hal.buffer_view> message("input0") shape([%c1, %c28, %c28, %c1]) type(%element_type_f32) encoding(%dense_row_major)
    %0 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x28x28x1xf32> in !stream.resource<external>{%c3136}
    %result, %result_timepoint = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<external>{%c40} => !stream.timepoint
    %result_0, %result_timepoint_1 = stream.resource.alloca uninitialized on(#hal.device.affinity<@__device_0>) : !stream.resource<transient>{%c576} => !stream.timepoint
    %1 = stream.timepoint.join max(%result_timepoint, %result_timepoint_1) => !stream.timepoint
    %2 = stream.cmd.execute on(#hal.device.affinity<@__device_0>) await(%1) => with(%0 as %arg1: !stream.resource<external>{%c3136}, %__constant_tensor_128x10xf32 as %arg2: !stream.resource<constant>{%c407040}, %result as %arg3: !stream.resource<external>{%c40}, %result_0 as %arg4: !stream.resource<transient>{%c576}) {
      stream.cmd.dispatch @predict_dispatch_0::@cuda_nvptx_fb::@predict_dispatch_0_vecmat_128x784_f32 {
        ro %arg1[%c0 for %c3136] : !stream.resource<external>{%c3136},
        ro %arg2[%c0 for %c407040] : !stream.resource<constant>{%c407040},
        wo %arg4[%c0 for %c576] : !stream.resource<transient>{%c576}
      }
      stream.cmd.dispatch @predict_dispatch_1::@cuda_nvptx_fb::@predict_dispatch_1_vecmat_10x128_f32 {
        ro %arg4[%c0 for %c576] : !stream.resource<transient>{%c576},
        ro %arg2[%c0 for %c407040] : !stream.resource<constant>{%c407040},
        wo %arg4[%c0 for %c576] : !stream.resource<transient>{%c576}
      }
      stream.cmd.dispatch @predict_dispatch_2::@cuda_nvptx_fb::@predict_dispatch_2_softmax_1x10xf32_dispatch_tensor_store {
        ro %arg4[%c0 for %c576] : !stream.resource<transient>{%c576},
        wo %arg3[%c0 for %c40] : !stream.resource<external>{%c40}
      }
    } => !stream.timepoint
    %3 = stream.resource.dealloca on(#hal.device.affinity<@__device_0>) await(%2) => %result_0 : !stream.resource<transient>{%c576} => !stream.timepoint
    %4 = stream.timepoint.await %3 => %result : !stream.resource<external>{%c40}
    %5 = stream.tensor.export on(#hal.device.affinity<@__device_0>) %4 : tensor<1x10xf32> in !stream.resource<external>{%c40} -> !hal.buffer_view
    util.return %5 : !hal.buffer_view
  }
}
