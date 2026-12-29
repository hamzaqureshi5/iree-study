# IREE flow passes: what each one changes and why

This is the pass reference for [flow.md](flow.md). It covers phase 5 (dispatch creation) and phase 6 (flow), in the order the passes run.

- **Only the changed part of the IR is shown**, and it is shortened for reading. `...` marks removed text.
- **Every change was produced by IREE** at commit `28336c8bc0`, either from `models/small.mlir` or by running the one pass on a tiny input.
- `dispatch.tensor` is short for `iree_tensor_ext.dispatch.tensor`.

## The seven passes to learn first

These make the main changes. The rest prepare the IR for them, or clean up afterwards.

| Order | Pass | Main change |
| --- | --- | --- |
| 1 | `ElementwiseOpFusion` | Merges elementwise operations |
| 2 | `FormDispatchRegions` | Creates `flow.dispatch.region` |
| 3 | `CloneProducersIntoDispatchRegions` | Copies cheap inputs into the region |
| 4 | `ConvertDispatchRegionsToWorkgroups` | Creates `flow.dispatch.workgroups` |
| 5 | `MaterializeDefaultWorkgroupCountRegion` | Adds `count()` |
| 6 | `OutlineDispatchRegions` | Creates `flow.executable` and `flow.dispatch` |
| 7 | `DeduplicateExecutables` | Merges identical kernels |

---

# Phase 5: dispatch creation

## Step A: prepare the operations for fusion

### TensorPadToTensorInsertSlice

**Why:** padding is not handled as an operation of its own here, so it is rewritten as two simple ones: fill, then insert.

```mlir
// before
%p = tensor.pad %a low[1, 1] high[1, 1] { yield 0.0 } : tensor<4x4xf32> to tensor<6x6xf32>
// after
%1 = linalg.fill ins(0.0) outs(%empty) -> tensor<6x6xf32>
%p = tensor.insert_slice %a into %1[1, 1] [4, 4] [1, 1] : tensor<4x4xf32> into tensor<6x6xf32>
```

### FusionPreprocessing

**Why:** makes loop orders regular so that operations line up for fusion. Here the input is now read in its natural order.

```mlir
// before: input map (d0, d1) -> (d1, d0), output map (d0, d1) -> (d0, d1)
// after:  input map (d0, d1) -> (d0, d1), output map (d0, d1) -> (d1, d0)
```

### ElementwiseOpFusion ⭐

**Why:** two loops over the same elements become one, so no intermediate tensor is needed.

```mlir
// before
%5 = linalg.generic ins(%mul, %bias)  { arith.addf }
%6 = linalg.generic ins(%5, %zeros)   { arith.maximumf }
// after
%6 = linalg.generic ins(%mul) {
  %9  = arith.addf %in, 0.5
  %10 = arith.maximumf %9, 0.0
}
```

It runs again after the reshape passes, and once more inside the dispatch regions.

### FoldReshapesIntoTensorBarriers

**Why:** `compute_barrier` ops mark where the computation starts and ends. Reshapes at the edge are moved outside so they stay out of the way of fusion.

```mlir
// before
%s = compute_barrier.start %a : tensor<8xf32>
%x = tensor.expand_shape %s : tensor<8xf32> into tensor<2x4xf32>
// after
%x = tensor.expand_shape %a : tensor<8xf32> into tensor<2x4xf32>
%s = compute_barrier.start %x : tensor<2x4xf32>
```

### BubbleUpExpandShapes

**Why:** a reshape between two operations blocks fusion. This pass moves expands up and collapses down until the operations are directly connected.

```mlir
// before: matmul -> collapse_shape -> generic
%c = tensor.collapse_shape %matmul : tensor<1x2xf32> into tensor<2xf32>
%6 = linalg.generic ins(%c : tensor<2xf32>)
// after: matmul -> generic -> collapse_shape
%6 = linalg.generic ins(%matmul : tensor<1x2xf32>)
%c = tensor.collapse_shape %6 : tensor<1x2xf32> into tensor<2xf32>
```

### SinkReshapes

**Why:** same goal, in the other direction. A reshape after a compute operation moves below its consumer.

```mlir
// before: matmul -> expand_shape -> generic
%x = tensor.expand_shape %matmul : tensor<8x32xf32> into tensor<2x4x32xf32>
%1 = linalg.generic ins(%x : tensor<2x4x32xf32>)
// after: matmul -> generic -> expand_shape
%1 = linalg.generic ins(%matmul : tensor<8x32xf32>)
%x = tensor.expand_shape %1 : tensor<8x32xf32> into tensor<2x4x32xf32>
```

### FuseMultiUseElementwiseProducer

**Why:** normal fusion skips a producer that has several users. This one fuses it anyway and returns both results.

```mlir
// before
%0 = linalg.generic ins(%a) { math.exp }      // %0 is also returned
%1 = linalg.generic ins(%0) { math.absf }
// after
%1:2 = linalg.generic ins(%a) {
  %2 = math.exp %in
  %3 = math.absf %2
  linalg.yield %2, %3
}
```

### TransposeGenericOps

**Why:** moves reduction loops to the innermost position, which helps region formation.

```mlir
// before
iterator_types = ["reduction", "parallel"]
// after
iterator_types = ["parallel", "reduction"]     // the indexing maps are swapped to match
```

### HoistIntoGlobals

**Why:** work that uses only constants doesn't need to run on every call. It moves to an initializer that runs once, when the module is loaded.

```mlir
// before, inside the function
%w = math.exp %constant
// after
util.global private @__hoisted_tensor_4xf32
util.initializer { ... math.exp ... util.global.store %0, @__hoisted_tensor_4xf32 }
// inside the function
%w = util.global.load immutable @__hoisted_tensor_4xf32
```

## Step B: form the dispatches

### FormScalarDispatches

**Why:** single-value (0-D) computations can run on the device too. They need exactly one workgroup, so the count is known immediately.

```mlir
%1 = flow.dispatch.region -> (tensor<f32>) {
  linalg.generic ... iterator_types = []
} count() -> (index, index, index) {
  flow.return %c1, %c1, %c1
}
```

**Flow ops:** `flow.dispatch.region`, `flow.return`

### FormDispatchRegions ⭐

**Why:** this is the main decision in flow. It picks a root operation, such as a matmul, and groups the operations that can run in the same kernel with it.

```mlir
// before
%4 = linalg.matmul ins(%1, %weights) outs(%3)
%5 = linalg.generic ins(%4) { addf, maximumf }
// after
%4 = flow.dispatch.region -> (tensor<1x2xf32>) {
  %7 = linalg.matmul ins(%1, %weights) outs(%3)
  %8 = linalg.generic ins(%7) { addf, maximumf }
  flow.return %8 : tensor<1x2xf32>
}
```

**Flow ops:** `flow.dispatch.region`, `flow.return`

### CloneProducersIntoDispatchRegions ⭐

**Why:** the region will soon be cut off from outside values. Copying cheap values in avoids passing them as kernel inputs.

```mlir
// before: constants, tensor.empty and linalg.fill are outside the region
// after
%2 = flow.dispatch.region -> (tensor<1x2xf32>) {
  %5 = tensor.empty()
  %cst = arith.constant 0.0
  %6 = linalg.fill ins(%cst) outs(%5)
  %weights = arith.constant dense<...>
  %7 = linalg.matmul ins(%1, %weights) outs(%6)
  ...
}
```

### CollapseDimensions

**Why:** loops that always move together become one loop. Simpler loops are easier to tile and vectorize.

```mlir
// before
flow.dispatch.region { linalg.generic ... : tensor<2x4x8xf32> }    // 3 loops
// after
%c = tensor.collapse_shape %a : tensor<2x4x8xf32> into tensor<64xf32>
flow.dispatch.region { linalg.generic ins(%c) : tensor<64xf32> }   // 1 loop
%r = tensor.expand_shape ... : tensor<64xf32> into tensor<2x4x8xf32>
```

### HoistUniformScalarCompute

**Why:** size calculations are the same for every workgroup, so the host does them once. It also makes more kernels identical, which helps deduplication.

```mlir
// before
flow.dispatch.region { %mul = arith.muli %m, %c3 ; tensor.empty(%mul, %n) }
// after
%mul = arith.muli %m, %c3
flow.dispatch.region { tensor.empty(%mul, %n) }
```

### RemoveTensorBarriers

**Why:** the `compute_barrier` markers were only needed while reshapes were moving.

```mlir
// before
%1 = compute_barrier.start %0
flow.dispatch.region { linalg.matmul ins(%1, ...) }
// after
flow.dispatch.region { linalg.matmul ins(%0, ...) }
```

## Step C: turn regions into isolated kernels

### ConvertDispatchRegionsToWorkgroups ⭐

**Why:** a kernel is compiled separately, so everything it reads or writes must be an explicit argument.

```mlir
// before
%1 = flow.dispatch.region -> (tensor<1x2xf32>) {
  linalg.matmul ins(%0, ...)                     // uses %0 directly
  flow.return %6
}
// after
%1 = flow.dispatch.workgroups(%0) : (tensor<1x4xf32>) -> tensor<1x2xf32> =
    (%arg1: readonly 1x4, %arg2: writeonly 1x2) {
  %3 = dispatch.tensor.load %arg1
  linalg.matmul ins(%3, ...)
  dispatch.tensor.store %7, %arg2
  flow.return
}
```

**Flow ops:** `flow.dispatch.workgroups`, `flow.return`

### ConvertTensorToFlow

**Why:** tensor operations left outside the dispatches still need to run. Slices, updates and reshapes become flow ops that later turn into plain copies, or into nothing at all.

```mlir
// before
tensor.extract_slice %a[2, 0] [2, 4] [1, 1]
tensor.insert_slice %b into %a[4, 0] [2, 4] [1, 1]
tensor.collapse_shape %a : tensor<8x4xf32> into tensor<32xf32>
// after
flow.tensor.slice %a[%c2, %c0 for %c2, %c4] : tensor<8x4xf32> -> tensor<2x4xf32>
flow.tensor.update %b, %a[%c4, %c0] : tensor<2x4xf32> -> %a as tensor<8x4xf32>
flow.tensor.reshape %a : tensor<8x4xf32> -> tensor<32xf32>
```

**Flow ops:** `flow.tensor.slice`, `flow.tensor.update`, `flow.tensor.reshape`

### MaterializeDefaultWorkgroupCountRegion ⭐

**Why:** the host must know how many workgroups to launch. The tile size isn't known yet, so a placeholder is added for codegen to fill in.

```mlir
// after
} count() -> (index, index, index) {
  %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
  flow.return %x, %y, %z
}
```

**Flow ops:** `flow.return`

### BitcastUnsupportedElementTypes

**Why:** types such as 4-bit floats can't be passed to a kernel directly. The same bits are passed as `i8` and converted back inside.

```mlir
// before
flow.dispatch.workgroups(%a) : (tensor<1024xf4E2M1FN>)
// after
%0 = flow.tensor.bitcast %a : tensor<1024xf4E2M1FN> -> tensor<512xi8>
flow.dispatch.workgroups(%0) : (tensor<512xi8>)
```

**Flow ops:** `flow.tensor.bitcast`

---

# Phase 6: flow

## Step D: check and complete the dispatches

### InitializeEmptyTensors

**Why:** any `tensor.empty` left outside a dispatch becomes a flow op, so later phases know how to handle it.

```mlir
// before
%e = tensor.empty() : tensor<4xf32>
// after
%e = flow.tensor.empty : tensor<4xf32>
```

**Flow ops:** `flow.tensor.empty`

### CaptureDynamicDims

**Why:** with dynamic shapes (`?`), the kernel must receive the real size as an argument.

```mlir
// before
flow.dispatch.workgroups[%d](%a) = (%in, %out) { ... }
// after
flow.dispatch.workgroups[%d](%a, %d) = (%in, %size: index, %out) {
  flow.dispatch.tie_shape %in  : readonly ?x4 {%size}
  flow.dispatch.tie_shape %out : writeonly ?x4 {%size}
}
```

**Flow ops:** `flow.dispatch.tie_shape`

## Step E: separate host code and device code

### OutlineDispatchRegions ⭐

**Why:** each kernel can now be compiled on its own, for each target. The host keeps only the launch.

```mlir
// before, inside @main
%1 = flow.dispatch.workgroups(%0) ... { kernel code } count() { ... }
// after
flow.executable private @main_dispatch_0 {
  flow.executable.export public @main_dispatch_0 workgroups() { ... }
  builtin.module { func.func @main_dispatch_0(...) { kernel code } }
}
// inside @main
%1 = flow.dispatch @main_dispatch_0::@main_dispatch_0(%0)
```

**Flow ops:** `flow.executable`, `flow.executable.export`, `flow.dispatch`

`OutlineDispatchExterns` runs just before it and does the same for kernels you wrote yourself (`hal.dispatch.extern`).

### AnnotateDispatches

**Why:** a name that says what the kernel does makes logs and profiles readable.

```mlir
// before
flow.dispatch @main_dispatch_0::@main_dispatch_0(%0)
// after
flow.dispatch @main_dispatch_0::@main_dispatch_0_matmul_1x2x4_f32(%0)
```

### DeduplicateExecutables ⭐

**Why:** repeated layers often give identical kernels. Keeping one copy reduces compile time and file size.

```mlir
// before: @ex0 and @ex1 contain the same code
%0 = flow.dispatch @ex0::@relu(%a)
%1 = flow.dispatch @ex1::@relu(%0)
// after: @ex1 is deleted
%0 = flow.dispatch @ex0::@relu(%a)
%1 = flow.dispatch @ex0::@relu(%0)
```

## Step F: debug support and cleanup

### InjectTensorTracing

**Why:** debugging. Operations marked with `iree.tensor.trace` print their inputs and outputs at run time. It also runs at the start of phase 5.

```mlir
flow.tensor.trace "my_abs inputs" = [%a : tensor<4xf32>]
%0 = math.absf %a
flow.tensor.trace "my_abs outputs" = [%0 : tensor<4xf32>]
```

**Flow ops:** `flow.tensor.trace`

To trace every dispatch without marking anything, compile with `--iree-flow-trace-dispatch-tensors`.

### CleanupTensorShapes

**Why:** removes shape hints that are no longer needed. The sizes are already written on the dispatch.

```mlir
// before
%t = flow.tensor.tie_shape %a : tensor<?x4xf32>{%d}
%0 = flow.dispatch @ex::@e(%t) : (tensor<?x4xf32>{%d}) -> ...
// after
%0 = flow.dispatch @ex::@e(%a) : (tensor<?x4xf32>{%d}) -> ...
```

### OutlineConstants

**Why:** constant tensors in host code, such as large weights, become globals. They are then loaded once and shared.

```mlir
// before, inside the function
%w = flow.tensor.constant dense<...> : tensor<2x4xf32>
// after
util.global private @__constant_tensor_2x4xf32 = dense<...>
// inside the function
%w = util.global.load immutable @__constant_tensor_2x4xf32
```

---

# Other passes in the log

**General cleanup**, run many times between the passes above:

| Pass | Job |
| --- | --- |
| `Canonicalize` | Simplifies IR with small rewrite rules |
| `CSE` | Removes duplicate operations, such as a second identical `tensor.empty` |
| `SimplifyGlobalAccesses`, `FoldGlobals`, `FuseGlobals` | Clean up loads and stores of globals |
| `IPO` | Simplifies arguments and results across functions |
| `ApplyPatterns`, `OptimizeIntArithmetic` | Simplify utility ops and index arithmetic |
| `FixedPointIterator` | Repeats a group of cleanup passes until nothing changes |
| `StripDebugOps` | Removes assertions from kernels |
| `SymbolDCE` | Deletes unused functions and globals |

**Device setup:** `MaterializeTargetDevices`, `ResolveDevicePromises` and `ResolveDeviceAliases` record which device to compile for. They belong to HAL, and appear here only because the compiler was started from a saved phase. `OpPipelineAdaptor` is just a wrapper that runs other passes.

**Checks**, which only report errors: `VerifyInputLegality`, `VerifyInitializationOrder`, `VerifyDevices`, `VerifyMaterializedLayoutTarget`.

**Specialized passes**, which did nothing in these models:

| Pass | Used for |
| --- | --- |
| `DecomposeAggregatedOp` | Quantize and dequantize operations |
| `SplitReduction`, `FormSplitReductionDispatches` | Splitting large reductions so they can run in parallel |
| `PropagateEncodings`, `FuseEncodingOpsIntoDispatchRegions`, `ConvertEncodingToFlow` | Data tiling: storing tensors in a layout that suits the hardware |
| `AttributeCallGraph` | Copying attributes from functions to their call sites |

**Off by default:** `FuseHorizontalContractions` merges matmuls that share an input.

---

# Flow operations you need to know

### Core: you will see these in every model

| Operation | Purpose | Created by |
| --- | --- | --- |
| `flow.dispatch.region` | Groups operations. It can use outside values. | `FormDispatchRegions` |
| `flow.dispatch.workgroups` | Isolated kernel with explicit inputs and outputs | `ConvertDispatchRegionsToWorkgroups` |
| `flow.return` | Ends a region, a workgroups body or a `count()` | The two passes above |
| `flow.executable` | Holds the kernel code | `OutlineDispatchRegions` |
| `flow.executable.export` | The kernel's entry point and workgroup count | `OutlineDispatchRegions` |
| `flow.dispatch` | Launches the kernel from host code | `OutlineDispatchRegions` |

After phase 6, `region` and `workgroups` are gone. Only `executable`, `executable.export`, `dispatch` and the tensor operations remain.

### Tensor operations: data movement between dispatches

| Operation | Purpose |
| --- | --- |
| `flow.tensor.reshape` | Same data, different shape |
| `flow.tensor.bitcast` | Same bits, different element type |
| `flow.tensor.slice` | Reads part of a tensor |
| `flow.tensor.update` | Replaces part of a tensor |
| `flow.tensor.splat` | Creates a tensor filled with one value |
| `flow.tensor.empty` | Creates a tensor with a shape but no contents |
| `flow.tensor.constant` | A constant tensor |
| `flow.tensor.clone` | Copies a whole tensor |
| `flow.tensor.transfer` | Moves a tensor to another device |

### Only in some models

| Operations | When you see them |
| --- | --- |
| `flow.dispatch.tie_shape`, `flow.tensor.tie_shape` | Dynamic shapes |
| `flow.tensor.trace` | Tensor tracing is on |
| `flow.tensor.encode` | Data tiling is on |
| `flow.parameter.load`, `flow.parameter.write` | Tensors read from or written to a parameter file |
| `flow.channel.*`, `flow.collective.*` | Programs that run across several devices |

---

# Try one pass yourself

Run from `~/iree-study`. If `out/small/cpu/` doesn't exist, run `./run.sh small cpu` first.

This takes the IR from just before `FormDispatchRegions` and runs only that pass:

```bash
~/iree-build/tools/iree-opt \
  --pass-pipeline='builtin.module(util.func(iree-dispatch-creation-form-dispatch-regions))' \
  out/small/cpu/passes/5-dispatch-creation/03-CSEPass.mlir | cut -c1-180
```

**Where the passes are listed**, under `compiler/src/iree/compiler/`:

- `DispatchCreation/Passes.cpp`: phase 5 order
- `Dialect/Flow/Transforms/Passes.cpp`: phase 6 order
- `DispatchCreation/test/` and `Dialect/Flow/Transforms/test/`: small examples for each pass
