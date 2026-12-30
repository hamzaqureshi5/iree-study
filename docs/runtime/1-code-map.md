# The runtime source folders

Everything is in `~/iree/runtime/src/iree/`. For `small` only the folders with a ⭐ matter.

```
runtime/src/iree/
├── tooling/          ⭐ helpers for iree-run-module: flags, printing results
├── vm/               ⭐ runs the bytecode
│   └── bytecode/        reads the .vmfb and runs the instructions like vm.call @hal.*
├── modules/          ⭐ modules that offer functions to the VM
│   └── hal/             the 60 hal.* functions
├── hal/              ⭐ the common device interface
│   ├── drivers/         one folder for each kind of device
│   │   ├── local_task/     CPU with many threads
│   │   └── cuda/           NVIDIA GPU
│   ├── local/        ⭐ shared by the CPU drivers: loads the ELF kernel
│   ├── utils/           shared by several drivers (CUDA uses it too)
│   └── memory/          memory pools
├── task/             ⭐ the worker threads for the CPU
├── async/               waiting and files, without blocking a thread
├── base/                basics: status, strings, memory, threads
├── runtime/             a simpler API for your own program, with demos
└── io/ schemas/ builtins/ tokenizer/ testing/       skip for now
```

They match the picture from top to bottom:
`tooling` → `vm` → `modules/hal` → `hal` → `hal/drivers` → `task`.

## Where the code is

All paths are in `~/iree/runtime/src/iree/`.

| Step | CPU | CUDA |
|---|---|---|
| R1 | `vm/bytecode/archive.c`, `module.c`, `verifier.c` | same |
| R2 | `hal/drivers/local_task/task_device.c` | `hal/drivers/cuda/cuda_driver.c`, `cuda_device.c` |
| R3 | `vm/context.c` | same |
| R4, R5 | `vm/invocation.c`, `vm/bytecode/dispatch.c`, `modules/hal/module.c` | same |
| R6 | `hal/drivers/local_task/task_queue.c`, `task/` | `hal/utils/deferred_work_queue.c`, `stream_command_buffer.c` (`cuLaunchKernel`) |
| R7 | `hal/drivers/local_task/block_processor.c`: `iree_hal_cmd_execute_dispatch_tile` | runs on the GPU |

## What to look for

| Step | File | Function |
|---|---|---|
| start | `tooling/run_module.c` | `iree_tooling_run_function` |
| R1 | `vm/bytecode/module.c` | `iree_vm_bytecode_module_create` |
| R2 | `hal/drivers/local_task/task_device.c` | `iree_hal_task_device_create` |
| R3 | `vm/context.c` | `iree_vm_context_resolve_module_imports` |
| R4, R5 | `vm/bytecode/dispatch.c` | the loop that runs each instruction |
| `hal.*` calls | `modules/hal/module.c` | one function for each call |
| R6 | `hal/drivers/local_task/task_queue.c` | the biggest file, read it last |
| R7 | `hal/drivers/local_task/block_processor.c` | `iree_hal_cmd_execute_dispatch_tile` |

## How to read the files

| File | Meaning |
|---|---|
| `*.h` | the interface, with good comments. **Read this first** |
| `*.c` | the code |
| `api.h` | includes all public headers of a folder |
| `*_test.cc` | tests, which are also small usage examples |
| `cts/` | tests that every driver must pass |
| `BUILD.bazel`, `CMakeLists.txt` | build files, skip |

Function names tell you the folder: `iree_vm_context_create...` is in `vm/context.c`,
and `iree_hal_cuda_...` is in `hal/drivers/cuda/`.

## Where to start

1. `tooling/run_module.c`: the whole run in one file
2. `modules/hal/exports.inl`: the list of all `hal.*` functions
3. `hal/README.md`: IREE's own introduction to the HAL

Back to the [plan](README.md).
