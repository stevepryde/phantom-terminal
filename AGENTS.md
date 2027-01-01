# Phantom Terminal

Phantom is a native macOS and Linux terminal written in **Blood 0.0.29**.
Read [the UI design language](ui-design-language.md) before UI work and the
applicable [product contracts](specs/README.md) before changing behavior.

## Priorities

1. Protect user data and execution boundaries. Ask before changing a security
   control. A feature that cannot preserve these protections must stay out.
2. Make the behavior correct, including failures. Do not ship unwired controls.
3. Keep ownership clear and use focused behavioral tests for consequential logic.

Performance comes after these priorities.

## Toolchain

Consult the installed `blood` skill and the matching toolchain guide at
`${BLOOD_HOME:-$HOME/.blood}/default/share/skill/SKILL.md` first. Use
`blood guide`, `blood pkg search`, `blood map --sig`, `blood show --docs` and
`blood guide upgrading` for the pinned version. Include this instruction in
Blood implementation and review handoffs.

The app uses the first-party `ui`, `pty` and `vt` packages. Use native controls,
focus handling, accessibility and layout for the app. Keep PTY and grid state
out of widgets. There is no webview, JavaScript runtime or application server.
The OS and system SQLite interfaces are explicitly declared in `package.blood`.
Keep GUI, CLI and storage code in this package.

## Security boundaries

- **No outbound network.** Do not add network capability, an HTTP or websocket
  client, telemetry, remote assets or an auto-updater. Linux display and bus
  connections use local transports. User shells and explicitly launched tasks
  have their own OS permissions. Keep all package and native access subject to
  local review. Updates come from rebuilding a selected checkout.
- **Typed authority.** Only `spawn_shell` may create a PTY. Ordinary tabs
  resolve a stored, validated `ShellProfile` by ID. Directories open new shell
  tabs. Never inject commands or synthetic input into an existing PTY.
  Terminal escape sequences cannot authorize filesystem, clipboard, title or
  directory changes. Keep scrollback and command references in memory.
- **Project files are inert.** Trust binds the canonical root and exact bounded
  `.phantom.yml` bytes to validated, structured program, argument and environment
  records. Recheck the current directory, source and stored authority before
  launching a task. Built-in providers require explicit actions and fixed
  executable/flag contracts. Deployment review covers the complete local source
  graph. Pass arguments as data, never as interpolated shell source.
- **Validate before use or storage.** Treat the SQLite configuration as
  untrusted input. Bound all fields, strings, counts, ranges, enums, colours,
  paths and NULs in `validate_config` and its validators. Drafts must pass the
  same checks before taking effect. Keep the persisted JSON and SQLite schema
  compatible. Reject stale settings writes from other windows.
- **Session protection.** Keep a private directory (`0700`), owner-only
  SQLite and lock files (`0600`), symlink and ownership checks, verified
  `secure_delete=ON`, and a process-lifetime remembered-session lock. Store
  tab metadata, validated settings, directory history and approved task records
  only. Never store scrollback, Find text, selections, submitted commands or
  deployment sources. Preserve identities and nullable profiles when restoring.
  `--cwd` may share settings but cannot read or mutate remembered tabs.
- **Supply chain.** Keep `package.lock` frozen. Prefer existing first-party
  packages. Justify any addition, review its provenance, license, capabilities
  and native code, and retain the appropriate notices. Do not ignore security
  advisories. Run applicable local advisory and SBOM tooling from a trusted
  environment. The no-network check reviews the resolved package graph and
  the linked executable. Keep it separate from installation.

## Source map

- `src/main.blood`, `cli.blood` and `install.blood` own startup, command routing
  and the bundled authoring skill. Its distributable files live in
  `assets/skills/phantom-workflows/`.
- `config.blood`, `history.blood`, `themes.blood`, `store.blood` and
  `sqlite.blood` own validation and local persistence.
- `account.blood`, `paths.blood`, `project.blood`, `deploy.blood`,
  `discovery.blood` and `launch.blood` own local context and launch authority.
- `tabs.blood`, `transport.blood` and `pump.blood` own child lifetimes,
  nonblocking I/O and scheduling. `desk.blood` holds the window and tab models.
- `grid.blood`, `backdrop.blood`, `gestures.blood` and `find.blood` own the
  terminal viewport. Embed local images from `assets/backgrounds/` in
  `artwork.blood`. Never use arbitrary image paths or URLs from settings.
- `view.blood`, `chrome.blood`, `sidebar.blood`, `overlays.blood`,
  `settings*.blood`, `palette.blood`, `keys.blood`, `input.blood` and
  `actions.blood` own the native surfaces, keyboard routing and typed actions.

## Required local checks

This repository does not use hosted CI or GitHub Actions. Do not add workflows.
Fetch the pinned packages once with `blood pkg fetch`. Run the following locally
before declaring a change complete.

```sh
blood --frozen check
blood --frozen lint
blood --frozen build --release -o target/phantom
blood --frozen test
bash scripts/check-no-network.sh
bash scripts/test-check-no-network.sh
```

Run `blood --frozen test --release --asan` for native interface and lifetime
changes. Exercise visible changes in the real application with an isolated
test home, database and shell profile. Ensure any GUI relaunch stays isolated.
Use `scripts/install-native.sh --no-install` for local packaging. Report what
ran, any failures and unavailable local tools.
