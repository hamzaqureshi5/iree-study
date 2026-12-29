
Yes, you can jump to HAL now. You know enough stream for it. Here is the full path from stream to runtime, using your small model on CUDA.

The whole flow

┌─────────────────────────────┬────────────┬─────────────────────────────────────────┐
│       File in phases/       │   Stage    │             What it decides             │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 6.flow                      │ flow       │ which kernels exist                     │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 7.stream                    │ stream     │ when they run, and what memory they use │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 8.executable-sources        │ HAL starts │ which device each kernel is for         │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 9.executable-configurations │ codegen    │ tile sizes and workgroup size           │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 10.executable-targets       │ codegen    │ the kernel as low-level GPU code        │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 11.hal                      │ HAL        │ the host code as device calls           │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ 12.vm                       │ VM         │ the host code as simple instructions    │
├─────────────────────────────┼────────────┼─────────────────────────────────────────┤
│ model.vmfb                  │ output     │ the file you run                        │
└─────────────────────────────┴────────────┴─────────────────────────────────────────┘

After stream, the program splits into two paths:

              ┌─ kernel code:  8 → 9 → 10 → GPU binary ─┐
7.stream ─────┤                                         ├─→ model.vmfb → runtime
              └─ host code:    8 → 11 → 12 → VM code ───┘

Path 1: the kernel (8, 9, 10)

Phase 8: choose the target. stream.executable becomes hal.executable, with a variant for cuda-nvptx-fb. The math is still linalg.matmul.

Phase 9: choose how to split the work.
mlir
workgroup_size = [32, 1, 1]                      // 32 threads in one workgroup
workgroup = [1, 32, 0], reduction = [0, 0, 4]    // tile sizes

Phase 10: generate GPU code. linalg.matmul is gone:
mlir
llvm.load  → vector<4xf32>            // read 4 inputs
llvm.fmul                             // multiply by the weights
llvm.intr.vector.reduce.fadd          // sum, starting from 0.5
llvm.intr.maximum                     // relu
llvm.store                            // write the result
hal.return %c1, %c1, %c1              // workgroup count = 1 x 1 x 1
The count() placeholder from flow finally has its number: one workgroup is enough for an output of 2 values.

Path 2: the host code (11, 12)

Phase 11: stream ops become HAL ops.

┌────────────────────────┬─────────────────────────────────────────────────────────────┐
│         Stream         │                             HAL                             │
├────────────────────────┼─────────────────────────────────────────────────────────────┤
│ !stream.resource       │ !hal.buffer                                                 │
├────────────────────────┼─────────────────────────────────────────────────────────────┤
│ !stream.timepoint      │ !hal.fence                                                  │
├────────────────────────┼─────────────────────────────────────────────────────────────┤
│ stream.resource.alloca │ hal.device.queue.alloca                                     │
├────────────────────────┼─────────────────────────────────────────────────────────────┤
│ stream.cmd.execute     │ a hal.command_buffer plus hal.device.queue.execute.indirect │
├────────────────────────┼─────────────────────────────────────────────────────────────┤
│ stream.cmd.dispatch    │ hal.command_buffer.dispatch                                 │
├────────────────────────┼─────────────────────────────────────────────────────────────┤
│ stream.timepoint.await │ hal.fence.await                                             │
└────────────────────────┴─────────────────────────────────────────────────────────────┘

The new idea is the command buffer: a recorded list of device work. Here it's recorded once at startup and reused on every call. Only the buffers are filled in at each call, which is why the op is called indirect.

Phase 12: HAL ops become VM calls. For example, hal.fence.await becomes vm.call @hal.fence.await. The VM is a small interpreter inside IREE that runs the host code on the CPU. It does no matmul, it only makes the calls.

Runtime: what really happens

This is the order in your runtime.log:

Startup (once)
  1. hal.devices.get                    find the GPU
  2. hal.executable.create              load the kernel (1860 bytes)
  3. hal.command_buffer.create          start recording
  4. hal.command_buffer.dispatch        record "run the kernel, 1x1x1 workgroups"
  5. hal.command_buffer.finalize        stop recording

Each call of @main
  6. hal.device.queue.alloca            allocate 8 bytes for the output
  7. hal.device.queue.execute.indirect  send the command buffer to the GPU
  8. hal.fence.await                    wait until it is finished
  9. hal.buffer_view.create             add shape 1x2xf32 to the output

Result: 1x2xf32=[30.5 0]

Check the result: 1×1 + 2×2 + 3×3 + 4×4 = 30, and adding 0.5 gives 30.5. The second value is −30 + 0.5 = −29.5, and relu turns it into 0.
