# IREE Runtime roadmap

This file has two parts:

1. **The tree**: all topics from top to bottom, with your progress. Change the marks here.
2. **The details**: what to understand in each topic, in the same order as the tree.

`[x]` done   `[~]` learning   `[ ]` to do

## The tree

Each level uses the one below it.

```
IREE RUNTIME
|
|-- 1. TOOL                         iree-run-module
|   |-- [x] choose the device       --device
|   |-- [~] load the file           model.vmfb
|   `-- [ ] inputs and outputs      --input, print the result
|
|-- 2. VM                           runs @main
|   |-- [x] operations              vm.call, vm.add, vm.br
|   |-- [~] link                    vm.import -> C function
|   |-- [~] init                    @__init, work done once
|   |-- [ ] instruction loop        read, run, next
|   |-- [ ] registers and stack
|   |-- [ ] references              when is an object freed?
|   `-- [ ] call and return         how @main starts and ends
|
|-- 3. HAL
|   |-- 3.1 MODULE                  called by the VM
|   |   `-- [x] HAL functions       vm.call @hal.* -> C
|   |
|   |-- 3.2 INTERFACE               same for all devices
|   |   |-- [x] vtable              finds the right driver
|   |   |-- [~] command buffer      list of work
|   |   |-- [~] semaphore and fence who waits for whom
|   |   |-- [~] executable          the kernel
|   |   |-- [ ] buffer              memory
|   |   `-- [ ] allocator           creates buffers
|   |
|   `-- 3.3 DRIVER                  one per device type
|       |-- CPU
|       |   |-- [x] driver and device
|       |   |-- [x] store commands
|       |   |-- [~] local_sync      the simple driver, no threads
|       |   |-- [~] queue           wait -> run -> signal    <-- NEXT
|       |   |-- [ ] threads         workers share the work
|       |   |-- [ ] load kernel     ELF -> function
|       |   `-- [~] run kernel      one call per workgroup
|       |
|       |-- CUDA
|       |   |-- [ ] device and streams
|       |   |-- [ ] GPU memory      cuMemAlloc
|       |   |-- [~] load PTX        PTX -> GPU code
|       |   |-- [ ] GPU queue       replay the stored commands
|       |   |-- [~] launch          cuLaunchKernel
|       |   `-- [ ] events          CPU and GPU wait for each other
|       |
|       `-- OTHER
|           `-- [ ] other drivers   hip, vulkan, metal, null ...
|
|-- 4. BASE                         used by all levels
|   |-- [ ] errors                  iree_status_t
|   |-- [ ] ownership               retain, release
|   `-- [ ] async                   callbacks when work is finished
|
`-- 5. LATER                        using and extending IREE
    |-- [ ] own C program           without iree-run-module
    |-- [ ] performance             benchmark, profile
    |-- [ ] debugging
    |-- [ ] large weights           parameter files
    |-- [ ] several devices
    `-- [ ] write a driver
```

## What to study next

1. **queue** (CPU)
2. **run kernel**, then **load kernel** (CPU). Now you can follow `small` from `@main` to the matmul
3. **buffer** and **allocator**
4. the open topics in **VM**
5. **CUDA**

**Command buffer:** all aspects are in [command-buffer.md](command-buffer.md). Read it again when you study the queue and CUDA.

Read **errors** and **ownership** when you start reading the C code closely, because every file uses them.

---

# Details

Source paths start at `~/iree/runtime/src/iree/`.

## 1. Tool

**Know first:** nothing. **Notes:** [5-block-a-setup.md](5-block-a-setup.md)

| Topic | What to understand | Source |
|---|---|---|
| choose the device | how `--device` finds a driver and creates the device | `tooling/device_util.c`, `hal/driver_registry.c` |
| load the file | what is in `model.vmfb` (bytecode, constants, kernels), and how it is checked | `vm/bytecode/archive.c`, `vm/bytecode/module.c`, `vm/bytecode/verifier.c` |
| inputs and outputs | how `--input=1x4xf32=...` becomes a buffer view, and back | `tooling/function_io.c` |

## 2. VM

**Know first:** 1. Tool. **Notes:** [vm-calls.md](vm-calls.md), [../vm-claude.md](../vm-claude.md)

| Topic | What to understand | Source |
|---|---|---|
| operations | calls, constants, globals, branches | [vm-calls.md](vm-calls.md) |
| link | bytecode modules and native modules, and how imports are connected | `vm/context.c`, `vm/native_module.h` |
| init | globals, and what `@__init` saves for later calls | `vm/context.c` |
| instruction loop | read an instruction, run it, go to the next | `vm/bytecode/dispatch.c` |
| registers and stack | where the VM keeps numbers and references during a call | `vm/stack.h` |
| references | `vm.ref` and reference counts | `vm/ref.h` |
| call and return | how arguments go in, how results come out, how a call can pause | `vm/invocation.c`, `vm/shims.h` |

## 3. HAL

### 3.1 Module

**Know first:** operations (VM). **Notes:** [3-hal-module.md](3-hal-module.md)

| Topic | What to understand | Source |
|---|---|---|
| HAL functions | unpack the VM arguments, call the HAL, return the result | `modules/hal/module.c`, `modules/hal/exports.inl` |

### 3.2 Interface

**Know first:** 3.1. **Notes:** [vtable.md](vtable.md), [command-buffer.md](command-buffer.md), [2-hal-interfaces.md](2-hal-interfaces.md)

| Topic | What to understand | Source |
|---|---|---|
| vtable | one call, different code for each driver | `hal/device.h`, `hal/device.c` |
| command buffer | record once, run many times, buffer slots, barriers, validation | `hal/command_buffer.h` |
| semaphore and fence | a value that only goes up; a fence is a list of semaphores and values | `hal/semaphore.h`, `hal/fence.h` |
| executable | format check, cache, finding a kernel by name | `hal/executable.h`, `hal/executable_cache.h` |
| buffer | memory type, usage, mapping; a buffer view adds shape and type | `hal/buffer.h`, `hal/buffer_view.h` |
| allocator | memory now (`allocate_buffer`) and memory on the queue (`queue_alloca`), pools | `hal/allocator.h`, `hal/pool.h` |

### 3.3 Driver: CPU

**Know first:** 3.2. **Notes:** [6-cpu-driver.md](6-cpu-driver.md), [local-sync.md](local-sync.md)

| Topic | What to understand | Source |
|---|---|---|
| driver and device | registration, what the device holds | `hal/drivers/local_task/task_driver.c`, `hal/drivers/local_task/task_device.c` |
| store commands | how a command buffer looks in memory | `hal/drivers/local_task/block_command_buffer.c` |
| local_sync | wait, run and signal on one thread | `hal/drivers/local_sync/sync_device.c` |
| queue | wait without blocking, run the commands, signal, pass on errors | `hal/drivers/local_task/task_queue.c` |
| threads | the thread pool: sleep, wake up, share work, how many threads | `task/executor.c`, `task/worker.c`, `task/process.h` |
| load kernel | choose a loader, copy the ELF to memory, get the function | `hal/local/executable_loader.h`, `hal/local/elf/elf_module.c` |
| run kernel | the workgroup loop, and what a kernel receives | `hal/drivers/local_task/block_processor.c`, `hal/local/executable_library.h` |

### 3.3 Driver: CUDA

**Know first:** 3.2, and the same topic on CPU. **Notes:** [driver-general.md](driver-general.md)

| Topic | What to understand | Source |
|---|---|---|
| device and streams | finding the CUDA library, opening the GPU, creating streams | `hal/drivers/cuda/cuda_driver.c`, `hal/drivers/cuda/cuda_device.c` |
| GPU memory | device memory, host memory, pools | `hal/drivers/cuda/cuda_allocator.c`, `hal/drivers/cuda/memory_pools.c` |
| load PTX | the NVIDIA driver compiles PTX when the kernel is loaded | `hal/drivers/cuda/native_executable.c` |
| GPU queue | store commands, replay them on a stream | `hal/utils/deferred_command_buffer.c`, `hal/utils/deferred_work_queue.c` |
| launch | how `dispatch` becomes `cuLaunchKernel` | `hal/drivers/cuda/stream_command_buffer.c` |
| events | how HAL semaphores and CUDA events work together | `hal/drivers/cuda/event_semaphore.c` |

### 3.3 Driver: other

| Topic | What to understand | Source |
|---|---|---|
| other drivers | which exist, and how they differ. Only to read, they don't run on this machine | `hal/drivers/` |

## 4. Base

**Know first:** nothing for errors and ownership. Semaphores and queue for async.

| Topic | What to understand | Source |
|---|---|---|
| errors | `IREE_RETURN_IF_ERROR`, who frees a status | `base/status.h` |
| ownership | allocators, retain and release, memory blocks (arena) | `base/allocator.h`, `hal/resource.h`, `base/internal/arena.h` |
| async | start work now, get a callback later | `async/proactor.h`, `async/semaphore.h`, `async/frontier.h` |

## 5. Later

**Know first:** 1 to 3.

| Topic | What to understand | Source |
|---|---|---|
| own C program | the steps of `iree-run-module` in your own code | `runtime/`, `~/iree/samples/simple_embedding/` |
| performance | benchmarks, profiling, recording and replaying HAL calls | `~/iree/docs/website/docs/developers/performance/` |
| debugging | sanitizers, debug allocator | `~/iree/docs/website/docs/developers/debugging/` |
| large weights | parameters in a separate file | `modules/io/parameters/`, `io/parameter_provider.h` |
| several devices | device groups, topology, channels | `hal/device_group.h`, `hal/topology.h`, `hal/channel.h` |
| write a driver | filling in the vtables for new hardware, starting from `null` | `hal/drivers/null/README.md` |

## Check yourself

Mark a topic as done when you can answer without looking:

| Level | Question |
|---|---|
| 1. Tool | Why does a CUDA file fail on a CPU device, and at which step? |
| 2. VM | How does `vm.call @hal.fence.create` get to the C function and back? |
| 3.2 HAL | Which objects does `@main` of `small` use, and who creates each one? |
| 3.3 CPU | Which thread does what, from `queue_execute` to the signal? |
| 3.3 CUDA | What is different from CPU in wait, run, signal and memory? |
| 4. Base | Who frees this object, and when? |
