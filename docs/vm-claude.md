# Understanding the IREE VM (phase 12)

**The VM phase turns the host code into simple instructions, and every HAL op into a function call.** The kernel is already finished and does not change.

A VM (virtual machine) is a program that reads instructions one by one and runs them. IREE's runtime has one. It runs the host code on the CPU.

## Mental map of the final VM file

This is how `small.12.vm.mlir` is built. The line numbers are the same on CPU and CUDA.

```
vm.module @module {
│
│  DATA
│
├─ 1. GLOBALS       vm.global.ref                         lines 3-5
│     @__device_0                                         the device
│     @__device_0_executable_0_...                        the loaded kernel
│     @__main_memoize_result_0_device_0                   the recorded command buffer
│     (all empty until @__init fills them)
│
├─ 2. READ-ONLY DATA   vm.rodata                          lines 6-11, 52-53
│     @main_dispatch_0_embedded_elf_x86_64                THE KERNEL BINARY
│     @_utf8_...                                          short texts: "local*", "input0", kernel name
│
│  FUNCTIONS FROM THE RUNTIME
│
├─ 3. IMPORTS       vm.import @hal.*                      lines 34-51
│     hal.devices.get, hal.executable.create,
│     hal.device.queue.alloca, hal.fence.await ...        18 functions, only their names and types
│
│  OUR FUNCTIONS
│
├─ 4. @__init       startup, runs once                    lines 93-163
│     find the device         → store in global
│     load the kernel         → store in global
│     call @__main_memoize_apply → store in global
│
├─ 5. @__main_memoize_apply   called by @__init           lines 12-33
│     create, dispatch, barrier, finalize
│
├─ 6. @main         runs on every call                    lines 54-90
│     check input → alloca → execute → await → return
│
│  WHAT CAN BE CALLED FROM OUTSIDE
│
└─ 7. EXPORTS       vm.export @main, @__init              lines 91-92
}
```

## From HAL to VM

| HAL file (phase 11) | VM file (phase 12) |
| --- | --- |
| `util.global` | `vm.global.ref` |
| All `util.initializer` blocks | One function, `@__init` |
| `hal.executable.binary` | `vm.rodata`, the same bytes |
| `util.func` | `vm.func` |
| `util.func public` | `vm.func`, plus a `vm.export` |
| A HAL op, such as `hal.fence.await` | `vm.call @hal.fence.await`, plus one `vm.import` |
| Readable names, such as `hal.element_type<f32>` | Plain numbers, such as `553648160` |

## Three things to remember

1. **Import, function, export.** Imports are what we use from the runtime. Functions are our own code. Exports are what others can call.
2. **The VM only gives orders.** It calls `hal.*` functions. The real math is in the kernel binary, which is only data here.
3. **Order at runtime:** `@__init` runs once when the module is loaded, then `@main` runs on every call.

```
load model.vmfb ──▶ @__init ──▶ @__main_memoize_apply
call the model  ──▶ @main ──▶ hal.* functions ──▶ device runs the kernel
```

## In a bigger model

`mnist` has the same map, with these differences:

- `vm.rodata @_const`: all the weights, 407,040 bytes.
- One more global, for the buffer with the weights. `@__init` loads them.
- More imports, for example `hal.device.queue.read` to load the weights, and `hal.device.queue.dealloca` to free temporary memory.
- The function is called `@predict`, not `@main`.
