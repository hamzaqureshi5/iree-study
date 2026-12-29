# Stream passes: the complete checklist

Every pass in IREE's stream pipeline (phase 7) is in one of these groups, so nothing is missing. The list comes from `compiler/src/iree/compiler/Dialect/Stream/Transforms/Passes.cpp`, at commit `28336c8bc0`.

| Group | Passes | When to study it |
| --- | --- | --- |
| A. Core | 7 | First. They shape every program. |
| B. Memory and speed | 8 | Next. They matter most in big models. |
| C. Kernel arguments | 4 | When you study codegen |
| D. Special cases | 14 | Only when your model needs them |
| E. Skip | the rest | Cleanup and checks |

The numbers in the "See it in" column are the files in `out/<model>/cuda/passes/7-stream/`.

## A. Core: learn these seven

| Order | Pass | Question it answers | See it in |
| --- | --- | --- | --- |
| 1 | `ConvertToStream` | Which memory does the program use? | `small` 01 |
| 2 | `EncodeHostTensors` | How many bytes is each one? | `small` 05 |
| 3 | `RefineUsage` | What is each one for? | `small` 06 |
| 4 | `ScheduleExecution` | Which work is sent to the device together? | `small` 07 |
| 5 | `ScheduleConcurrency` | Which kernels in that batch can run at the same time? | `branch` 09 |
| 6 | `PropagateTimepoints` | What must wait for what? | `small` 08 |
| 7 | `ScheduleAllocation` | Where does each result live in memory? | `small` 10 |

`ScheduleConcurrency` changes nothing in `small`, `parallel` and `mnist`, because each of their kernels needs the one before it. In `branch`, two matmuls are independent:

```mlir
stream.async.concurrent {
  stream.async.dispatch ... // l = a x b
  stream.async.dispatch ... // r = b x a
}
```

## B. Memory and speed: important in big models

| Order | Pass | What it does | See it in |
| --- | --- | --- | --- |
| 1 | `MaterializeCopyOnWrite` | Adds a copy before an in-place write, if the old data may still be needed | not triggered |
| 2 | `ElideAsyncCopies` | Removes copies that aren't needed | `mnist` 21 |
| 3 | `EmplaceAllocations` | A kernel writes directly into the larger buffer its result belongs to | not triggered |
| 4 | `PackConstants` | Puts all weights into one buffer | `mnist` 35 |
| 5 | `LayoutSlices` | Gives each temporary result a byte offset in a shared buffer | `mnist` 37 |
| 6 | `ReuseAllocations` | Reuses memory that was just freed | not triggered |
| 7 | `ElideTimepoints` | Removes waits for work that is already finished | `mnist` 55 |
| 8 | `FuseDispatchBindings` | Kernel inputs in the same buffer share one binding | `mnist` 63 |

## C. Kernel arguments: prepare for codegen

| Order | Pass | What it does |
| --- | --- | --- |
| 1 | `AnnotateDispatchArguments` | Adds known alignment and values to the kernel arguments |
| 2 | `AnnotateDispatchAssumptions` | Adds the range of each number inside the kernel |
| 3 | `PackDispatchOperands` | Converts the numbers passed to a kernel to `i32` |
| 4 | `FoldUniformOperands` | A number that is always the same becomes a constant in the kernel |

## D. Special cases

| When you have | Passes |
| --- | --- |
| **Several devices** | `CloneToConsumers`, `PlaceTransferExecutions` |
| **Data tiling** (tensors stored in a hardware-friendly layout) | `SpecializeEncodings`, `EncodeDeviceTensors`, `MaterializeEncodings`, `UnifyEncodingForGlobals` (off by default) |
| **Weights in a separate, pre-encoded file** | `SplitParameterEncoder` (off by default) |
| **Fills the device can't do directly**, such as 64-bit values | `MaterializeBuiltins` |
| **Weights loaded at startup** | `SyncInitializers` (waits for loading), `PropagateSubranges` (tracks each weight's place in the shared buffer) |
| **Memory that isn't freed yet** | `AutomaticReferenceCounting` |
| **Temporary memory supplied by the caller** | `EmplaceTransients`, `MaterializeTransientSizeQueries`, `AnnotateConstantTransientSize` |

## E. Skip these

- **Cleanup:** `Canonicalizer`, `CSE`, `Inliner`, `OptimizeIntArithmetic`, `SimplifyGlobalAccesses`, `ApplyPatterns`, `FoldGlobals`, `FuseGlobals`, `IPO`, `CombineInitializers`, `FixedPointIterator`, `SymbolDCE`
- **Control flow:** `SCFToControlFlow` turns `scf.if` into branches
- **Checks**, which only report errors: every pass whose name starts with `Verify`
- **Debugging**, off by default: `AnnotateAffinities`, `DumpStatistics`
- **Disabled in the source:** `SpecializeDispatches`

## Small and big models

The pipeline is the same for every model. What changes is how many passes have something to do:

| Model | What it adds |
| --- | --- |
| `small`, one kernel | Group A, without concurrency |
| `mnist`, three kernels and large weights | Copies, constants, shared temporary memory |
| `branch`, independent kernels | Concurrency |
