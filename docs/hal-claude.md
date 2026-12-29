# Understanding IREE HAL (phases 8 and 11)

**HAL turns the plan made by stream into real device calls.** Stream says "run this batch after that one, with this memory". HAL says which runtime functions do it.

HAL means Hardware Abstraction Layer. It is one set of objects that every device implements: CPU, CUDA, Vulkan and others. So the host code looks the same for all of them.

The examples use the `small` model: `relu(input x weights + bias)`, with a `1x4` input and a `1x2` output. IR is shortened for reading.

**Contents**

1. [Key terms](#1-key-terms)
2. [Where HAL sits](#2-where-hal-sits)
3. [Phase 8: prepare the kernel for a target](#3-phase-8-prepare-the-kernel-for-a-target)
4. [Phase 11: the host code becomes device calls](#4-phase-11-the-host-code-becomes-device-calls)
5. [`@main` line by line](#5-main-line-by-line)
6. [Record and execute](#6-record-and-execute)
7. [The kernel binary](#7-the-kernel-binary)
8. [What happens at runtime](#8-what-happens-at-runtime)
9. [CPU and CUDA compared](#9-cpu-and-cuda-compared)
10. [How many passes there are](#10-how-many-passes-there-are)
11. [Easy to mix up](#11-easy-to-mix-up)
12. [Questions and answers](#12-questions-and-answers)
13. [Mental map of the final HAL file](#13-mental-map-of-the-final-hal-file)

## 1. Key terms

| Term | Meaning |
| --- | --- |
| Device (`!hal.device`) | The CPU worker threads or a GPU |
| Buffer (`!hal.buffer`) | Plain memory: a number of bytes |
| Buffer view (`!hal.buffer_view`) | A buffer plus a shape and a type. The caller of the model uses these |
| Executable (`!hal.executable`) | A loaded kernel library, ready to use |
| Variant | The kernel compiled for one target, such as `@cuda_nvptx_fb` |
| Binding | A numbered slot where a buffer is connected to a kernel |
| Command buffer (`!hal.command_buffer`) | A list of device work. It is written first and run later |
| Queue | Where the host sends work. The device takes it from there |
| Fence (`!hal.fence`) | A signal for "this work is finished". The HAL version of a timepoint |
| Initializer (`util.initializer`) | Code that runs once, at startup |

## 2. Where HAL sits

After stream, the program splits into two paths:

```
              ┌─ kernel code:  8 → 9 → 10 → 11 (binary) ─┐
7.stream ─────┤                                          ├─→ model.vmfb → runtime
              └─ host code:    8 → 11 → 12 (VM code) ────┘
```

| Phase | What it does | Changes |
| --- | --- | --- |
| **8 Executable sources** | Prepares each kernel for a target | kernel |
| 9 Executable configurations | Chooses tile sizes, workgroup size and codegen pipeline | kernel |
| 10 Executable targets | Tiles, vectorizes and lowers the kernel to LLVM | kernel |
| **11 HAL** | Turns stream ops into device calls, and makes the kernel binary | host code, then kernel |
| 12 VM | Turns the host code into simple VM instructions | host code |

Phases 9 and 10 are codegen, which is a topic of its own. For HAL it is enough to know that they produce the finished kernel.

**Kernel and host code**

| | Kernel | Host code |
| --- | --- | --- |
| Runs on | the device | the CPU, in IREE's VM |
| Job | matmul, add, relu | load the kernel, allocate memory, launch, wait |
| Does math on the data | yes | no |

## 3. Phase 8: prepare the kernel for a target

There is one pass to learn: **`MaterializeInterfaces`**.

Before (phase 7):

```mlir
stream.executable @main_dispatch_0 {                    // no target yet
  func.func @kernel(%arg0: !stream.binding, %arg1: !stream.binding) {
    %in  = stream.binding.subspan %arg0[0]
    %out = stream.binding.subspan %arg1[0]
    matmul, add, relu
  }
}
```

After (phase 8):

```mlir
hal.executable @main_dispatch_0 {
  hal.executable.variant @embedded_elf_x86_64 {         // the target
    func.func @kernel() {                               // no arguments any more
      %in  = hal.interface.binding.subspan binding(0)   // slot 0 = input
      %out = hal.interface.binding.subspan binding(1)   // slot 1 = output
      matmul, add, relu                                 // unchanged
    }
  }
}
```

| Change | Why |
| --- | --- |
| `stream.executable` became `hal.executable` | The kernel now belongs to the device layer |
| A variant was added | CPU and CUDA need different code |
| Arguments became binding numbers | Host and kernel are compiled separately, so they agree on slot numbers |
| A pipeline layout was added | It lists the slots, and says that slot 0 is read only |

`@main` still has stream ops after phase 8. Only the kernel's name changes there, because it now includes the variant.

## 4. Phase 11: the host code becomes device calls

These are the passes to learn, in the order they run. The numbers are the files in `out/small/cpu/passes/11-hal/`.

| File | Pass | In short |
| --- | --- | --- |
| `001` | `ConvertToHAL` | Stream ops become HAL ops |
| `002` | `OutlineMemoizeRegions` | Record the command buffer once, at startup |
| `015` | `MaterializeResourceCaches` | Load the kernel once, at startup |
| `017` | `MemoizeDeviceQueries` | Ask the device each question once |
| `032` | `InitializeDevices` | Find the real device at startup |
| `037` | `SerializeTargetExecutables` | The kernel becomes a binary |

Four of them follow the same idea: **do slow work once at startup, keep the result in a global, and use it on every call.**

### `ConvertToHAL`

**It turns every stream op in the host code into HAL ops, which are real calls into the runtime.**

| Stream | HAL |
| --- | --- |
| `!stream.resource` | `!hal.buffer` |
| `!stream.timepoint` | `!hal.fence` |
| `stream.tensor.import` | `hal.buffer_view.buffer`, plus checks |
| `stream.resource.alloca` | `hal.device.queue.alloca` |
| `stream.cmd.execute` | a `hal.command_buffer`, plus `hal.device.queue.execute.indirect` |
| `stream.cmd.dispatch` | `hal.command_buffer.dispatch` |
| `stream.timepoint.await` | `hal.fence.await` |
| `stream.tensor.export` | `hal.buffer_view.create` |

Before:

```mlir
%in = stream.tensor.import %arg0
%out, %ready = stream.resource.alloca -> {8 bytes}
%done = stream.cmd.execute await(%ready) => with(%in, %out) {
  stream.cmd.dispatch @kernel { ro %in[0 for 16], wo %out[0 for 8] }
}
stream.timepoint.await %done
%result = stream.tensor.export %out
```

After:

```mlir
%in  = hal.buffer_view.buffer %arg0
%out = hal.device.queue.alloca signal(%fence) {8 bytes}
%cmd = hal.device.memoize {                      // record the work
  %c = hal.command_buffer.create
  hal.command_buffer.dispatch %c, @kernel, workgroups(1, 1, 1)
  hal.command_buffer.finalize %c
}
hal.device.queue.execute.indirect wait(%fence) signal(%fence_5) commands(%cmd) bindings(%in, %out)
hal.fence.await %fence_5
%result = hal.buffer_view.create %out shape(1, 2) f32
```

One batch became two parts: **record** a command buffer, then **send** it to the queue. The recording is still inside `@main` here. The next pass moves it.

**Why:** the runtime does not know stream ops. It only knows devices, buffers, command buffers and fences.

### `OutlineMemoizeRegions`

**It moves the whole recording of the command buffer out of `@main`, so it happens once at startup.** "Memoize" means: do it once and remember the result.

It creates four parts:

| Part | Job | When it runs |
| --- | --- | --- |
| `@__main_memoize_apply` | Records the command buffer | once, at startup |
| `@__main_memoize_result_0_device_0` | A global that keeps it | – |
| `util.initializer` | Calls `apply` and saves the result | once, at startup |
| `@__main_memoize_lookup` | Gives `@main` the stored one | every call |

```
startup:  initializer → apply (record) → global
@main:    lookup → global → execute
```

`lookup` checks that the device is the one the command buffer was recorded for. With one device this is always true, so later cleanup replaces `lookup` with a simple load of the global.

What `apply` does:

```mlir
%cmd = hal.command_buffer.create device(%arg0) mode("None") bindings(2)     // empty list, 2 slots
%exe = hal.executable.lookup executable(@main_dispatch_0)                   // the loaded kernel library
%function_id = hal.executable.lookup.function target(%exe) function(...)    // which kernel in it
hal.command_buffer.dispatch %cmd target(%exe)[%function_id] workgroups([1, 1, 1]) bindings([
  (0)[0, 16],                                                               // slot 0, offset 0, 16 bytes
  (1)[0, 8]                                                                 // slot 1, offset 0, 8 bytes
])
hal.command_buffer.execution_barrier %cmd                                   // later work waits for earlier work
hal.command_buffer.finalize %cmd                                            // the list is closed
```

`mode("None")` means no special mode, so the command buffer can be used many times.

### `MaterializeResourceCaches`

**It loads the kernel once at startup and keeps it in a global.**

Before:

```mlir
%exe = hal.executable.lookup executable(@main_dispatch_0)     // "give me this kernel"
```

After:

```mlir
util.global @__device_0_executable_0_main_dispatch_0 : !hal.executable
util.initializer {
  if the device can run "embedded-elf-x86_64" {
    %executable = hal.executable.create target(@main_dispatch_0::@embedded_elf_x86_64)
  } else {
    error "HAL device does not support any variant of executable main_dispatch_0"
  }
  util.global.store %executable, @__device_0_executable_0_main_dispatch_0
}
%exe = util.global.load @__device_0_executable_0_main_dispatch_0
```

**Why**

- Loading is slow. On CPU the ELF library is loaded into memory. On CUDA the driver compiles the PTX for the GPU.
- A `.vmfb` can hold several variants. This code picks the one the device can run.
- If none fits, it stops at startup with a clear error.

### `MemoizeDeviceQueries`

**It asks the device each question once at startup, and keeps the answer in a global.**

The compiler does not know the exact machine, so the program asks the device itself, for example "can you run `embedded-elf-x86_64` kernels?". This is a device query. The answer never changes while the program runs, so one query is enough.

```mlir
// before
%ok, %value = hal.device.query %device key("hal.executable.format" :: "embedded-elf-x86_64")
// after: the query is in a util.initializer, and this place loads the answer
%value = util.global.load @__device_0_query_0_hal_executable_format_embedded_elf_x86_64
```

### `InitializeDevices`

**It adds the startup code that finds a real device.**

| | Example | Known when |
| --- | --- | --- |
| Description | "a local CPU that can run `embedded-elf-x86_64`" | compiling |
| Real device | `--device=local-task` | running |

Before, `@__device_0` is only a description. After, it holds a real device, found by a loop:

```mlir
util.initializer {
  for each device from hal.devices.get:
    check 1: hal.device.query "hal.device.id"         :: "local*"                // "cuda" on CUDA
    check 2: hal.device.query "hal.executable.format" :: "embedded-elf-x86_64"   // "cuda-nvptx-fb" on CUDA
  if none was found: error "HAL device not found or unavailable"
  util.global.store %found, @__device_0
}
```

The first device that passes both checks is used.

In the final file this loop is spread over the blocks `^bb1` to `^bb7`, because `SCFToControlFlow` turns loops and ifs into jumps.

### `SerializeTargetExecutables`

**It compiles the kernel to its final binary.** See [section 7](#7-the-kernel-binary).

### Smaller passes

| Pass | What it does |
| --- | --- |
| `ResolveTopologyQueries` | Decides which kind of memory a buffer uses, because the target device is already known |
| `LLVMCPULinkExecutables`, `LLVMGPULinkExecutables` | Put all kernels into one library. Only in models with several kernels, such as `mnist` |
| `LinkAllExecutables`, `LinkTargetExecutables`, `SerializeAllExecutables` | Outer steps that only start the passes above |
| `Canonicalizer`, `CSE`, `SimplifyGlobalAccesses`, `ApplyPatterns`, `FoldGlobals`, `IPO` | Cleanup. Skip them |

## 5. `@main` line by line

This is `@main` at the end of phase 11. For `small` it is the same on CPU and CUDA.

**Step 0: setup**

```mlir
%device = util.global.load @__device_0                        // found at startup
%cmd    = util.global.load @__main_memoize_result_0_device_0  // recorded at startup
```

**Step 1: get the input**

```mlir
hal.buffer_view.assert %arg0 shape([1, 4]) type(f32)     // is it a 1x4 f32 tensor?
%buffer    = hal.buffer_view.buffer %arg0                // take the plain memory
%allocator = hal.device.allocator %device
hal.buffer.assert %buffer allocator(%allocator) minimum_length(16)    // can the device use it?
```

No data is copied here.

**Step 2: allocate the output**

```mlir
%fence  = hal.fence.create
%output = hal.device.queue.alloca wait(null) signal(%fence) {8 bytes}
```

`wait(null)` means start immediately. `signal(%fence)` marks the fence when the memory is ready.

**Step 3: run the kernel**

```mlir
%fence_0 = hal.fence.create
hal.device.queue.execute.indirect wait(%fence) signal(%fence_0) commands(%cmd) bindings([
  (%buffer)[0, 16],      // slot 0: input
  (%output)[0, 8]        // slot 1: output
])
```

The command buffer has only empty slots. The real buffers are given here, which is why the op is called `indirect`.

**Step 4: wait and return**

```mlir
%status = hal.fence.await until([%fence_0]) timeout_millis(-1)      // -1 = no time limit
util.status.check_ok %status
%view = hal.buffer_view.create buffer(%output)[0, 8] shape([1, 2]) type(f32)
util.return %view
```

**How the fences connect the steps**

```
alloca  ──signals──▶ %fence ──▶ execute ──signals──▶ %fence_0 ──▶ host await
```

## 6. Record and execute

**To record means to write commands into a list, without running them.** The list is the command buffer.

| | Record | Execute |
| --- | --- | --- |
| Op | `hal.command_buffer.*` | `hal.device.queue.execute.indirect` |
| What happens | Commands are written into the list | The device runs the list |
| Is the matmul computed? | no | yes |
| Needs the real input? | no | yes |
| In `small` | once, at startup | on every call |

`hal.command_buffer.dispatch` does not start the kernel. It only adds "start the kernel" to the list.

**Only the command buffer is saved, never the result.** The kernel runs on every call. The same `small` model with three inputs:

| Input | Output |
| --- | --- |
| `1,2,3,4` | `30.5 0` |
| `10,0,0,0` | `10.5 0` |
| `0,0,0,1` | `4.5 0` |

**Fixed and dynamic shapes**

The compiler records at startup only when the recorded work is the same on every call.

| | Fixed shape (`1x4`) | Dynamic shape (`?x4`) |
| --- | --- | --- |
| Recorded | once, at startup | on every call, inside `@main` |
| Mode | `None` (reusable) | `OneShot` (used once) |
| Sent with | `execute.indirect` and `bindings` | `execute`, with the real buffers already recorded |
| Input values can change | yes | yes |
| Input shape can change | no, it is rejected with an error | yes |

With a dynamic shape, the workgroup count depends on the input size, so it cannot be recorded before the call.

## 7. The kernel binary

`SerializeTargetExecutables` replaces the readable kernel with bytes:

```mlir
// before
hal.executable.variant @embedded_elf_x86_64 { llvm.func @kernel { llvm.load, ... } }
// after
hal.executable.binary @embedded_elf_x86_64 <format = "embedded-elf-x86_64", data = ...>
```

The binary is the `data` part. In the saved files it is printed as `dense_resource<__elided__> : vector<1860xi8>`, which means "1860 bytes, not shown".

| | CPU | CUDA |
| --- | --- | --- |
| Made from | LLVM IR → machine code → ELF library | LLVM IR → PTX, packed in a FlatBuffer |
| Contains | Instructions for the CPU | GPU assembly text, plus information about the kernel |
| Ready to run? | yes | The NVIDIA driver compiles it for the GPU when it is loaded |

The PTX of `small`, shortened:

```
.maxntid 32, 1, 1             // 32 threads in a workgroup
mov.u32     %r1, %tid.x;      // which thread am I?
setp.gt.u32 %p1, %r1, 1;      // is my number greater than 1?
@%p1 bra    $L__BB0_2;        // then stop, there is no work for me
mul.rn.f32x2 ...              // multiply by the weights
add.rn.f32   ...              // add, plus 0.5
max.NaN.f32  ...              // relu
st.global.b32 ...             // write 1 output
```

Each thread computes one output. There are only 2 outputs, so 30 of the 32 threads stop immediately.

**The path of the binary**

```
SerializeTargetExecutables → hal.executable.binary → model.vmfb → hal.executable.create → device
        makes it                  holds it            stores it         loads it         runs it
```

## 8. What happens at runtime

These are the HAL calls in `out/small/cpu/runtime.log`, in order.

| | Call | What it does |
| --- | --- | --- |
| **Startup** | `hal.devices.get`, `hal.device.query` | Find the device |
| | `hal.executable.create` | Load the kernel |
| | `hal.command_buffer.create` | Start recording |
| | `hal.command_buffer.dispatch` | Record "run the kernel, 1x1x1 workgroups" |
| | `hal.command_buffer.finalize` | Stop recording |
| **Every call** | `hal.buffer_view.assert`, `hal.buffer.assert` | Check the input |
| | `hal.device.queue.alloca` | Allocate 8 bytes for the output |
| | `hal.device.queue.execute.indirect` | Send the command buffer to the device |
| | `hal.fence.await` | Wait until it is finished |
| | `hal.buffer_view.create` | Add the shape `1x2xf32` |

The result is `30.5 0`: 1x1 + 2x2 + 3x3 + 4x4 = 30, plus 0.5 is 30.5. The second value is -30 + 0.5 = -29.5, and relu turns it into 0.

## 9. CPU and CUDA compared

| | CPU | CUDA |
| --- | --- | --- |
| `@main` in phase 11 (`small`) | same | same |
| Device id | `local*` | `cuda` |
| Variant | `@embedded_elf_x86_64` | `@cuda_nvptx_fb` |
| Binary | ELF, machine code | PTX in a FlatBuffer |
| Who runs the kernel | CPU worker threads | the GPU |

What you learn about HAL on CPU is also true for CUDA. The big difference is in codegen (phases 9 and 10).

## 10. How many passes there are

Different passes in phases 8 to 11, for `small` and `mnist`:

| | CPU | CUDA |
| --- | --- | --- |
| HAL dialect passes (37 are defined) | 25 | 25 |
| Codegen passes | 61 | 93 |
| General passes | 33 | 35 |
| **Total that ran** | **119** | **153** |
| Changed the IR | 60 | 73 |

The `passes/` folders have a file only when a pass changed the IR. These run too, but changed nothing in our models:

- **Set up the device:** `AssignTargetDevices`, `MaterializeTargetDevices`, `ResolveDevicePromises`, `ResolveDeviceAliases`
- **Only check:** `VerifyDevices`, `VerifyInitializationOrder`
- **Nothing to remove:** `ElideRedundantCommands`, `PruneExecutables`

Other HAL passes run only with special options, for debugging or for using your own kernels. `InlineMemoizeRegions` is one of them. It is the opposite of `OutlineMemoizeRegions`: the recording stays in `@main`.

## 11. Easy to mix up

| These look similar | The difference |
| --- | --- |
| `stream.executable` / `stream.cmd.execute` | The kernel code / a batch that launches kernels |
| `hal.executable` / `!hal.executable` | The kernel in the IR / a loaded kernel at runtime |
| `hal.executable.create` / `hal.command_buffer.create` | Load a kernel / open an empty list of work |
| `hal.command_buffer.dispatch` / `queue.execute.indirect` | Write a launch into the list / really run the list |
| Buffer / buffer view | Plain bytes / bytes with a shape and a type |
| Timepoint / fence | The same idea, in stream / in HAL |

## 12. Questions and answers

**If `@main` is called 100 times, how often is the command buffer recorded and executed?**
Recorded once, executed 100 times.

**What could go wrong if `execute` had `wait(null)`?**
The kernel could start before the output memory is ready.

**How many bindings does the first kernel in `mnist` need?**
Three: the input, one buffer that holds both weights and bias, and the output.

**How many `hal.command_buffer.dispatch` ops are in `apply` for `mnist`?**
Three, one for each kernel, with a barrier after each. The barriers keep kernel 1 from starting before kernel 0 is finished.

**How often is `hal.executable.create` called for `mnist`?**
Once. The three kernels are linked into one library, `@mnist_linked`.

**With two identical GPUs, which one is used?**
The first one that passes both checks.

**Why is the host code not a binary, like the kernel?**
It is not finished in phase 11. Phase 12 turns it into VM bytecode, which IREE's runtime reads and runs on the CPU.

## 13. Mental map of the final HAL file

This is how `small.11.hal.mlir` is built, just before the VM phase. The line numbers are the same on CPU and CUDA.

```
module {
│
│  STARTUP: runs once, from top to bottom
│
├─ 1. DEVICE                                              lines 2-46
│     global       @__device_0                            the device
│     initializer  search the devices, store the match
│     global       @__device_0_query_0_...                "can it run our format?"
│     initializer  ask the device, store the answer
│
├─ 2. KERNEL                                              lines 47-71
│     global       @__device_0_executable_0_...           the loaded kernel
│     initializer  hal.executable.create, store it
│     hal.executable @main_dispatch_0                     the binary (only data, does not run here)
│
├─ 3. COMMAND BUFFER                                      lines 72-96
│     func         @__main_memoize_apply                  records: create, dispatch, barrier, finalize
│     global       @__main_memoize_result_0_device_0      the recorded command buffer
│     initializer  call apply, store the result
│
│  EVERY CALL
│
└─ 4. @main                                               lines 97-129
      load      device and command buffer from the globals
      input     check it, take its buffer
      output    queue.alloca            signals fence 1
      run       queue.execute.indirect  waits for fence 1, signals fence 2
      finish    wait for fence 2, return a buffer view
}
```

**One pattern repeats three times.** Parts 1, 2 and 3 are all built like this:

```
util.global        a place to keep something
util.initializer   make it once, and store it there
```

**Each part needs the one before:**

```
device ──▶ kernel ──▶ command buffer ──▶ @main
```

**Which pass made which part**

| Part | Pass |
| --- | --- |
| 1. Device | `InitializeDevices`, `MemoizeDeviceQueries` |
| 2. Kernel | `MaterializeResourceCaches` (loads it), `SerializeTargetExecutables` (makes the binary) |
| 3. Command buffer | `OutlineMemoizeRegions` |
| 4. `@main` | `ConvertToHAL` |

**A bigger model has the same map.** `mnist` has only these differences:

- One more part between 2 and 3: the **weights**. A global holds one buffer with all of them, and an initializer loads it.
- One kernel library, `@mnist_linked`, with three kernels inside. It stands at the top of the file.
- Three dispatches in `apply` instead of one.

**How to read any HAL file:** find `util.func public` first, because that is what runs on every call. Then look up each global it loads, to see how it was made at startup.

## Source code

Under `compiler/src/iree/compiler/Dialect/HAL/`:

| What | Where |
| --- | --- |
| The order of the passes | `Transforms/Passes.cpp` |
| Short descriptions of all passes | `Transforms/Passes.td` |
| One file for each pass | `Transforms/`, for example `Transforms/OutlineMemoizeRegions.cpp` |
| The HAL ops | `IR/HALOps.td` |
