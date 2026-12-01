# Recording D3D12 diagnostics

The capture records one frame's host D3D12 commands and referenced memory.
This build has no replay command. Prefer the process log and DRED light for
crash reports. Captures may contain title assets and stay private.

## Recording

Off unless `JAXE_RECORD` is set. Build with
`cargo build --locked --profile diag -p jaxe --features diagnostics`.

| variable | meaning |
|---|---|
| `JAXE_RECORD=<folder>` | on; the capture goes to `<folder>\capture-<n>` (outside the repository) |
| `JAXE_RECORD_AT=<seconds>` or `f<frame>` | when: seconds after the device was made, or a number of presents. Unset: only the trigger file |
| file `<folder>\go` | when it appears, the capture starts (always watched) |
| `JAXE_RECORD_FRAMES=<n>` | frames to capture (1) |
| `JAXE_RECORD_ALWAYS=1` | record lists from the start: needed only if notes say lists were not recorded (a title that submits old lists again) |

At the time given, lists are recorded for a few frames, until a frame's lists
were all recorded; the next frame is captured: everything sent to the drawing
queue between two presents (the first may be the swap chain's own work for
the frame before). One capture per process. At the frame's first submission
the card is drained and its memory copied out; before each later one the card
is drained again and what the CPU changed is written. The title stands still
meanwhile. `frame recorder: the frame is captured` in the log and `frame.bin`
in the folder mean it is done; `failed.txt` that it failed.

**Read `notes.txt`**: everything that could not be recorded is listed there
(and in every replay's report). Only the line with the totals, waits of the
drawing queue and lists of another queue (the relay's copies) are expected.

Measured on a made-up frame of a title's size (12,000 resources, 1.5 million
views, 30 submissions, 40,000 calls): a frame takes 3-10 ms more with the
recorder on, the capture stands still for 5.4 s and is 9 GB (8 GB of the card's
memory at 2.3 GB/s, 1 GB the CPU wrote). The recorder holds a copy of the
memory both sides see that the frame reads, and 1 GB or more of read-back
buffers, until it is done.
