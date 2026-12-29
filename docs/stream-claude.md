# Stream notes from Claude

Short explanations of stream topics, added as we go. For the full pass list, see [stream-passes.md](stream-passes.md).

## Pass 01: `ConvertToStream`

**It translates the whole program from flow ops to stream ops.** Tensors in the host code become resources, which are blocks of memory with a size. The computation (matmul, add, relu) stays the same.

The IR below is from `small` on CUDA, shortened.

### Host code (`@main`)

Before (flow):

```mlir
%0 = hal.tensor.import %arg0 -> tensor<1x4xf32>
%1 = flow.dispatch @main_dispatch_0(%0) -> tensor<1x2xf32>
%2 = hal.tensor.export %1
```

After (stream):

```mlir
hal.buffer_view.assert %arg0 shape([1, 4]) type(f32)              // check the input
%0 = stream.tensor.sizeof tensor<1x4xf32>                         // input size
%1 = stream.tensor.import %arg0 -> !stream.resource<external>{%0}
%2 = stream.async.cast %1       -> !stream.resource<*>{%0}
%3 = stream.tensor.sizeof tensor<1x2xf32>                         // output size
%4 = stream.tensor.dispatch @main_dispatch_0(%2) -> !stream.resource<*>{%3}
%5 = stream.async.cast %4       -> !stream.resource<external>{%3}
%6 = stream.tensor.export %5
```

| New op or type | Meaning |
| --- | --- |
| `!stream.resource<*>{%0}` | Memory of size `%0`, purpose not known yet |
| `stream.tensor.sizeof` | "How many bytes does this tensor need?" The number is filled in later |
| `stream.async.cast` | Changes only the label, between `external` and `*`. Here, no data is copied |
| `hal.buffer_view.assert` | Reports an error if the caller passes the wrong shape or type |

### Kernel code

| Before | After |
| --- | --- |
| `flow.executable` | `stream.executable` |
| The argument is a `dispatch.tensor` | The argument is a `!stream.binding`, meaning a plain buffer |
| Used directly | `stream.binding.subspan %arg0[%c0]` views the buffer as a tensor, starting at byte 0 |

The offset matters later: when several values share one buffer, each one starts at a different byte.

### Why we need it

The device works on memory, not on tensors. This pass changes the question from "which tensors?" to "which memory, and how big?". Later passes fill in the answers.




## Pass 05: `EncodeHostTensors`

**It replaces tensor shapes with byte sizes in the host code.** After it, the dispatch no longer mentions `tensor<1x4xf32>`, only "16 bytes".

Before (file `04`):

```mlir
%0 = stream.tensor.sizeof tensor<1x4xf32>        // how many bytes?
%3 = stream.tensor.sizeof tensor<1x2xf32>        // how many bytes?
%4 = stream.tensor.dispatch @main_dispatch_0(%2)
       : (tensor<1x4xf32> in !stream.resource<*>{%0})
       -> tensor<1x2xf32> in !stream.resource<*>{%3}
```

After (file `05`):

```mlir
%2 = stream.async.dispatch @main_dispatch_0(%1[%c0 to %c16 for %c16])
       : (!stream.resource<*>{%c16})
       -> !stream.resource<*>{%c8}
```

### Three changes

**1. `sizeof` becomes a number.** An `f32` takes 4 bytes.

| Tensor | Calculation | Bytes |
| --- | --- | --- |
| Input `1x4xf32` | 1 × 4 × 4 | `%c16` |
| Output `1x2xf32` | 1 × 2 × 4 | `%c8` |

**2. `stream.tensor.dispatch` becomes `stream.async.dispatch`.** The shapes are gone from the types, leaving only resources and sizes.

**3. The input gets a byte range.** It says which part of the memory the kernel uses. Here it is all of it.

```
%1[%c0 to %c16 for %c16]
    │      │        └── length: 16 bytes
    │      └── end: byte 16
    └── start: byte 0
```

### Why we need it

Later passes plan memory, and memory is measured in bytes. `ScheduleAllocation` needs to know "allocate 8 bytes", and `1x2xf32` doesn't say that directly.

### What doesn't change

- `import` and `export` keep their shapes, because the caller passes in and gets back a real tensor.
- The kernel is untouched. It still needs shapes to do the matmul.
- `resource<*>` is still there. The next pass, `RefineUsage`, replaces the `*`.

If the shape is dynamic, such as `tensor<?x4xf32>`, the size becomes a calculation instead: rows × 16.

## Pass 06: `RefineUsage`


### What does `resource<*>` mean?

**This is some memory, but the compiler hasn't decided what it's for yet.**

```
!stream.resource<*>{%c16}
        │        │    └── size: 16 bytes
        │        └── purpose: not known yet
        └── a block of memory on the device
```


**It replaces every `resource<*>` with the real purpose of that memory.** To do this, it looks at the whole program and checks who creates each resource and who uses it.

### `small`: one kernel

Before (file `05`):

```mlir
%1 = stream.async.cast %0 : !stream.resource<external> -> !stream.resource<*>
%2 = stream.async.dispatch @main_dispatch_0(%1) : (!stream.resource<*>{%c16}) -> !stream.resource<*>{%c8}
%3 = stream.async.cast %2 : !stream.resource<*> -> !stream.resource<external>
```

After (file `06`):

```mlir
%1 = stream.async.dispatch @main_dispatch_0(%0) : (!stream.resource<external>{%c16}) -> !stream.resource<external>{%c8}
```

Two things changed:

- **`*` became `external`**, because the memory is the model's input and output.
- **Both casts are gone.** They only changed the label between `external` and `*`, so they are no longer needed.

### What replaces the `*`

The `RefineUsage` pass looks at who uses the memory, and fills in the purpose:

| Type | Used for | How long it lives |
| --- | --- | --- |
| `external` | Inputs and outputs of the model | Managed together with the caller |
| `transient` | Temporary results between kernels | Only during the call |
| `constant` | Weights | While the model is loaded, never changes |
| `variable` | State kept between calls | While the model is loaded, can change |
| `staging` | Moving data between CPU and device | Short |



### `mnist`: three kernels

Here you can see three different purposes (file `20`):

```mlir
%4 = dispatch_0(input: external, weights: constant, bias: constant) -> transient {512 bytes}
%5 = dispatch_1(%4: transient, weights: constant)                   -> transient {40 bytes}
%6 = dispatch_2(%5: transient)                                      -> external  {40 bytes}
```

| Memory | Who uses it | Purpose |
| --- | --- | --- |
| Input | Comes from the caller | `external` |
| Weights and bias | Loaded once, only read | `constant` |
| `%4`, `%5` | Only the next kernel | `transient` |
| `%6` | Returned to the caller | `external` |

`%5` and `%6` are both 40 bytes, but have different purposes. The size doesn't decide the purpose, the use does.

### How the purpose is decided

The compiler collects every use of the memory, then checks those uses against a fixed list of rules, from top to bottom. The first match wins.

**Step 1: collect the uses.** For each resource, the pass looks backwards (where did it come from?) and forwards (who uses it?). Each answer adds a mark, and one resource can have several:

| What it sees | Mark |
| --- | --- |
| `stream.tensor.import` or `stream.tensor.export` | External |
| Loaded from a constant global (weights) | Constant |
| Loaded from or stored to a global | GlobalRead / GlobalWrite |
| The CPU reads or writes it directly | StagingRead / StagingWrite |
| A kernel reads or writes it | DispatchRead / DispatchWrite |

**Step 2: apply the rules in order.**

| Order | If the marks include... | Purpose |
| --- | --- | --- |
| 1 | Stored in a global and Constant | `constant` |
| 2 | External | `external` |
| 3 | Staging | `staging` |
| 4 | Constant | `constant` |
| 5 | Global, and something writes to it | `variable` |
| 6 | Global, never written | `constant` |
| 7 | None of these | `transient` |

`transient` is the default: if nothing special uses the memory, it is temporary.

**Example from `mnist`:**

| Memory | Marks | Rule | Result |
| --- | --- | --- | --- |
| Input | External, DispatchRead | 2 | `external` |
| Weights | Global, Constant, DispatchRead | 1 | `constant` |
| Layer 1 result | DispatchWrite, DispatchRead | 7 | `transient` |
| Final output | DispatchWrite, External | 2 | `external` |

Both results are written by a kernel. The final one is also exported, and that one mark makes it `external`.

In the source, under `compiler/src/iree/compiler/Dialect/Stream/`: step 1 is in `Analysis/ResourceUsage.cpp`, and step 2 is `convertUsageToLifetime` in `Transforms/RefineUsage.cpp`.

### Why we need it

`ScheduleAllocation` must know the purpose before it can allocate:

- `transient`: can share one buffer, and is freed after the call
- `external`: needs its own memory, because the caller still uses it
- `constant`: already loaded, so nothing to allocate during the call

### What doesn't change

- The sizes, the kernels and their order stay the same.
- No memory is allocated yet. This pass only decides what each memory is for.

## Pass 07: `ScheduleExecution`

**It groups device work into batches, called execute regions.** Each batch is sent to the device in one go, and gives back a timepoint that says when it is finished.

### `small`: one kernel

Before (file `06`):

```mlir
%1 = stream.async.dispatch @main_dispatch_0(%0) -> !stream.resource<external>{%c8}
%2 = stream.tensor.export %1
```

After (file `07`):

```mlir
%results, %result_timepoint = stream.async.execute with(%0 as %arg1) {
  %3 = stream.async.dispatch @main_dispatch_0(%arg1)
  stream.yield %3
} => !stream.timepoint
%1 = stream.timepoint.await %result_timepoint => %results
%2 = stream.tensor.export %1
```

| New op | Meaning |
| --- | --- |
| `stream.async.execute` | One batch of device work |
| `with(%0 as %arg1)` | The memory the batch uses. Inside, it is called `%arg1` |
| `stream.yield` | The results that leave the batch |
| `!stream.timepoint` | A marker for "this batch is finished" |
| `stream.timepoint.await` | Wait for the batch before using its result |

### `mnist`: three kernels, one batch

```mlir
stream.async.execute with(input, weights, bias) {
  %3 = dispatch_0(...)
  %4 = dispatch_1(%3, ...)
  %5 = dispatch_2(%4)
  stream.yield %5
} => !stream.timepoint
```

`%3` and `%4` never leave the batch. Only `%5` is yielded, so the host never sees the temporary results.

### How the batches are decided

The pass puts as much work as it can into one batch. It starts a new batch when:

| Reason | Example |
| --- | --- |
| The work is on another device | Kernel 1 on GPU 0, kernel 2 on GPU 1 |
| The host must do something in between | The CPU reads a result to decide what to run next |
| The code is in another block | The body of a loop or a branch |

The order is always kept: if one batch needs another's result, it waits for that batch's timepoint.

In the source, under `compiler/src/iree/compiler/Dialect/Stream/`: the pass is `Transforms/ScheduleExecution.cpp`, and the grouping is in `Analysis/Partitioning/ReferencePartitioning.cpp`.

### Why we need it

Without batches, the host would submit and wait for every kernel separately. With one batch, it submits once and the device runs through the kernels by itself.

### What doesn't change

- The kernels, sizes and purposes stay the same.
- It doesn't say which kernels run at the same time. `ScheduleConcurrency` does that next.
- No memory is allocated yet.
