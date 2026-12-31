# What every device driver needs

Every compute driver needs the same 7 groups of functions, whatever the hardware (CPU, GPU, NPU).
Only the code inside them changes.

## The 7 groups

| # | Group | Generic functions | CPU | CUDA | AMD (HIP) |
|---|---|---|---|---|---|
| 1 | **Device** | init, list devices, open, close, query info | count the cores | `cuInit`, `cuDeviceGet` | `hipInit`, `hipDeviceGet` |
| 2 | **Memory** | allocate, free, map | `malloc`, `free` | `cuMemAlloc`, `cuMemFree` | `hipMalloc`, `hipFree` |
| 3 | **Transfer** | copy to device, copy back, fill | `memcpy`, `memset` | `cuMemcpyHtoDAsync` | `hipMemcpyHtoDAsync` |
| 4 | **Program** | load binary, find kernel, unload | load the ELF, get a function pointer | `cuModuleLoadDataEx`, `cuModuleGetFunction` | `hipModuleLoadData`, `hipModuleGetFunction` |
| 5 | **Launch** | run kernel (buffers, constants, workgroup count) | call the function in a loop | `cuLaunchKernel` | `hipModuleLaunchKernel` |
| 6 | **Queue** | create, submit, flush | thread pool | `cuStreamCreate` | `hipStreamCreate` |
| 7 | **Sync** | signal, wait, query | mutex, condition variable | `cuEventRecord`, `cuStreamWaitEvent` | `hipEventRecord`, `hipStreamWaitEvent` |

Error reporting and profiling are also needed in practice.

These are the vendor's general functions. IREE's own drivers may call a different variant of one.

## For an NPU or your own accelerator

The groups stay the same, but you talk to the vendor's library or the kernel driver.

| Group | Typical NPU version |
|---|---|
| Memory | DMA buffers, often also small on-chip memory (SRAM) |
| Transfer | start a DMA copy |
| Program | load the NPU's instruction binary |
| Launch | write a command to a ring buffer, then notify the device (a "doorbell" register) |
| Sync | interrupt, or poll a value in memory |

## The same groups in IREE

| Group | IREE HAL interface |
|---|---|
| Device | `iree_hal_driver_t`, `iree_hal_device_t` |
| Memory | `iree_hal_allocator_t`, `iree_hal_buffer_t` |
| Program | `iree_hal_executable_cache_t`, `iree_hal_executable_t` |
| Transfer, Launch | `iree_hal_command_buffer_t` (`copy_buffer`, `fill_buffer`, `dispatch`) |
| Queue | `queue_*` functions of the device, mainly `queue_execute` |
| Sync | `iree_hal_semaphore_t` |

The full list of interfaces is in [2-hal-interfaces.md](2-hal-interfaces.md).

## The drivers in IREE

Sizes are in lines, about.

| Driver | Device | Size | Runs on this machine |
|---|---|---|---|
| `local_sync` | CPU, no worker threads. See [local-sync.md](local-sync.md) | 2,400 | yes |
| `local_task` | CPU, many threads. See [6-cpu-driver.md](6-cpu-driver.md) | 12,900 | yes |
| `cuda` | NVIDIA GPU | 9,200 | yes |
| `null` | none, a template for new drivers | 3,000 | no, runs nothing |
| `hip` | AMD GPU | 13,800 | no |
| `amdgpu` | AMD GPU, without the HIP library | 68,900 | no |
| `vulkan` | GPUs from many vendors | 32,500 | no, not in this build |
| `metal` | Apple GPU | 5,400 | no |
| `webgpu` | GPU in the browser | 8,500 | no, not in this build |

## The smallest useful set

Build it in this order:

```
open device -> allocate -> copy in -> load kernel -> launch -> wait -> copy out
```

With these seven steps you can run one kernel in a standalone test program.
A full IREE driver then wraps them in the HAL interfaces.
The template for that is the `null` driver: `~/iree/runtime/src/iree/hal/drivers/null/README.md`.

The driver is only half of the work for new hardware. The **compiler** also needs a target backend
that generates the kernel binary (the `SerializeTargetExecutables` step in phase 11).
