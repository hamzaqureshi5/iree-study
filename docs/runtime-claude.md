# Understanding the IREE runtime: study plan

The compiler makes `model.vmfb`. The runtime loads this file and runs it.

Compile time splits by **IR**. Runtime splits by **the objects it creates**.
Each step takes objects from the step before and creates new ones.

```
R1 device ▶ R2 load file ▶ R3 link ▶ R4 @__init ▶ R5 @main ▶ R6 queue ▶ R7 kernel
```

## Checklist

- [ ] **R1 Device**
- [ ] **R2 Load file**
- [ ] **R3 Link**
- [ ] **R4 `@__init`**
- [ ] **R5 `@main`**
- [ ] **R6 Queue** (the biggest new topic)
- [ ] **R7 Kernel**

Do R1 to R5 first, with `small` on CPU. Most of it is known from the VM phase.
For R6, also use `mnist`: it has 3 dispatches instead of 1.

## For each step, answer four questions

1. What comes in?
2. Which object is created?
3. Who uses it next?
4. Is it the same on CPU and CUDA?

## The steps

| Step | What happens | Creates |
|---|---|---|
| **R1 Device** | `--device=local-task` picks a driver and opens the device | device, allocator |
| **R2 Load file** | reads and checks `model.vmfb` | VM module |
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

# R1: drivers and devices
$T/iree-run-module --list_drivers
$T/iree-run-module --list_devices

# R2 and R3: what is in the file. "Imported Functions" is the list for R3
$T/iree-dump-module --output=metadata out/small/cpu/model.vmfb

# R4: the startup code
grep -E "module@2|module.__init" out/small/cpu/runtime.log | cut -c1-150

# R5: every call
grep "module@1" out/small/cpu/runtime.log | cut -c1-150
```

R6 and R7 are not in the log. Read the source for them.

## Where the code is

All paths are in `~/iree/runtime/src/iree/`.

| Step | CPU | CUDA |
|---|---|---|
| R1 | `hal/drivers/local_task/task_device.c` | `hal/drivers/cuda/cuda_device.c` |
| R2 | `vm/bytecode/archive.c`, `module.c`, `verifier.c` | same |
| R3 | `vm/context.c` | same |
| R4, R5 | `vm/invocation.c`, `vm/bytecode/dispatch.c`, `modules/hal/module.c` | same |
| R6 | `hal/drivers/local_task/task_queue.c`, `task/` | `cuda_device.c` (`cuGraphLaunch`) or `stream_command_buffer.c` (`cuLaunchKernel`) |
| R7 | `hal/drivers/local_task/block_processor.c`: `iree_hal_cmd_execute_dispatch_tile` | runs on the GPU |

## How to read `runtime.log` (small)

```
[module@1+000000EA]  %r0 = vm.call @hal.fence.create(%r2(!hal.device/0x591dd7396ec0), %i14(0))
```

- `module@1` is the function number, `+000000EA` is the position in the bytecode.
- `%i14(0)` is a number register, with its value in brackets.
- `%r2(!hal.device/0x59...)` is a reference register, with the type and address of the object.

The function names in the log are confusing:

| In the log | Real function |
|---|---|
| `module@2` | `@__init` |
| `module.__init` | `@__main_memoize_apply` (the log shows the wrong name) |
| `module@1` | `@main` |

`@__init` stores its objects in globals, and `@main` loads them again:
`.refs[0]` is the device, `.refs[1]` the kernel, `.refs[2]` the command buffer.

### The HAL calls in `@__init`

| Call | What happens |
|---|---|
| `hal.devices.count`, `hal.devices.get` | finds the device |
| `hal.device.query.i64` | checks the device type and the kernel format (1 = yes) |
| `hal.executable.create` | loads the kernel binary |
| `hal.command_buffer.create`, `dispatch`, `execution_barrier`, `finalize` | records the work, runs nothing yet |

### The HAL calls in `@main`

| Call | What happens |
|---|---|
| `hal.buffer_view.assert`, `hal.buffer.assert` | checks the input |
| `hal.device.queue.alloca` | asks for the output buffer, signals fence 1 |
| `hal.device.queue.execute.indirect` | waits for fence 1, runs the kernel, signals fence 2 |
| `hal.fence.await` | waits for fence 2 (0 = OK) |
| `hal.buffer_view.create` | adds shape and type to the output |
