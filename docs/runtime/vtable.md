# Vtables: how one call reaches the right driver

A **vtable** ("virtual function table") is a struct full of function pointers.
The same call runs different code, depending on which object you pass.

Line numbers are for IREE commit `28336c8bc0`.

## Why it is needed

The HAL module wants to say "run this command buffer" without knowing the driver.
Without a vtable, every function would need this, and every new driver would change it:

```c
if (device is cpu)  cpu_queue_execute(...);
if (device is cuda) cuda_queue_execute(...);
```

## How it works, in 4 steps

The code is simplified.

```c
// 1. The HAL defines the table: which functions a driver must have
struct device_vtable {
  status (*queue_execute)(device*, ...);
  status (*queue_alloca)(device*, ...);
};

// 2. Each driver fills in its own table
device_vtable cpu_table  = { .queue_execute = cpu_queue_execute,  ... };
device_vtable cuda_table = { .queue_execute = cuda_queue_execute, ... };

// 3. A new device stores a pointer to its table. This happens once, because of --device
device->vtable = &cuda_table;

// 4. The common function takes the function from the table and calls it
status hal_queue_execute(device* d, ...) {
  return d->vtable->queue_execute(d, ...);
}
```

```
device object            cuda_table
+----------+            +--------------------------------------+
| vtable  -|----------> | queue_execute -> cuda_queue_execute  |
| ...      |            | queue_alloca  -> cuda_queue_alloca   |
+----------+            +--------------------------------------+
```

| Step | Real code |
|---|---|
| 1. define | `iree_hal_device_vtable_t` in `hal/device.h` |
| 2. fill in | `iree_hal_sync_device_vtable = {...}` in `local_sync/sync_device.c:1729` |
| 3. store the pointer | `iree_hal_resource_initialize(&..._vtable, ...)`: `sync_device.c:193`, `task_device.c:310`, `cuda_device.c:447` |
| 4. call | `_VTABLE_DISPATCH(device, queue_execute)(...)` in `hal/device.c` |

In C++, `virtual` functions do the same, and the compiler builds the table. The runtime is written in C, so it builds the tables by hand.

## One table for each type of object

A device has several tables, not one big one. There are 11 main types:

driver, device, allocator, buffer, command buffer, executable, executable cache, semaphore, event, channel, file

```
                 CPU driver              CUDA driver
driver           [table]                 [table]
device           [table]                 [table]
allocator        [table, shared code]    [table]  -> cuMemAlloc
command buffer   [table]                 [table]  -> cuLaunchKernel
semaphore        [table]                 [table]
```

| Driver | Main tables it fills in itself |
|---|---|
| `local_sync` | 4 |
| `local_task` | 5 |
| `cuda` | 10 (two for command buffers: stream and graph) |

The CPU drivers take the rest from shared code. The whole runtime has 31 vtable types, 22 of them in the HAL.

## Where are `cuInit`, `cuMemAlloc` and `cuLaunchKernel`?

Not in the tables. They are NVIDIA's functions, called **inside** the driver functions:

```
allocator vtable
  allocate_buffer --> iree_hal_cuda_allocator_allocate_buffer    IREE's code
                              |
                              v
                          cuMemAlloc                             NVIDIA's code
```

| Job | Slot in the table | NVIDIA call |
|---|---|---|
| Start the library | none, done while the driver is created | `cuInit` (`cuda_driver.c:136`) |
| Get memory | allocator: `allocate_buffer` | `cuMemAlloc` (`cuda_allocator.c:421`) |
| Run a kernel | command buffer: `dispatch` | `cuLaunchKernel` (`stream_command_buffer.c:591`) |

The slot says **what** to do. The vendor call is **how** this device does it.

## Which driver functions `small` needs

| When | HAL operation | Driver function |
|---|---|---|
| `@__init` | `hal.device.query.i64` | `query_i64` |
| | `hal.executable.create` | `prepare_executable` |
| | `hal.executable.lookup.function` | `lookup_function_by_name` |
| | `hal.command_buffer.create` | `create_command_buffer`, then `begin` |
| | `hal.command_buffer.dispatch` | `dispatch` |
| | `hal.command_buffer.execution_barrier` | `execution_barrier` |
| | `hal.command_buffer.finalize` | `end` |
| `@main` | `hal.device.allocator` | `device_allocator` |
| | `hal.fence.create` | `create_semaphore` |
| | `hal.device.queue.alloca` | `queue_alloca` |
| | `hal.device.queue.execute.indirect` | `queue_execute` |
| | `hal.fence.await` | semaphore `wait` |

Some calls never reach a driver:

- **Fences and buffer views** have no vtable. A fence is a list of semaphores and values, a buffer view is a buffer with shape and type.
- **The driver functions** (list devices, create a device) are called by the application, before the HAL module exists.

Back to the [roadmap](roadmap.md).
