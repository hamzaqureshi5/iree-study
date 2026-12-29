# IREE flow for CUDA

This guide follows a model from flow IR to CUDA blocks and threads. For the basics see [flow.md](flow.md), and for every pass see [flow-passes.md](flow-passes.md).

All numbers come from models compiled for `sm_120` and run on an NVIDIA RTX PRO 6000 Blackwell.

**Main idea: flow creates the CUDA kernels and their launch points. It does not decide blocks or threads.** Codegen does that later.

## IREE words and CUDA words

| IREE | CUDA |
| --- | --- |
| Dispatch | One kernel launch |
| `flow.executable` | Becomes a compiled GPU module |
| `flow.executable.export` | Kernel function |
| Workgroup | Thread block |
| Workgroup count | Grid size: number of blocks |
| `workgroup_size` | Block size: threads per block |
| Workgroup ID | Block index (`ctaid`) |
| Subgroup (32) | Warp: 32 threads |
| Workgroup memory | Shared memory |
| Host code | CPU code that calls `cuLaunchKernel` |

## What is CUDA-specific in flow IR?

**Only the target line.** In the three study models, the dispatches, kernels and passes were the same as for the CPU.

```mlir
util.global private @__device_0 = #hal.device.target<"cuda", [
  #hal.executable.target<"cuda", "cuda-nvptx-fb", {
    #iree_gpu.target<arch = "sm_120", features = "+ptx87", wgp = <...>>
  }>
]>
```

| Field | Value | Meaning |
| --- | --- | --- |
| `"cuda"` | | Which driver runs the kernels |
| `"cuda-nvptx-fb"` | | Format of the compiled kernels |
| `arch` | `sm_120` | GPU generation |
| `features` | `+ptx87` | PTX version (NVIDIA's GPU assembly) |
| `subgroup_size_choices` | `[32]` | Warp size |
| `max_thread_count_per_workgroup` | `1024` | Most threads in one block |
| `max_workgroup_memory_bytes` | `101376` | Shared memory per block (99 KB) |
| `mma` | F16, BF16 and FP8 types | Matrix operations the tensor cores support |

Flow carries this line along. Codegen reads it to choose blocks and threads.

### Set the right GPU

IREE compiles for the old `sm_60` unless you tell it otherwise. `sm_60` has no tensor core entries, so always set the target:

```bash
--iree-hal-target-device=cuda --iree-cuda-target=sm_120
```

To find the number for a GPU, run `nvidia-smi --query-gpu=name,compute_cap --format=csv`. A value of 12.0 means `sm_120`. In this IREE version, `sm_90` is not supported and fails with `missing GPU target`.

## The path of one kernel

```text
linalg ops
   |  FormDispatchRegions                    which ops share a kernel
   v
flow.dispatch.region
   |  ConvertDispatchRegionsToWorkgroups     explicit inputs and outputs
   v
flow.dispatch.workgroups
   |  OutlineDispatchRegions
   +-----------------------------+
   v                             v
flow.executable               flow.dispatch
(GPU code)                    (host code)
   |                             |
   |  phase 9:  tile sizes       |  phase 7:  buffers and order
   |  phase 10: GPU code         |  phase 11: command buffer
   v                             v
CUDA kernel  <------------  cuLaunchKernel(grid = workgroup count,
                                           block = workgroup_size)
```

## Reading the flow IR as a CUDA programmer

```mlir
// GPU code
flow.executable private @main_dispatch_0 {
  flow.executable.export public @main_dispatch_0_matmul_512x512x512_f32
      workgroups() -> (index, index, index) { ... }        // grid size, still a placeholder
  builtin.module {
    func.func @main_dispatch_0_matmul_512x512x512_f32(
        %arg0: readonly 512x512,                           // const float* in GPU memory
        %arg1: readonly 512x512,                           // const float* in GPU memory
        %arg2: writeonly 512x512) {                        // float* in GPU memory
      ... linalg.matmul ...
    }
  }
}

// Host code
%2 = flow.dispatch @main_dispatch_0::@main_dispatch_0_matmul_512x512x512_f32(%0, %1)
```

In hand-written CUDA, this is roughly:

```c
__global__ void matmul(const float* a, const float* b, float* out) { ... }   // flow.executable
cuLaunchKernel(matmul, grid, block, ...);                                    // flow.dispatch
```

**One big difference:** in CUDA you write the block and thread indexing yourself. In flow the kernel still describes the whole 512×512 matmul, and codegen adds the indexing.

## From one dispatch to blocks and threads

For the 512×512 matmul, phase 9 chooses:

```mlir
workgroup      = [32, 128, 1]     // tile per block:  32 rows x 128 columns
thread         = [1, 16, 0]       // tile per thread: 1 row x 16 columns
reduction      = [0, 0, 32]       // the sum loop runs in steps of 32
workgroup_size = [32, 8, 1]       // threads per block
```

The work is split twice:

```text
Output 512 x 512
   |  split into 32 x 128 tiles
   v
16 x 4 = 64 blocks                  (workgroup count, the grid)
   |  split into 1 x 16 pieces
   v
32 x 8 = 256 threads per block      (workgroup_size, the block)

Total: 64 x 256 = 16,384 threads
```

The sum loop is not split between threads, so each thread computes complete results for its 16 values.

In phase 10 the placeholder has become the real grid size, and the kernel reads its position from CUDA registers:

```mlir
hal.return %c64, %c1, %c1                                  // 64 blocks
nvvm.read.ptx.sreg.ctaid.x range <i32, 0, 64>              // block index
nvvm.read.ptx.sreg.tid.x   range <i32, 0, 32>              // thread index x
nvvm.read.ptx.sreg.tid.y   range <i32, 0, 8>               // thread index y
```

The grid is `64 × 1 × 1`, not `16 × 4`, because IREE uses a single block index and works out the row and column tile from it.

## Three models compared

| Kernel | Output | Tile per block | Blocks | Threads per block |
| --- | --- | --- | --- | --- |
| `small`: matmul + bias + relu | 1×2 | 1×32 | 1 | 32 |
| `parallel`: matmul | 512×512 | 32×128 | 64 | 256 |
| `mnist` layer 1: vecmat + bias + relu | 128 | 32 | 4 | 32 |
| `mnist` layer 2: vecmat + bias | 10 | 32 | 1 | 32 |
| `mnist` softmax | 1×10 | – | 1 | 32 |

- **MNIST layer 1:** 128 outputs ÷ 32 per block = 4 blocks. Each thread computes one output.
- **Small kernels waste threads:** `small` has 2 outputs but gets 32 threads, because a block is at least one warp here. A GPU pays off on large kernels, not tiny ones.

## Why flow's decisions matter on a GPU

| Flow decision | Effect on CUDA |
| --- | --- |
| Fuse operations into one dispatch | Fewer launches, and results stay in registers instead of going through GPU memory |
| Keep dispatches separate | Each result is written to GPU memory and read back by the next kernel |
| Copy small constants into the kernel | Fewer kernel arguments and fewer memory reads |
| Pass large weights as operands | Weights stay in GPU memory and are shared |
| Merge identical kernels | Less GPU code to compile and load |
| Record which dispatch needs which result | Later phases know where kernels must wait for each other |

## Which passes to study for CUDA

**In flow**, the same passes matter as for the CPU:

1. `ElementwiseOpFusion`
2. `FormDispatchRegions`: decides what one CUDA kernel contains
3. `CloneProducersIntoDispatchRegions`
4. `ConvertDispatchRegionsToWorkgroups`: decides the kernel arguments
5. `MaterializeDefaultWorkgroupCountRegion`: the grid size placeholder
6. `OutlineDispatchRegions`: splits GPU code from host code
7. `DeduplicateExecutables`

**After flow** is where the CUDA-specific work happens:

| Phase | What happens for CUDA |
| --- | --- |
| 9 | Picks the `TileAndFuse` pipeline, tile sizes and block size |
| 10 | Splits work into blocks and threads, then generates GPU code |
| Runtime | Calls `cuLaunchKernel` |

## Try it

```bash
cd ~/iree-study
./run.sh small cuda
./run.sh parallel cuda
./run.sh mnist cuda
```

Each run prints the flow, stream and HAL IR, the tile sizes, the block count, the runtime calls and the result. Everything is saved in `out/<model>/cuda/`. The script picks the GPU with the most free memory.

The IR after every flow pass is there too:

```bash
ls out/parallel/cuda/passes/*
```

**Source files** for the CUDA side:

- `compiler/src/iree/compiler/Codegen/LLVMGPU/KernelConfig.cpp`: chooses the pipeline and tile sizes
- `compiler/src/iree/compiler/Codegen/Dialect/GPU/TargetUtils/KnownTargets.cpp`: supported GPUs and their limits
- `runtime/src/iree/hal/drivers/cuda/stream_command_buffer.c`: the `cuLaunchKernel` call
