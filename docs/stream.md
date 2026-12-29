Stream in one line

Flow says which kernels exist and who needs whose result. Stream decides when each one runs and what memory it uses.

What changes from flow to stream

┌───────────────────────────────────────┬────────────────────────────────────────────────────────────┐
│                 Flow                  │                           Stream                           │
├───────────────────────────────────────┼────────────────────────────────────────────────────────────┤
│ tensor<1x4xf32>: a value with a shape │ !stream.resource<external>{%c16}: 16 bytes of memory       │
├───────────────────────────────────────┼────────────────────────────────────────────────────────────┤
│ flow.dispatch returns a new tensor    │ stream.cmd.dispatch writes into memory that already exists │
├───────────────────────────────────────┼────────────────────────────────────────────────────────────┤
│ order is implied by who uses %1       │ order is explicit, using timepoints                        │
└───────────────────────────────────────┴────────────────────────────────────────────────────────────┘

Here is your small model in stream, shortened:

mlir
%0 = stream.tensor.import %arg0 -> !stream.resource<external>{16 bytes}      // input: 4 floats
%result, %ready = stream.resource.alloca -> {8 bytes} => !stream.timepoint   // output: 2 floats
%done = stream.cmd.execute await(%ready) => with(%0, %result) {
  stream.cmd.dispatch @main_dispatch_0::@... {
    ro %0[0 for 16],                                                         // read 16 bytes
    wo %result[0 for 8]                                                      // write 8 bytes
  }
} => !stream.timepoint
%2 = stream.timepoint.await %done => %result                                 // wait until finished

Three new ideas to learn

1. Resource: a block of memory with a size in bytes. Its type also says what it's for: external (inputs and outputs), transient (temporary), constant (weights) or variable (state kept between calls).
2. Timepoint: a marker for "this work is finished". Other work can wait for it. On CUDA, this is how kernels wait for each other without the CPU stopping in between.
3. Execute region (stream.cmd.execute): a batch of work that is sent to the device together.

Check yourself: why is the output 8 bytes and the input 16?


pass 1 

in 
    %0 = hal.tensor.import %arg0 "input0" : !hal.buffer_view -> tensor<1x4xf32>
out :
    %0 = stream.tensor.sizeof on(#hal.device.affinity<@__device_0>) tensor<1x4xf32> : index
    %1 = stream.tensor.import on(#hal.device.affinity<@__device_0>) %arg0 : !hal.buffer_view -> tensor<1x4xf32> in !stream.resource<external>{%0}
    %2 = stream.async.cast on(#hal.device.affinity<@__device_0>) %1 : !stream.resource<external>{%0} -> !stream.resource<*>{%0}

flow.operator to stream.operator

pass 5 EncodeHostTensorPass

Three changes

1. sizeof becomes a number

┌────────────────┬─────────────┬───────┐
│     Tensor     │ Calculation │ Bytes │
├────────────────┼─────────────┼───────┤
│ input 1x4xf32  │ 1 × 4 × 4   │ %c16  │
├────────────────┼─────────────┼───────┤
│ output 1x2xf32 │ 1 × 2 × 4   │ %c8   │
└────────────────┴─────────────┴───────┘

An f32 takes 4 bytes.

2. stream.tensor.dispatch becomes stream.async.dispatch. The shapes are gone from the types, leaving only resources and sizes.

3. The input gets a byte range:
%1[%c0 to %c16 for %c16]
    │      │        └── length: 16 bytes
    │      └── end: byte 16
    └── start: byte 0
This says which part of the memory the kernel uses. Here it's all of it.

Why we need it

Later passes plan memory, and memory is measured in bytes. For example, ScheduleAllocation needs to know "allocate 8 bytes", and 1x2xf32 doesn't say that directly.




and 

