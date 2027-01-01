# Architecture

## Native application

Phantom is one Blood 0.0.29 package. `phantom.main` routes command-line work
before opening a database or a native window. A GUI launch uses the built-in
Blood `ui` host, with AppKit and Metal on macOS and the Wayland or X11 host
and Vulkan on Linux.

Blood's `pty` and `vt` packages provide child processes, terminal state, input
encoding, selection and snapshots. They expose the interfaces needed by the
native grid without a separate emulator ABI or a second renderer. The app does
not link Alacritty or libghostty. A change of engine must preserve scrollback
coordinates, the PTY ownership model and the no-network policy.

## Terminal loop

1. `Runtime` owns the SQLite store, PTY handles, editor launches and I/O buffers.
   `Desk` owns display state and a `Tab` per live terminal. Each tab has a
   stable interaction identity separate from its remembered database identity.
2. Host descriptor notifications wake bounded, nonblocking PTY reads. Input and
   device replies use a FIFO with separate limits. Partial writes resume at the
   same byte. Only terminal protocol replies and the bell are acted on from
   the VT event stream. Child cleanup runs outside the window loop. A tab
   whose shell failed to start keeps its record and can retry without a PTY.
3. Background tabs advance their terminal state without drawing. Visible output
   is coalesced to the display cadence. Input and direct UI changes can request
   an immediate frame. A snapshot supplies styled cells, wide glyphs and cursor
   coordinates. Native text runs share metrics with hit testing, IME placement,
   the scrollbar and selection. The backdrop extends under the context sidebar.
4. Native controls emit typed messages. An active field owns its text and IME
   events. The terminal receives keyboard input while the sidebar is idle.
   Changing input targets clears pending composition and held keys. A task
   cannot pass a keyboard mode, a partial escape sequence or queued input to
   its replacement shell.
   Search works in bounded slices over the active screen and in-memory history.
   Matches and ordinary selections have separate paint state.

## Execution authority

`spawn_shell` validates the full configuration and resolves a stored shell
profile. A blank command uses the login account's shell. A task also requires
a validated proposal bound to the exact bounded `.phantom.yml` bytes and
canonical directory. A task cannot escape the project through a cwd symlink.
The CLI validator uses the same loader and discards the proposal.

Background discovery carries a generation, tab ID and directory. The window
discards obsolete results. A user action rechecks the child directory before
using the proposal. A task launch rechecks stored trust and reloads the
manifest. The deployment provider asks for separate, in-memory approval of
the local source graph. It resolves `spdeploy` independently and validates
the selected operation again on Run. Discovery does not execute project code.

The only shell source used for task startup is a constant login-shell adapter.
The program, arguments and environment assignments are separate positional
arguments. Contextual actions always open new PTYs. Completed tasks return to
a normal shell. Restoring a tab never repeats a task.

## Storage and distribution

The OS lock and SQLite store enforce [single ownership](session-persistence.md).
A normal launch acquires the lock before opening the store. An explicit
`--cwd` window shares validated settings while bypassing remembered tabs.
The store protects the database and its sidecars, enables secure deletion and
uses transactions for changes. Restore preserves existing tab IDs and nullable
profile choices. A settings write compares the last observed stored value to
avoid overwriting another window's changes. A competing directory visit or
window resize can be reconciled without accepting a new launch authority.
Invalid settings are backed up alongside the existing config, keeping the
five latest recoveries. A rejected record larger than 1 MiB stays in place,
with settings writes disabled. Tab persistence remains independent.

The [bundled skill](skill-distribution.md) is embedded in the executable.
Installation writes only selected local agent directories. It cannot grant
trust, execute project tasks or fetch content. The native installers use
the pinned toolchain, cached package graph and local assets. Local checks
inspect both package grants and native imports. No network capability is
granted to the application.
