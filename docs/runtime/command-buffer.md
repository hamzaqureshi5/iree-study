# The command buffer

**A command buffer is a list of commands: run this kernel, copy this, wait here.**
It is written once and can run many times.

Source paths start at `~/iree/runtime/src/iree/`. Line numbers are for IREE commit `28336c8bc0`.

1. [The idea](#1-the-idea)
2. [Compile time: stream, HAL, VM](#2-compile-time-stream-hal-vm)
3. [Runtime: build, submit, run](#3-runtime-build-submit-run)
4. [Example: small](#4-example-small)
5. [What it holds](#5-what-it-holds)
6. [All commands](#6-all-commands)
7. [Order: barriers and fences](#7-order-barriers-and-fences)
8. [How it is stored](#8-how-it-is-stored)
9. [The files, and who calls them](#9-the-files-and-who-calls-them)

## 1. The idea

There are two separate moments:

| | When | What happens |
|---|---|---|
| **Build** | once, at startup (`@__init`) | write the list |
| **Run** | on every `@main` call | read the list and do the work |

```c
// build: fill the list
list[0] = RUN_KERNEL;
list[1] = WAIT;
list[2] = END;

// run: read the list
for (i = 0; ; i++) {
  if (list[i] == RUN_KERNEL)  kernel(input, output);
  if (list[i] == WAIT)        wait_until_finished();
  if (list[i] == END)         break;
}
```

The input isn't known when the list is written. So the list contains **slot numbers**, and `@main` says which buffer
belongs to which slot. The list says what to do, the slots say with which data.

## 2. Compile time: stream, HAL, VM

```
STREAM   what work, and in which order       only a region, no command buffer yet
  |  ConvertToHAL (phase 11)
HAL      build a list, then submit it        !hal.command_buffer appears
  |  Conversion (phase 12)
VM       call the functions one by one       only a reference to an object
```

### Stream

One `stream.cmd.execute` region becomes one command buffer:

```
stream.cmd.execute await(%tp) with(%0 as %arg1 {16}, %result as %arg2 {8}) {
  stream.cmd.dispatch @main_dispatch_0 { ro %arg1, wo %arg2 }
} => !stream.timepoint
```

| Stream | HAL |
|---|---|
| the region | the list: `create` ... `finalize` |
| `%arg1`, `%arg2` | slot 0, slot 1 |
| `with(%0, %result)` | `bindings([...])` at submit |
| `await(timepoint)` | `wait(fence)` |
| `=> timepoint` | `signal(fence)` |
| `serial` | a barrier after each op inside |
| `concurrent` | no barrier between the ops inside |

### HAL

The code is `CmdExecuteOpPattern` in `compiler/src/iree/compiler/Dialect/HAL/Conversion/StreamToHAL/Patterns.cpp:1260`.
It chooses one of three forms:

| Form | When | Built | Buffers |
|---|---|---|---|
| no list | only one fill or copy inside | – | `queue.fill` or `queue.copy` |
| **reusable** (`mode("None")`) | the buffers can be passed in later, and no number changes between calls | once, in `@__init` | slots |
| **one-shot** (`OneShot`) | everything else | on each call | written into the list |

A number that changes is, for example, a dynamic size.

The arguments of `create`:

| Argument | `small` | Comes from |
|---|---|---|
| device | `@__device_0` | `on(...)` of the stream op |
| mode | `None` | reusable or not |
| categories | `Transfer\|Dispatch` | the kinds of commands inside |
| affinity | -1 | which queue. -1 = any |
| bindings | 2 | number of slots |

`OutlineMemoizeRegions` moves a reusable list into its own function (`@__main_memoize_apply`).
`ElideRedundantCommands` removes barriers that aren't needed.

### VM

The VM doesn't know what a command buffer is. It holds a reference and passes it on. Words become numbers:

| HAL | VM |
|---|---|
| `mode("None")` | `0` |
| `categories("Transfer\|Dispatch")` | `3` (1 + 2) |
| `source("Dispatch\|Transfer\|CommandRetire")` | `28` (4 + 8 + 16) |
| `target("CommandIssue\|Dispatch\|Transfer")` | `13` (1 + 4 + 8) |

### Is it in `model.vmfb`?

No. The file contains the **VM code that builds the list**, and the kernel binaries. The list exists only in memory,
while the program runs. It can't be in the file, because it needs the address of the loaded kernel,
and each driver has its own format.

## 3. Runtime: build, submit, run

```
LOAD      kernel bytes -> kernel function          VM thread, once
BUILD     create, dispatch, barrier, finalize      VM thread, once
SUBMIT    list + real buffers -> queue             VM thread, each @main
WAIT      until the wait fence is ready            nobody is blocked
RUN       call the kernel for each workgroup       workers
SIGNAL    signal fence -> @main continues          last worker to finish
```

The CPU driver, `hal/drivers/local_task/`:

| Step | Function | What it does |
|---|---|---|
| Submit | `iree_hal_task_queue_submit_commands` (`task_queue.c:3368`) | packs the list, the buffers and the fences into an *operation*, then returns at once |
| Wait | `iree_hal_task_queue_enqueue_waits` (934) | leaves a callback at the semaphore |
| | `iree_hal_task_queue_wait_resolved` (852) | the callback: puts the operation in the ready list |
| Run | `iree_hal_task_queue_drain_commands` (1577) | gets the address of each buffer, wakes workers |
| | `iree_hal_cmd_execute_dispatch_tile` (`block_processor.c`) | **calls the kernel** for one workgroup |
| Signal | `iree_hal_task_queue_op_complete_with_epoch` (703) | signals the fence, frees the operation, keeps the list |

Workers take workgroup numbers from a shared counter, so no workgroup runs twice.
If the kernel fails, the fence carries the error, and `@main` stops with `vm.fail`.

On CUDA the list is stored first, and replayed on a stream when it is submitted.

## 4. Example: `small`

`output = relu(input x weights + bias)`, input `1,2,3,4`. The line numbers are from `out/small/cpu/runtime.log`.

**Build** (`@__init`):

```
line 75   create(device, 0, 3, -1, 2)      [ ]
line 78   dispatch(list, kernel, 1,1,1)    [ DISPATCH ]
line 79   execution_barrier(list)          [ DISPATCH, BARRIER ]
line 80   finalize(list)                   [ DISPATCH, BARRIER, RETURN ]
line 82   save the list in a global
```

**Submit** (`@main`):

```
line 100   load the list
line 108   queue.alloca                    output buffer, ready at fence 1
line 110   queue.execute.indirect          slot 0 = input, slot 1 = output, wait fence 1, signal fence 2
line 111   fence.await(fence 2)
```

**Run** (a worker):

```
DISPATCH   output[0] = 1*1 + 2*2 + 3*3 + 4*4 + 0.5 =  30.5  -> relu ->  30.5
           output[1] = -(1 + 4 + 9 + 16)     + 0.5 = -29.5  -> relu ->  0
BARRIER    wait until the kernel is finished
RETURN     signal fence 2
```

If `@main` is called again with `10,0,0,0`, the list is the same. Only the buffer in slot 0 is different.

## 5. What it holds

| Part | Contents |
|---|---|
| Settings | mode, categories, queue, number of slots |
| Commands | what to do |
| Slot table | for each buffer of a command: slot number, offset, length |

| Not inside | Where it is |
|---|---|
| the input data | in a buffer, given at submit |
| the kernel's machine code | in the loaded executable, the list only points to it |
| fences | given at submit |

## 6. All commands

| HAL operation | What it does | CPU stores | CUDA runs |
|---|---|---|---|
| `create` | new empty list, calls `begin` too | – | – |
| `finalize` | close the list | `RETURN` | – |
| **`dispatch`** | run a kernel | `DISPATCH` | `cuLaunchKernel` |
| `dispatch.indirect` | same, workgroup count is read from a buffer | `DISPATCH` + flag | error, not supported on streams |
| **`fill_buffer`** | write one value everywhere | `FILL` | `cuMemsetD8/D16/D32Async` |
| **`copy_buffer`** | buffer to buffer | `COPY` | `cuMemcpyAsync` |
| `update_buffer` | small host data to buffer | `UPDATE` | `cuMemcpyHtoDAsync` |
| `collective` | several devices exchange data | error, not supported | NCCL |
| **`execution_barrier`** | wait for all work before it | `BARRIER` | nothing, a stream runs in order |
| `flush_buffer`, `invalidate_buffer` | make memory visible between host and device | error, not supported | error, not supported |
| `advise_buffer` | hint about buffer use (runtime only) | nothing | nothing |
| `begin_debug_group`, `end_debug_group` | label for tools | nothing | trace label |
| `device` | which device owns the list (compiler only) | – | – |

- The compiler and the runtime have **14** operations each: 13 are the same, and each has one extra.
- `ConvertToHAL` writes only **7** of them: `create`, `finalize`, `dispatch`, `fill_buffer`, `copy_buffer`, `collective`, `execution_barrier`.
- The CPU stores **7** kinds of command: `DISPATCH`, `FILL`, `COPY`, `UPDATE`, `BARRIER`, `BRANCH`, `RETURN`.
  `BRANCH` is added by the driver when the list needs another block.

What each stored command contains (CPU):

| Command | Fields |
|---|---|
| `DISPATCH` | kernel function pointer, workgroup count and size, constants, number of buffers |
| `FILL` | target, value, offset, length |
| `COPY` | source, target, offsets, length |
| `UPDATE` | target, offset, length, and the data itself |
| `BARRIER` | number of commands before the next barrier |
| `BRANCH` | pointer to the next block |

## 7. Order: barriers and fences

- **No barrier between two commands:** they may run at the same time.
- **Barrier between them:** everything before it must finish first.

The `branch` model:

```
DISPATCH  l = a x b      \  may run at the same time
DISPATCH  r = b x a      /
BARRIER
DISPATCH  j = l x r      \  may run at the same time
COPY      l -> output    /
BARRIER
RETURN
```

In `mnist` each kernel needs the result of the one before: `DISPATCH, BARRIER, DISPATCH, BARRIER, DISPATCH, BARRIER, RETURN`.

| | Barrier | Fence |
|---|---|---|
| Where | inside the list | outside the list |
| Who waits | the next commands | the whole list, or `@main` |

## 8. How it is stored

| | CPU (`local_task`) | CUDA |
|---|---|---|
| Structure | packed structs in memory blocks, blocks are a linked list | linked list of commands |
| Next command | add the size of this one | follow the `next` pointer |
| End | `RETURN` | `NULL` |
| File | `hal/drivers/local_task/block_isa.h` | `hal/utils/deferred_command_buffer.c` |

A CPU block:

```
[ header | DISPATCH | BARRIER | RETURN |     free     | slot table ]
           commands grow ->                 <- slots grow
```

The structs have different sizes, so each one starts with its type and its size. If a block is full:

```
block 1: [ DISPATCH | BARRIER | DISPATCH | BRANCH ]
                                              v
block 2: [ DISPATCH | BARRIER | RETURN ]
```

The driver also writes one `BARRIER` at the start of each block. It is left out of these pictures.

## 9. The files, and who calls them

```
modules/hal/module.c             the HAL module: vm.call arrives here
     v
hal/command_buffer.c             check, then use the vtable. Stores nothing
     |-- CPU:   hal/drivers/local_task/block_command_buffer.c    stores the commands
     `-- CUDA:  hal/utils/deferred_command_buffer.c              stores the commands
```

Almost every function in `hal/command_buffer.c` has the same shape (shortened):

```c
iree_hal_command_buffer_copy_buffer(command_buffer, source, target, flags) {
  if (target.length == 0) return ok;                         // nothing to do?
  IF_VALIDATING(..._copy_buffer_validation(...));            // is the call correct?
  return _VTABLE_DISPATCH(command_buffer, copy_buffer)(...); // call the driver
}
```

To read the code, follow only `dispatch`: `hal/command_buffer.c:653`, then `block_command_buffer.c:872`.

Who calls `hal/command_buffer.c`:

| Caller | Why |
|---|---|
| **HAL module** | your model. The main caller |
| `hal/utils/deferred_command_buffer.c` | replays a stored list |
| `hal/buffer_transfer.c`, `tooling/function_util.c`, `io/parameter_index_provider.c` | copies and fills made by the runtime itself |
| `hal/utils/queue_emulation.c` | makes a small list for a single operation |
| drivers | only `initialize`, for the common part of the object |

On CUDA, `dispatch` goes through it **twice**: first it is stored (`@__init`), later it is replayed and becomes `cuLaunchKernel` (`@main`).
On the CPU (`local_task`) it is used only for writing the list. The workers read the stored commands directly.

Back to the [roadmap](roadmap.md).
