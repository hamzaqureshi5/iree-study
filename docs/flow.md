# Understanding the IREE flow dialect // This cover phase 5 and 6 phase of iree

**Flow turns a tensor program into a graph of kernels.** Its main decision is which operations run together in one kernel, called a dispatch. It then separates the kernel code from the host code that launches it.

Flow does not choose tile sizes, allocate memory or call the device. Later compiler phases do that. // add which phases do that in which section

The examples come from small models compiled with IREE from source (commit `28336c8bc0`). IR is shortened for reading.


//need to show what is covered in phase 5 and 6 
## Key terms

| Term | Meaning |
| --- | --- |
| Tensor | An immutable value with a shape and element type, such as `tensor<1x4xf32>`. It has no memory address. |
| Kernel | A function compiled to run on the device. |
| Dispatch | One launch of a kernel. |
| Executable | The container that holds kernel code. |
| Host code | Code that runs in IREE's VM on the CPU and launches dispatches. |
| Device code | The kernel itself, run by CPU workers or a GPU. |
| Workgroup | One independent piece of a dispatch. Workgroups can run in parallel. |
| Tile | The part of the data that one workgroup computes. |
| Fusion | Putting several operations into one dispatch. |

## Where flow sits in the compiler

Kernels are formed in phase 5 and moved into their own executables in phase 6. The numbers match the files written by `--dump-compilation-phases-to`.

| Phase | What it does |
| --- | --- |
| 1–4 Input to global optimization | Converts the model to `linalg` operations on tensors and simplifies them |
| **5 Dispatch creation** | **Groups operations into dispatches** |
| **6 Flow** | **Moves each kernel into a `flow.executable`** |
| 7 Stream | Plans execution order and memory |
| 8 Executable sources | Prepares the kernels for codegen |
| 9 Executable configurations | Chooses tile sizes for each target |
| 10 Executable targets | Tiles the kernels and generates target code |
| 11 HAL | Turns the plan into device calls: command buffers, fences, launches |
| 12 VM | Produces the host program that IREE's runtime executes |

Phase 5 already uses operations from the flow dialect, so people often say "flow" for both phases.

## Worked example: three operations become one kernel

The small model (`models/small.mlir`) is one neural-network layer, `output = relu(input × weights + bias)`. It starts as separate operations:

```mlir
%mul  = linalg.matmul ins(%input, %weights) outs(%init) -> tensor<1x2xf32>
%add  = arith.addf %mul, %bias : tensor<1x2xf32>
%relu = arith.maximumf %add, %zeros : tensor<1x2xf32>
```

Most passes in phases 5 and 6 change nothing on a model this small. These are the ones that matter, in order:

1. **ElementwiseOpFusion** merges add and relu into one `linalg.generic`.
2. **FormDispatchRegions** wraps the matmul and the `linalg.generic` in a `flow.dispatch.region`. This is the grouping decision.
3. **CloneProducersIntoDispatchRegions** copies cheap inputs into the region: constants, `tensor.empty` and `linalg.fill`.
4. **ConvertDispatchRegionsToWorkgroups** isolates the region as `flow.dispatch.workgroups`, with explicit loads and stores.
5. **MaterializeDefaultWorkgroupCountRegion** adds the `count()` region.
6. **OutlineDispatchRegions** moves the kernel into a `flow.executable` and leaves a `flow.dispatch` behind.
7. **AnnotateDispatches** gives the kernel a readable name.

For every pass with its IR change and purpose, see [flow-passes.md](flow-passes.md).

The host function after phase 6 contains only the launch:

```mlir
%0 = hal.tensor.import %arg0 : !hal.buffer_view -> tensor<1x4xf32>
%1 = flow.dispatch @main_dispatch_0::@main_dispatch_0_matmul_1x2x4_f32(%0)
       : (tensor<1x4xf32>) -> tensor<1x2xf32>
%2 = hal.tensor.export %1 : tensor<1x2xf32> -> !hal.buffer_view
```

In the kernel name, `1x2x4` is the matmul's loop sizes: 1 row, 2 columns and 4 elements summed.

**Why fuse?** The intermediate results need no buffers between dispatches, and there are fewer launches to synchronize.

### Dispatches form a graph

An MNIST model produces three dispatches. Each one uses the previous result, so they must run in order:

```mlir
%2 = flow.dispatch @dispatch_0(%1, %weights0, %bias0)   // layer 1
%3 = flow.dispatch @dispatch_1(%2, %weights1)           // layer 2
%4 = flow.tensor.reshape %3
%5 = flow.dispatch @dispatch_2(%4)                      // softmax
```

Dispatches that don't use each other's results are independent, so the stream phase may run them at the same time.

## The three dispatch operations

`flow.dispatch.region`, `flow.dispatch.workgroups` and `flow.dispatch` are three stages of the same dispatch. This is the path of a 512×512 matmul:

```text
                  linalg operations
                         |
                         |  group (phase 5)
                         v
                flow.dispatch.region          which operations run together
                         |
                         |  isolate (phase 5)
                         v
              flow.dispatch.workgroups        explicit inputs, outputs, count()
                         |
                         |  outline (phase 6)
            +------------+-------------+
            v                          v
     flow.executable             flow.dispatch
     device code: kernel         host code: launch
            |                          |
            |  codegen (phases 9-10)   |
      +-----+------+                   v
      v            v                Runtime
     CPU          CUDA              launches the number count() gives:
  64x64 tile   32x128 tile          64 workgroups on either target
  1 thread     256 GPU threads
```

| | `flow.dispatch.region` | `flow.dispatch.workgroups` | `flow.dispatch` |
| --- | --- | --- | --- |
| Purpose | Group operations | Isolate them as a kernel | Launch the kernel |
| Kernel code | Inside the op | Inside the op | In a separate `flow.executable` |
| Uses outside values directly | Yes | No, only its arguments | Has no body |
| Returns its result by | `flow.return %tensor` | `dispatch.tensor.store` | The op's result |

Three forms exist because fusion is easier while operations can still move in and out freely, but a kernel compiled separately must be fully isolated.

### Reading the workgroups signature

```mlir
%r = flow.dispatch.workgroups(%a, %b)                      // operands
   : (tensor<512x512xf32>, tensor<512x512xf32>)            // operand types
     -> tensor<512x512xf32> =                              // result type
   (%in0: readonly 512x512, %in1: readonly 512x512,        // one argument per operand
    %out: writeonly 512x512) {                             // one argument per result
  // load the inputs, compute, store the output
  flow.return
} count() -> (index, index, index) { ... }                 // how many workgroups
```

The first three lines are the host's view, and the arguments are the kernel's view. The host sees a result; the kernel sees an output argument to write into.

This signature is the same for CPU and CUDA in the `small` and `parallel` models. The final flow IR differed only in the line that names the target device.

## Workgroups: how one kernel runs in parallel

Every workgroup runs the same kernel code on a different tile, chosen by its workgroup ID. Workgroups in one dispatch don't depend on each other, so they can run in any order or at the same time.

Tile size is a trade-off. Tiles that are too small spend more time on launch overhead; tiles that are too large leave cores idle.

### What count() returns

`count()` returns the number of workgroups in x, y and z. The total is `x × y × z`. In flow it is only a placeholder, because the tile size isn't known yet:

```mlir
count() -> (index, index, index) {
  %x, %y, %z = iree_tensor_ext.dispatch.workgroup_count_from_slice()
  flow.return %x, %y, %z : index, index, index
}
```

Codegen later replaces it with the real calculation: output size ÷ tile size, rounded up in each dimension. For example, 1000 elements in tiles of 256 need 4 workgroups, and the last one handles 232.

### A 512×512 matmul on CPU and CUDA

This is `models/parallel.mlir`. The row and column loops are split across workgroups. The summing loop is not, because each workgroup would then hold only a partial sum.

| | CPU | CUDA |
| --- | --- | --- |
| Tile per workgroup | 64×64 | 32×128 |
| Workgroup count | 8 × 8 = 64 | 16 × 4 = 64 |
| `workgroup_size` | `[1, 1, 1]` | `[32, 8, 1]` |
| A workgroup runs on | One worker thread | One block of 256 GPU threads |
| Parallelism inside it | SIMD vectors | Threads, each computing 1 row × 16 columns |
| Who assigns workgroups | IREE's worker pool (`local-task`) | GPU hardware |

Workgroup count is how many workgroups exist. `workgroup_size` is how many threads are inside one; it is not the tile size.

The CPU build targeted a Zen 5 processor. The CUDA numbers are the same for `sm_60` (IREE's default) and `sm_120`. Other targets can get different tiles.

For the CUDA side in detail, see [flow-cuda.md](flow-cuda.md).

## What flow decides, and what it leaves for later

Flow decides what the kernels are. How they run is decided later, mostly because it depends on the hardware.

| Decision | Where it is made |
| --- | --- |
| Which operations share a kernel | Phase 5, dispatch creation |
| What is copied into a kernel and what is passed in | Phase 5, dispatch creation |
| Merging identical kernels | Phase 6, flow |
| Execution order, memory allocation and reuse | Phase 7, stream |
| Tile size | Phase 9, codegen |
| Final workgroup count formula | Phase 10, codegen |
| Command buffers, fences and device calls | Phase 11, HAL |

## Try it yourself

The scripts expect IREE in `~/iree` and its build in `~/iree-build`. Run them from `~/iree-study`.

**1. Compile and run the small model.** The result should be `30.5 0`. All IR and logs are saved in `out/small/cpu/`.

```bash
./run.sh small cpu | less
```

**2. Compare the kernel before and after outlining.**

```bash
cut -c1-180 out/small/cpu/phases/small.5.dispatch-creation.mlir
cut -c1-180 out/small/cpu/phases/small.6.flow.mlir
```

**3. List the IR files saved after each pass.** The same script creates them.

```bash
ls out/small/cpu/passes/*
```

**4. See what one pass did.** This shows the dispatch region being created:

```bash
cd out/small/cpu/passes/5-dispatch-creation
diff 03-CSEPass.mlir 04-FormDispatchRegionsPass.mlir | cut -c1-180
```

### Source code to read next

These paths are under `compiler/src/iree/compiler/`:

- `DispatchCreation/FormDispatchRegions.cpp`: the fusion decision
- `Dialect/Flow/IR/FlowOps.td`: definitions of the flow operations
- `Codegen/LLVMCPU/KernelDispatch.cpp`: CPU tile sizes
- `Codegen/LLVMGPU/KernelConfig.cpp`: CUDA tile sizes
