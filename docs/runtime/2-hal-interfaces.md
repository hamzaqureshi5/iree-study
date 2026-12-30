# HAL functions and interfaces

The HAL has an upper side (what the VM can call) and a lower side (what each driver must provide).

```
VM ──▶ 60 hal.* functions ──▶ HAL interfaces ──▶ driver (CPU, CUDA)
          (list 1)               (list 2)
```

## List 1: functions the VM can call

There are 60. `small` uses 18 of them, in **bold**.

| Group | Functions |
|---|---|
| `hal.devices` | **`count`**, **`get`** |
| `hal.device` | **`allocator`**, **`query.i64`** |
| `hal.device.queue` | **`alloca`**, **`execute.indirect`**, `execute`, `dealloca`, `barrier`, `fill`, `update`, `copy`, `read`, `write`, `flush` |
| `hal.executable` | **`create`**, **`lookup.function`** |
| `hal.command_buffer` | **`create`**, **`dispatch`**, **`execution_barrier`**, **`finalize`**, `dispatch.indirect`, `copy_buffer`, `fill_buffer`, `update_buffer`, `flush_buffer`, `invalidate_buffer`, `advise_buffer`, `collective`, `begin_debug_group`, `end_debug_group` |
| `hal.fence` | **`create`**, **`await`**, `join`, `query`, `signal`, `fail` |
| `hal.buffer` | **`assert`**, `subspan`, `length`, `load`, `store`, `allocation.preserve`, `allocation.discard`, `allocation.is_terminal` |
| `hal.buffer_view` | **`create`**, **`assert`**, **`buffer`**, `rank`, `dim`, `element_type`, `encoding_type`, `trace` |
| `hal.allocator` | `select`, `allocate`, `import` |
| `hal.channel` | `create`, `split`, `rank_and_count` (for several devices) |
| `hal.ex` | `file.from_memory` |

## List 2: interfaces behind them

An interface is a list of functions without the code. Each driver fills in its own code.
In C this is a struct of function pointers, called a **vtable**.

| Interface | Its job | Important functions |
|---|---|---|
| **driver** | finds and opens devices | `query_available_devices`, `create_device_by_id` |
| **device** | the center: creates objects and has the queue | `create_command_buffer`, `queue_alloca`, `queue_execute` |
| **allocator** | gives out memory | `allocate_buffer`, `import_buffer` |
| **buffer** | one piece of memory | `map_range`, `flush_range` |
| **executable_cache** | prepares the kernel binary | `prepare_executable` |
| **executable** | the loaded kernel | `lookup_function_by_name` |
| **command_buffer** | records the work | `dispatch`, `execution_barrier`, `copy_buffer` |
| **semaphore** | tells when work is finished | `wait` |
| event, channel, file, pool | special cases, skip for now | |

Start with device, executable, command_buffer and semaphore.

- A **fence** and a **buffer view** are not interfaces. Their code is the same for every driver.
  A fence is a list of semaphores. A buffer view is a buffer plus shape and type.
- CPU and CUDA each have their own driver, device, command buffer and semaphore.
  The CPU uses the general allocator of IREE, CUDA has its own.

## See it yourself

```bash
cd ~/iree/runtime/src/iree
grep -oE '"[a-z_]+\.[a-z_.0-9]+"' modules/hal/exports.inl      # list 1
sed -n '/iree_hal_device_vtable_t {/,/^}/p' hal/device.h        # one interface
```

Back to the [plan](README.md).
