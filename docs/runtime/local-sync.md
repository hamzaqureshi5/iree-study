# `local_sync`: the simplest driver

A CPU driver without worker threads: **the thread that calls `queue_execute` also runs the kernel**.
It is in `~/iree/runtime/src/iree/hal/drivers/local_sync/`. Line numbers are for IREE commit `28336c8bc0`.

Try it from the study folder. The CPU model works without compiling it again:

```bash
~/iree-build/tools/iree-run-module --module=out/small/cpu/model.vmfb \
  --device=local-sync --function=main --input=1x4xf32=1,2,3,4
# 1x2xf32=[30.5 0]
```

## Wait, run, signal

`iree_hal_sync_device_queue_execute` (`sync_device.c:1625`), without the profiling part:

```
queue_op_begin(wait_semaphores)        1. WAIT     block until the inputs are ready
apply_deferred_command_buffer(...)     2. RUN      run every command in the list
queue_op_end(signal_semaphores)        3. SIGNAL   tell others "finished"
```

## How the list runs

`@__init` only stores the commands. Each `@main` call replays them:

```
stored list: dispatch @kernel(slot 0, slot 1)
      |  fill the slots with the real buffers
      v
iree_hal_inline_command_buffer_dispatch            hal/local/inline_command_buffer.c:451
      v
iree_hal_local_executable_issue_dispatch_inline    hal/local/local_executable.c:78
      v
for z:  for y:  for x:   call kernel(x, y, z)
```

This is where workgroups become real on the CPU: three nested loops over the workgroup count,
with one kernel call in each step.

## Compared with `local_task`

| | `local_sync` | `local_task` |
|---|---|---|
| Wait | the calling thread blocks | a callback continues the work later |
| Workgroups | one after another | shared between worker threads |
| When `queue_execute` returns | the kernel **has finished** | the kernel may still be running |
| Code for wait, run, signal | a few short functions | `task_queue.c`, 4,014 lines |

Back to the [roadmap](roadmap.md).
