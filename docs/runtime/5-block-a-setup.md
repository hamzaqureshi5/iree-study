# Block A: setup (R1, R2, R3)

At the end of this block we have one object, the **VM context**. It holds the program and
the HAL module, connected to each other.

```
model.vmfb ──R1──▶ VM module "module" ─┐
                                       ├──R3──▶ VM context
--device   ──R2──▶ device ▶ HAL module ┘
```

## R1 Load file

- In: `--module=model.vmfb`. Out: a VM module.
- The runtime checks the file first, then keeps the bytecode, the rodata and the lists of imports and exports.
- Nothing runs yet, and the kernel is still only bytes.
- A wrong file fails here: `loading bytecode module at 'models/small.mlir'`.

## R2 Device

- In: `--device=local-task` or `--device=cuda`. Out: a device, inside a HAL module.
- It comes after R1, because the file says what it needs: `Module Dependencies: hal, version >= 7`.
- A **driver** knows one kind of device. A **device** is one opened CPU or GPU.
- The **HAL module** offers the `hal.*` functions to the VM and holds the device.
- A wrong name fails here: `no driver 'nothing' registered`.

| | CPU | CUDA |
|---|---|---|
| Driver | `local-task` | `cuda` |
| Creates | queues, worker threads, kernel loaders, memory pools | a CUDA context and streams |
| First calls | normal C code | `cuInit`, `cuDeviceGet`, `cuDevicePrimaryCtxRetain`, `cuStreamCreate` |

## R3 Link

- In: both modules. Out: the VM context.
- For each of the 18 imports, the runtime finds the function with that name in the HAL module
  and checks that arguments and results match.
- Each module also gets its **state**: the place for its globals. For `small` that is 3 references
  (device, executable, command buffer). They are still empty.
- `@__init` (R4) runs right after this, still inside `iree_vm_context_create`.

## Words to know

| Word | Meaning |
|---|---|
| VM module | the loaded program: bytecode, data, imports, exports |
| Driver | code that knows one kind of device |
| Device | one opened CPU or GPU |
| HAL module | offers the `hal.*` functions to the VM and holds the device |
| VM context | all modules connected, plus their globals |

## Try it: break each step

The error message tells you which step failed.

```bash
cd ~/iree-study; T=~/iree-build/tools; A="--function=main --input=1x4xf32=1,2,3,4"

# R1 fails: this is not a .vmfb file
$T/iree-run-module --module=models/small.mlir --device=local-task $A

# R2 fails: there is no such driver
$T/iree-run-module --module=out/small/cpu/model.vmfb --device=nothing $A

# R1 to R3 work, R4 fails: a CUDA file on a CPU device
$T/iree-run-module --module=out/small/cuda/model.vmfb --device=local-task $A

# everything works: 1x2xf32=[30.5 0]
$T/iree-run-module --module=out/small/cpu/model.vmfb --device=local-task $A
```

| Step | Error |
|---|---|
| R1 | `loading bytecode module at 'models/small.mlir'` |
| R2 | `no driver 'nothing' registered` |
| R4 | `HAL device __device_0 not found or unavailable` |

The last one loads and links fine, because the imports are the same on CPU and CUDA.
Only `@__init` notices the problem, because it searches for the device.

Back to the [plan](README.md).
