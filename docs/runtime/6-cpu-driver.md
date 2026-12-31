# The CPU driver

A HAL driver is the code for one kind of device. The CPU driver is in
`~/iree/runtime/src/iree/hal/drivers/local_task/`. Line numbers are for IREE commit `28336c8bc0`.

## Progress

- [x] How a call reaches the driver
- [x] `registration/driver_module.c`
- [x] `task_driver.c`
- [x] `task_device.c`
- [x] `block_command_buffer.c`
- [x] `task_semaphore.c`
- [ ] `task_queue.c`

## The parts

| Part | Job | File | CUDA |
|---|---|---|---|
| Driver | creates the device | `task_driver.c` | `cuda_driver.c` |
| Device | receives every call, passes it on | `task_device.c` | `cuda_device.c` |
| Command buffer | stores the work as a list | `block_command_buffer.c` | `stream_command_buffer.c` |
| Queue | runs the work when its fence is reached | `task_queue.c` | `hal/utils/deferred_work_queue.c` |
| Semaphore | says "finished" (inside every fence) | `task_semaphore.c` | `event_semaphore.c` |
| Kernel loading | loads the binary | `hal/local/` | `native_executable.c` |

## How a call reaches the driver

Each device has a list of the functions of its driver, called a **vtable**.
The choice between CPU and CUDA is made only once, by `--device=...`.

```
HAL module           iree_hal_command_buffer_create(device)
                                │
HAL                  look in the device's list
                          ┌─────┴─────┐
Driver                   CPU         CUDA
```

In `hal/device.c` almost every function looks like this:

```c
iree_hal_device_queue_alloca(device, ...) {
  IREE_ASSERT_ARGUMENT(device);                          // check
  return _VTABLE_DISPATCH(device, queue_alloca)(...);    // call the driver's function
}
```

`_VTABLE_DISPATCH` means: take this function from the device's list.

## Two threads: start and wait

```
VM thread:       start the kernel ─────▶ wait ............ ▶ continue
                        │                                 ▲
                        ▼                                 │
worker thread:          run the kernel (matmul) ──▶ "finished"
```

| Call in `@main` | What the driver does |
|---|---|
| `queue.alloca` | gets memory for the output |
| `execute.indirect` | starts the kernel, but doesn't wait for it |
| `fence.await` | waits until the kernel is finished |

## From `--device=local-task` to the device

```
iree-run-module --device=local-task
   │  the model needs "hal", so a device must be created     tooling/context_util.c
   ▼
A. iree_hal_available_driver_registry()                      tooling/device_util.c
   │   └─ iree_hal_register_all_available_drivers            hal/drivers/init.c
   │        └─ iree_hal_local_task_driver_module_register    ← driver_module.c, 1st time
   ▼
B. iree_hal_create_device("local-task")                      hal/driver_registry.c
       ├─ 1. find the driver by name, call its try_create    ← driver_module.c, 2nd time
       │        └─ iree_hal_task_driver_create               ← task_driver.c
       └─ 2. ask the driver to create the device             ← task_driver.c
                └─ iree_hal_task_device_create               ← task_device.c
```

All drivers in the build are registered, but only the one you ask for is created.

## `registration/driver_module.c` (111 lines)

It makes the driver known to IREE, and creates it when somebody asks for it.

| Line | Function | What it does |
|---|---|---|
| 103 | `..._register` | adds the driver to the registry, the list of all drivers |
| 23 | `..._enumerate` | returns the name `local-task` (used by `--list_drivers`) |
| 38 | `..._try_create` | creates the driver |

`try_create` prepares three things and gives them to the driver:

| Lines | What | Why |
|---|---|---|
| 56-61 | executors | the worker threads |
| 68-74 | loaders | they load the kernel binary |
| 77-82 | allocator | normal CPU memory |

The CUDA version prepares only settings, because the GPU and the CUDA library have the rest.

The word "module" here has nothing to do with VM modules or the HAL module.

## `task_driver.c` (179 lines)

It keeps the three things for a moment, and creates the device from them.

| Line | Function | What it does |
|---|---|---|
| 14 | the struct | allocator, threads, loaders, name |
| 37 | `create` | copies everything into the struct |
| 118 | `query_available_devices` | returns one device, called `default` |
| 146 | `create_device_by_id` | calls `iree_hal_task_device_create` |
| 173 | vtable | the list of functions |

The driver is released right after the device is created. The device has its own references.

## `task_device.c` (1236 lines)

The center of the driver. It answers questions, creates objects, and gives jobs to the queue.

| Line | Function | What it does |
|---|---|---|
| 33 | the struct | name, loaders, allocator, memory pools, queues |
| 272 | `create` | stores the loaders and allocator, starts the queues |
| 482 | `query_i64` | "are you `local*`?", "can you run `embedded-elf-x86_64`?" (1 = yes) |
| 607 | `create_command_buffer` | goes to `block_command_buffer.c` |
| 627 | `create_executable_cache` | goes to the kernel loader in `hal/local/` |
| 672 | `create_semaphore` | goes to `task_semaphore.c` |
| 803 | `queue_alloca` | gives the job to the queue |
| 983 | `queue_execute` | gives the job to the queue |
| 1198 | vtable | the list of functions |

`queue_alloca` returns the buffer object immediately, but its memory may come later.
Fence 1 says when the memory is ready.

## `block_command_buffer.c` (942 lines)

A **command** is a note that says what to do. A **command buffer** is a list of commands.
This file only writes the list. It never runs a kernel.

| In the log | Function | What it does |
|---|---|---|
| `command_buffer.create` | `begin` (651) | starts an empty list |
| `command_buffer.dispatch` | `dispatch` (872) | adds "run this kernel" |
| `command_buffer.execution_barrier` | `execution_barrier` (686) | "finish everything before this point" |
| `command_buffer.finalize` | `end` (658) | closes the list |

| When | What happens | File |
|---|---|---|
| `@__init`, once | write the list | `block_command_buffer.c` |
| `@main`, every call | run the list | `task_queue.c` |

### Buffer numbers

The list is written before the input exists. So it contains numbers instead of buffers:

```
run kernel main_dispatch_0
    input  = buffer number 0
    output = buffer number 1
```

`@main` says which buffers these are. It is like a C function: the list has parameters,
and `@main` gives the arguments. So one list works for every input.

## `task_semaphore.c` (145 lines)

A semaphore is a number that only goes up. A fence says "wait until this number reaches a value".

| Function | Line | What it does |
|---|---|---|
| `create` | 32 | makes the semaphore with a start value |
| `query` | 79 | reads the number, without waiting |
| `signal` | 93 | raises the number, then wakes everyone who waited for that value |
| `wait` | 107 | blocks the calling thread until the value is reached |

There are two ways to wait:

| Who | How |
|---|---|
| `hal.fence.await` in `@main` | `wait`: the thread stops |
| the queue | a callback at a value (a *timepoint*): no thread stops |

If the work fails, the semaphore stores the error, so everyone who waits gets the error too.
The file is short because the common code in `async/semaphore.h` does most of the work.

## Questions and answers

### Do 3 dispatch regions make 3 command buffers?

No. They make one command buffer with 3 dispatches. The numbers from the CPU logs:

| Model | Dispatches | Kernels | Command buffers |
|---|---|---|---|
| `small` | 1 | 1 | 1 |
| `parallel` | 1 | 1 | 1 |
| `branch` | 3 | 1 | 1 |
| `mnist` | 3 | 3 | 1 |

`branch` runs the same kernel three times, because `DeduplicateExecutables` kept only one of three equal kernels.

There is more than one command buffer only if the work can't be one list, for example when the host
must read a result in the middle. One execution region of the stream phase becomes one command buffer.

### Is the binary a command buffer?

No. The binary is the code of the kernel. The command buffer is the list that says "run this code".

| | Binary | Command buffer |
|---|---|---|
| Contains | the math, as machine code | a list of commands |
| Made by | the compiler | the runtime, in `@__init` |
| Stored in `model.vmfb`? | yes | no, only the instructions to make it |
| HAL object | `hal.executable` | `hal.command_buffer` |

Load the binary, write the list, run the list.

Back to the [plan](README.md).
