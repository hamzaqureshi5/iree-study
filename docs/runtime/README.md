# Understanding the IREE runtime

The compiler makes `model.vmfb`. The runtime loads this file and runs it.

Compile time splits by **IR**. Runtime splits by **the objects it creates**.
Each step takes objects from the step before and creates new ones.

```
R1 load file ▶ R2 device ▶ R3 link ▶ R4 @__init ▶ R5 @main ▶ R6 queue ▶ R7 kernel
```

## The picture

![Layers of the IREE runtime](runtime.svg)

| Layer | Its job in one line |
|---|---|
| 1. Application | starts everything and prints the result |
| 2. VM | runs the host program, instruction by instruction |
| 3. HAL module | turns a VM call into a HAL call |
| 4. HAL | the common interface for all devices |
| 5. Driver | does the HAL work on one kind of device |
| 6. Hardware | runs the kernel |

## Files in this folder

| File | What you learn |
|---|---|
| `README.md` | the picture, the plan and the steps (this file) |
| [1-code-map.md](1-code-map.md) | the source folders, and which file belongs to which step |
| [2-hal-interfaces.md](2-hal-interfaces.md) | the 60 `hal.*` functions and the driver interfaces |
| [3-hal-module.md](3-hal-module.md) | `modules/hal/module.c`, the bridge from the VM to the HAL |
| [4-runtime-log.md](4-runtime-log.md) | how to read `runtime.log` |
| [5-block-a-setup.md](5-block-a-setup.md) | R1 to R3: file, device, link |
| [6-cpu-driver.md](6-cpu-driver.md) | the files of the CPU driver, from `--device` to the command buffer |
| [vtable.md](vtable.md) | how one HAL call reaches the CPU or the CUDA driver |
| [vm-calls.md](vm-calls.md) | `vm.call` and the other VM operations |
| [command-buffer.md](command-buffer.md) | **the command buffer from stream to the kernel run** |
| [local-sync.md](local-sync.md) | the simplest driver: wait, run, signal on one thread |
| [driver-general.md](driver-general.md) | what every device driver needs: CPU, CUDA, AMD, NPU |
| [roadmap.md](roadmap.md) | **the tree with your progress, and the details of each topic** |

## Plan

Only the `small` model. First everything on CPU, then on CUDA.

| Block | Steps | Main question | CPU | CUDA |
|---|---|---|---|---|
| **A. Setup** | R1, R2, R3 | How do the file and the device come together? | [ ] | [ ] only R2 is new |
| **B. Host program** | R4, R5 | What does the VM do at startup, and on every call? | [ ] | [ ] same HAL calls |
| **C. Queue** | R6 | How does the work get from the host to the device? | [ ] | [ ] different code |
| **D. Kernel** | R7 | How does one workgroup run and get its buffers? | [ ] | [ ] runs on the GPU |

Put an `x` between the brackets when a block is done.

Block C is the biggest. Study it in three parts:

| Part | Question | CPU | CUDA |
|---|---|---|---|
| **C1 Waiting** | How do fences decide when work may start? | `task_queue.c` | `event_semaphore.c`, `hal/utils/deferred_work_queue.c` |
| **C2 Commands** | How is the command buffer stored and replayed? | `block_command_buffer.c` | `hal/utils/deferred_command_buffer.c`, then `stream_command_buffer.c` |
| **C3 Workgroups** | Who runs each workgroup? | worker threads, `task/` | the GPU |

`small` has only one workgroup, so in C3 there is nothing to share between threads.
Use `parallel` later to see that.

## For each step, answer four questions

1. What comes in?
2. Which object is created?
3. Who uses it next?
4. Is it the same on CPU and CUDA?

## The steps

| Step | What happens | Creates |
|---|---|---|
| **R1 Load file** | reads and checks `model.vmfb` | VM module |
| **R2 Device** | the module needs `hal`, so `--device=local-task` picks a driver and opens the device | device, allocator, HAL module |
| **R3 Link** | connects the 18 imports to real HAL functions | VM context |
| **R4 `@__init`** | runs the startup code once | executable, command buffer |
| **R5 `@main`** | runs on every call: checks the input, submits the work | output buffer, 2 fences |
| **R6 Queue** | waits for fence 1, then gives workgroups to threads (CPU) or launches on the GPU | - |
| **R7 Kernel** | the matmul runs, then fence 2 is signaled | the result, `30.5 0` |

R1 to R5 run on the host. R6 and R7 are behind `hal.device.queue.execute.indirect`.
That is where CPU and CUDA differ most.

## How to see each step

```bash
cd ~/iree-study
T=~/iree-build/tools

# R1 and R3: what is in the file. "Imported Functions" is the list for R3
$T/iree-dump-module --output=metadata out/small/cpu/model.vmfb

# R2: drivers and devices
$T/iree-run-module --list_drivers
$T/iree-run-module --list_devices

# R4: the startup code
grep -E "module@2|module.__init" out/small/cpu/runtime.log | cut -c1-150

# R5: every call
grep "module@1" out/small/cpu/runtime.log | cut -c1-150
```

R6 and R7 are not in the log. Read the source for them.
