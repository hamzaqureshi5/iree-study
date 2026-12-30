# IREE study folder

## Setup

- IREE source in `~/iree`, at commit `28336c8bc0`. Pass names and their order can change in other versions.
- Build it with `./build.sh`. The tools go to `~/iree-build`.
- The pass files of all four models are in `out/`, so you can read them without building IREE.

One script does everything:

```bash
./run.sh small cpu         # models: small, parallel, branch, mnist
./run.sh parallel cuda     # targets: cpu, cuda
```

| Item | Contents |
| --- | --- |
| `docs/` | Guides. Start with `flow.md`, then `flow-passes.md` and `flow-cuda.md`. For stream: `stream-passes.md` and `stream-claude.md`. For HAL: `hal-claude.md`. For the VM: `vm-claude.md`. For the runtime: the folder `runtime/`, start with its `README.md` |
| `models/` | The input models. `mnist` comes from `~/iree/samples/models/` |
| `out/` | Everything `run.sh` generates. Safe to delete, so don't keep notes here. The `.vmfb` files are not in git. |

Each run replaces its own folder, `out/<model>/<target>/`:

| File | Contents |
| --- | --- |
| `phases/` | IR after each of the 12 compiler phases |
| `passes/` | IR after each pass that changed it, for phases 5, 6, 7 and 8, and phases 11 and 12 for `small` and `mnist`. A ⭐ in the file name means covered (the list is in `docs/covered.txt`). A 🔑 means important and not covered yet. 💤 means it changed nothing in this model. 💻 / 🎮 mean only for CPU / only for CUDA. ❓ means I have a question (the list is in `docs/questions.txt`). A 🌐 means a global pass, the same all over IREE (the list is in `docs/global-passes.txt`). The top says what the pass does and why (edit in `docs/pass-comments.txt`). The end has a small before/after example (edit in `docs/pass-examples.txt`) |
| `runtime.log` | Every step the runtime executed, plus memory statistics |
| `result.txt` | The model's output |
| `model.vmfb` | The compiled model |

Large weights are shown as `...` in the IR files.
