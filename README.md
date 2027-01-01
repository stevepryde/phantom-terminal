# Phantom Terminal

Phantom remembers your tabs and working directories. It runs on macOS and Linux.
The app uses [Blood 0.0.29](https://github.com/anomalyco/blood/releases/tag/v0.0.29)
for the native interface, terminal emulation and pseudo-terminals.

![Phantom Terminal with tabs, terminal output and the context sidebar](docs/assets/phantom-terminal.png)

## Build and run

Use the 0.0.29 toolchain and the committed `package.lock`. Fetching packages on a
new machine needs access to the Blood package sources. Local builds, tests and
the app work offline once those packages are cached.

- **macOS** needs the Xcode Command Line Tools 16.3 or newer. The native app
  uses AppKit and Metal.
- **Linux** needs Clang 19 or newer, a local Wayland or X11 session, a Vulkan
  driver, and the [wgpu-native v29 headers and shared library](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1)
  in `/usr/local/include/webgpu` and `/usr/local/lib`. Include the library in the
  dynamic loader's search path. On Debian the development packages include
  `libsqlite3-dev libwayland-dev libxkbcommon-dev libxcb1-dev libxcb-randr0-dev
  libfreetype-dev libharfbuzz-dev libfontconfig-dev libdbus-1-dev`. Install a
  monospace font and `xdg-utils` for the **Edit manifest** action. For Chinese,
  Japanese, Korean and colour emoji, install `fonts-noto-cjk` and
  `fonts-noto-color-emoji`.

```sh
blood --version
blood pkg fetch
blood --frozen run --release
```

For an independent window in a project, use `blood --frozen run --release -- --cwd "$PWD"`
or `phantom --cwd /path/to/project` with an installed copy. This window shares
settings and directory history. It leaves the remembered tabs alone. Only one
normal launch may own the remembered session. `phantom --normal` selects that
mode even when a launcher supplies a directory.

## Keyboard and mouse

| Action | macOS | Linux |
| --- | --- | --- |
| New tab, close tab | ⌘T, ⌘W | Ctrl+T, Ctrl+W |
| Select tabs 1–9 | ⌘1–9 | Ctrl+1–9 |
| Rename tab | F2 | F2 |
| Command palette | ⌘K | Ctrl+K |
| Find in scrollback | ⌘F | Ctrl+F |
| Settings | ⌘, | Ctrl+, |
| Copy, paste | ⌘C, ⌘V | Ctrl+Shift+C, Ctrl+Shift+V |
| Scroll one page | Shift+Page Up/Down | Shift+Page Up/Down |
| Full screen | F11 | F11 |

Drag a tab to rearrange it. Choose horizontal tabs or a vertical rail in
**Settings → Terminal**. Profiles, fonts, colours, cursor style, backgrounds and
keybindings are configurable. On macOS, the custom titlebar combines horizontal
tabs and native window controls. Linux uses desktop window controls.
Valid changes save automatically. Scrollback
is a target for new tabs. Blood allocates history in pages, so the exact number
of retained lines depends on the grid and its contents. Set it to zero to
disable history.

Drag to select, double-click for a word or triple-click for a line. Hold Shift
to select in an app that captures the mouse. On Linux, middle-click pastes the
last selection within this window. It has a separate buffer from desktop copy
and paste. Phantom checks pasted text for control sequences and asks before
sending multiline input.

If a shell or saved folder is unavailable, Phantom keeps the tab in place.
Use **Profiles** to fix the program, or restore the folder and choose **Try again**.

Find searches the active tab, including wrapped lines. Toggle case sensitivity,
whole words, regular expressions or the selection captured when Find opened.
Enter and Shift+Enter move between matches. Escape goes back to the terminal
at the current match.

## Project shortcuts

The context sidebar shows recent and frequent directories. Clicking a directory
opens a new shell there. Use **Focus Context Sidebar** in the palette to navigate
with Tab and Shift+Tab. The arrow keys resize a focused divider. Escape returns
to the terminal. Frequent commands are a read-only reference for the live tab.

Put a `.phantom.yml` in the directory where you want a set of tabs to appear.

```yaml
version: 1
name: Workspace
tabs:
  - id: shell
    title: Shell
  - id: tests
    title: Tests
    cwd: .
    run:
      program: blood
      args: [--frozen, test]
```

`phantom context validate [directory]` checks the file without opening the GUI,
granting trust or launching a task. Review the directory, executable, arguments
and environment in the sidebar before choosing **Trust tasks**. Review is
required again when the source or its canonical root changes. Trusted manifests
are stored verbatim, so keep secrets out of them. You can revoke trust in the
sidebar. Tasks open in new tabs. After a task exits, its tab opens a shell.

For `deploy.yml`, review the configuration and any referenced sources for the
current directory, choose an operation and explicitly run it. The approval lasts
only for the current context. Discovery reads local files without invoking
`spdeploy`. A change to the reviewed files cancels approval.

`phantom skill install` installs the bundled `phantom-workflows` authoring skill
for Codex and Claude. Use `--target codex` or `--target claude` to select just
one. Edited files are preserved unless you request `--force`. The skill cannot
grant project trust.

## Local data

Phantom has no network capability, telemetry or auto-updater. Shells and tasks
you choose to run have their normal operating system permissions, including
network access. Terminal output cannot change saved titles or access the clipboard.

The existing SQLite database holds validated settings, approved task manifests,
directory history and remembered tab metadata. The directory is private
(`0700`) and files are owner-only (`0600`). Scrollback, selections, Find queries
and in-app command counts stay in memory. Your shell may manage its own history.

- macOS uses `~/Library/Application Support/com.phantom.terminal/phantom.db`.
- Linux uses `${XDG_DATA_HOME:-$HOME/.local/share}/terminal/phantom.db`.

Opening an existing session preserves tab IDs and unset profile choices.
Concurrent windows merge directory visits. A conflicting settings or trust
change stops the stale window from overwriting the newer version.
If Phantom cannot read an old task approval it keeps the other valid settings
and asks you to review the task again. Invalid settings that cannot be backed
up safely are left in place and opened read-only.

## Install or update

Run `./scripts/install-native.sh` from the checkout you want to install.
Use `--no-install` to build locally under `target/` without changing the installed
application. The installer uses the cached packages.

- **macOS** builds a locally signed `Phantom Terminal.app` and a disk image under
  `target/native-bundle/`. Use `--no-dmg` to omit the disk image. Installation
  defaults to `/Applications` and links the executable at `~/.local/bin/phantom`
  when the link is available or already belongs to Phantom. Override these
  directories with `INSTALL_DIR` and `CLI_INSTALL_DIR`. A drag-and-drop install
  leaves the CLI inside the bundle. For example, run
  `"/Applications/Phantom Terminal.app/Contents/MacOS/phantom" skill install`.
- **Linux** installs the executable under `~/.local/bin` (or `INSTALL_DIR`) and
  the icons, notices and [desktop entry](assets/linux/phantom.desktop) under
  `XDG_DATA_HOME` or `~/.local/share`. The desktop ID is `phantom.desktop`.
  Directory-specific launches use `--cwd`.

## Local checks

```sh
blood --frozen check
blood --frozen lint
blood --frozen test
blood --frozen test --release --asan
blood --frozen build --release -o target/phantom
bash scripts/check-no-network.sh
bash scripts/test-check-no-network.sh
```

The no-network checks need Python 3 and `nm`. See the
[architecture](specs/architecture.md) and [product contracts](specs/README.md).

Phantom Terminal is [MIT licensed](LICENSE). The
[Blood notices](assets/licenses/blood/) accompany local installations.
