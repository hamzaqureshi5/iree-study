# VM calls and VM operations

`vm.*` operations are the instructions of a small virtual machine, a CPU made in software.
`iree-compile` turns `@main` into these instructions, and the runtime runs them one by one.

## `vm.call`

It runs a function and gives back its result:

```
%ref_4 = vm.call @hal.fence.create(%__device_0, %zero)
result   instruction   function         inputs
```

| Function | Example | Where the code is |
|---|---|---|
| inside the model | `@__main_memoize_apply` | more VM instructions |
| outside the model | `@hal.fence.create` | C code in the HAL module |

Outside functions are declared with `vm.import`. When the model is loaded, each import is connected to its C function.

| Form | Meaning | Lines in `small` that call `hal` |
|---|---|---|
| `vm.call` | fixed number of arguments | 16 |
| `vm.call.variadic` | the number of arguments can vary | 4 |
| `vm.call.variadic.yieldable` | same, and the function may pause | 1 (`hal.fence.await`) |

## How many functions can be called?

The VM has no fixed list. Each module offers its own functions:

| Module | Functions | For |
|---|---|---|
| `hal` | 60 | devices, buffers, command buffers, fences |
| `vmvx` | 32 | simple kernels without machine code |
| `hal_inline` | 15 | a small HAL without a queue |
| `hal_loader` | 4 | loads kernels for `hal_inline` |
| `io_parameters` | 3 | model weights from a separate file |

`small` uses 18 of the 60 `hal` functions, `mnist` uses 24.

## The other operations

| Group | Operations |
|---|---|
| Constants | `vm.const.i32`, `vm.const.i64`, `vm.const.ref.zero` |
| Globals | `vm.global.load.ref`, `vm.global.store.ref` |
| Fixed data | `vm.rodata`, `vm.const.ref.rodata` |
| Math | `vm.add.i64`, `vm.and.i32` |
| Compare, choose | `vm.cmp.eq.i64`, `vm.select.i32` |
| Control flow | `vm.br`, `vm.cond_br`, `vm.return`, `vm.fail` |
| Structure | `vm.module`, `vm.func`, `vm.import`, `vm.export` |

`vm.ref` is a **type**, not an instruction: a reference to an object, such as a buffer or a fence.

## Why `vm.add`, `vm.cmp` and `vm.br`?

`vm.call` can't decide what to run next, or how often. The VM has no `for` or `if`, so they are built from these three.

**A loop in `@__init`** finds the right device:

```
%n = vm.call @hal.devices.count()
     vm.br ^loop(0, null)
^loop(%i, %device):
     vm.cmp.nz.ref %device                  found one already?
     vm.cmp.lt.i64.s %i, %n                 i < count ?
     vm.cond_br ..., ^body, ^done
^body:
     vm.call @hal.devices.get(%i)
     vm.call @hal.device.query.i64(...)     is it the right type?
     %next = vm.add.i64 %i, 1
     vm.br ^loop(%next, ...)
```

**A decision in `@main`** checks if the kernel worked:

```
%status = ... @hal.fence.await(...)
vm.cond_br %status, ^error, ^ok             0 means OK
```

The code is shortened. The real loop is in `out/small/cpu/phases/small.12.vm.mlir`, lines 103 to 136.

**This is not the model's math.** `vm.add` works on one integer, such as a loop counter.
The matmul is in the kernel, which the driver runs.

Back to the [roadmap](roadmap.md).
