# How to read `runtime.log` (small)

```
[module@1+000000EA]  %r0 = vm.call @hal.fence.create(%r2(!hal.device/0x591dd7396ec0), %i14(0))
```

- `module@1` is the function number, `+000000EA` is the position in the bytecode.
- `%i14(0)` is a number register, with its value in brackets.
- `%r2(!hal.device/0x59...)` is a reference register, with the type and address of the object.

The function names in the log are confusing:

| In the log | Real function |
|---|---|
| `module@2` | `@__init` |
| `module.__init` | `@__main_memoize_apply` (the log shows the wrong name) |
| `module@1` | `@main` |

`@__init` stores its objects in globals, and `@main` loads them again:
`.refs[0]` is the device, `.refs[1]` the kernel, `.refs[2]` the command buffer.

## The HAL calls in `@__init`

| Call | What happens |
|---|---|
| `hal.devices.count`, `hal.devices.get` | finds the device |
| `hal.device.query.i64` | checks the device type and the kernel format (1 = yes) |
| `hal.executable.create` | loads the kernel binary |
| `hal.command_buffer.create`, `dispatch`, `execution_barrier`, `finalize` | records the work, runs nothing yet |

## The HAL calls in `@main`

| Call | What happens |
|---|---|
| `hal.buffer_view.assert`, `hal.buffer.assert` | checks the input |
| `hal.device.queue.alloca` | asks for the output buffer, signals fence 1 |
| `hal.device.queue.execute.indirect` | waits for fence 1, runs the kernel, signals fence 2 |
| `hal.fence.await` | waits for fence 2 (0 = OK) |
| `hal.buffer_view.create` | adds shape and type to the output |

Back to the [plan](README.md).
