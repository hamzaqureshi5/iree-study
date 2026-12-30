# The HAL module: `modules/hal/module.c`

This file is the bridge between the VM and the HAL (layer 3 in the [picture](README.md)).
It has the C code behind the 60 `hal.*` functions.

## One call, four names

```
vm.call @hal.command_buffer.create               in the bytecode and the log
   ▼
iree_hal_module_command_buffer_create            HAL module function   modules/hal/module.c
   ▼
iree_hal_command_buffer_create                   HAL function          hal/command_buffer.c
   ▼
iree_hal_task_device_create_command_buffer       CPU driver            hal/drivers/local_task/
iree_hal_cuda_device_create_command_buffer       CUDA driver           hal/drivers/cuda/
```

Two kinds of functions have similar names:

| | HAL **module** function | HAL function |
|---|---|---|
| Name starts with | `iree_hal_module_...` | `iree_hal_...` |
| Folder | `modules/hal/` | `hal/` |
| Called by | the VM | the HAL module, or your own C program |
| Job | unpack the VM arguments, then call the HAL | pass the work to the driver |

The names are connected in `modules/hal/exports.inl`, one line for each function:

```c
EXPORT_FN("fence.create", iree_hal_module_fence_create, rI, r)
//         name for the VM    C function               arguments, result
```

## HAL module and HAL interface

The HAL module is what the **program calls**. The HAL interface is what the **driver implements**.

| | HAL module | HAL interface |
|---|---|---|
| Used by | the VM | the HAL module, or any C program |
| Has code? | yes, one version for all devices | no, only a list of functions (vtable) |
| Where | `modules/hal/` | `hal/*.h`, the structs named `..._vtable_t` |
| New device? | nothing changes | a new driver fills the list |

They don't match one to one: `hal.fence.create` uses the `create_semaphore` function of the device,
and `hal.buffer_view.create` needs no driver at all.

## Which HAL ops have code here?

Only those that still exist at runtime. If you see `vm.call @hal.something` in phase 12, its code is in this file.

| HAL ops in the IR | What happens to them |
|---|---|
| `hal.command_buffer.create`, `hal.fence.await`, ... | become `vm.call`, the code is here |
| `hal.element_type<f32>` | becomes a number |
| `hal.executable.binary` | becomes data |
| `hal.interface.binding.subspan` | is inside the kernel, becomes machine code |

The code here is thin: it unpacks the arguments and calls the HAL. The driver does the real work,
and the math is in the kernel.

## The three parts of the file

Line numbers are for IREE commit `28336c8bc0`.

| Lines | Part | What it does |
|---|---|---|
| 30-245 | Setup | the data of the module: the devices, and one kernel cache for each device |
| 246-2080 | The 60 functions | one C function for each `hal.*` call |
| 2081-2200 | Registration | tells the VM the names of the functions, creates the module |

| Line | Object | Used by `small` |
|---|---|---|
| 334 | allocator | |
| 506 | buffer | `buffer_assert` |
| 629 | buffer view | `create`, `assert`, `buffer` |
| 762 | channel | |
| 830 | command buffer | `create`, `dispatch`, `execution_barrier`, `finalize` |
| 1320 | device and queue | `allocator`, `query_i64`, `queue_alloca`, `queue_execute_indirect` |
| 1627 | list of devices | `count`, `get` |
| 1651 | executable | `create`, `lookup_function` |
| 1729 | fence | `create`, `await` |

## Every function has the same shape

Unpack, call, return. Here is `hal.command_buffer.create` (line 833), shortened:

```c
IREE_VM_ABI_EXPORT(iree_hal_module_command_buffer_create,
                   iree_hal_module_state_t,
                   riiIi, r) {                        // arguments, result
  // 1. unpack the VM arguments
  iree_hal_device_check_deref(args->r0, &device);
  modes = args->i1;  ...

  // 2. call the HAL
  iree_hal_command_buffer_create(device, modes, ..., &command_buffer);
  iree_hal_command_buffer_begin(command_buffer);

  // 3. give the result back to the VM
  rets->r0 = iree_hal_command_buffer_move_ref(command_buffer);
}
```

The letters are the signature. R3 (link) compares them:

| Letter | Meaning |
|---|---|
| `r` | reference to an object |
| `i` | 32-bit integer |
| `I` | 64-bit integer |
| `C...D` | a list |
| `v` | nothing |

## Functions worth reading

| Function | Line | Why |
|---|---|---|
| `fence_create` | 1732 | a fence is made from one semaphore that must reach the value 1 |
| `queue_execute_indirect` | 1553 | puts the bindings into a table, then calls `iree_hal_device_queue_execute`. The door to R6 |
| `fence_await` | 1978 | waits for the work |

`fence_await` really **blocks the host thread** in this version. The compiler prepares the call so that
the VM could pause, but `iree_hal_module_create` always sets `IREE_HAL_MODULE_FLAG_SYNCHRONOUS`.

## Helper functions, not callable from the VM

| Function | Job |
|---|---|
| `iree_hal_module_create` | makes the module (R2) |
| `iree_hal_module_alloc_state` | makes its data for one VM context (R3) |
| `iree_hal_module_free_state`, `iree_hal_module_destroy` | clean up at the end |

Back to the [plan](README.md).
