# Phantom Terminal UI Design Language

## Principles

Phantom Terminal is a compact desktop tool for repeated terminal work. Keep the interface quiet and direct. Protect space for the terminal and keep frequent actions easy to reach.

## Native host support

Blood 0.0.29 provides native window controls. On macOS, horizontal tabs can share the titlebar with the traffic lights. A vertical rail keeps a separate titlebar. On Linux, leave decorations to the desktop, including when opening a session saved with custom chrome. The host does not expose separate minimize and maximize actions. Keep the controls below conditional on native support.

## Locked Decisions

These rules capture deliberate product decisions and should not be changed casually.

| Area | Locked Rule |
| --- | --- |
| Terminal tabs | Horizontal tabs fill the full space between vertical separators. In custom chrome, tabs and New Tab occupy the bottom 70% of the titlebar, leaving a continuous draggable strip above them. Active state is a bottom underline only: no bubble, pill, or persistent filled background. Vertical tabs use the same transparent tab surface in a left sidebar, with horizontal separators and an active right border. |
| Window chrome | Window chrome is a user-selectable mode: `system` keeps the OS-managed frame, while `custom` draws Phantom chrome. Custom horizontal tabs live in the titlebar; custom vertical tabs keep the tab rail below a separate titlebar. In horizontal custom chrome, the draggable gap between New Tab and Settings uses a clearly darker overlay so its purpose is immediately visible. macOS custom chrome must preserve native traffic-light controls with a transparent/full-size titlebar; Linux custom chrome draws right-aligned minimize, maximize, and close controls with Settings immediately to their left. |
| Terminal pane inset | Terminal text has a consistent `8px` inset on all sides, while backdrop artwork fills the pane edge-to-edge. If the terminal emulator creates a single empty top screen row, visually trim that row rather than removing the intentional pane inset. |
| Settings affordance | Horizontal tab chrome exposes an icon-only Settings action at the top-right edge. Vertical tab chrome exposes the same action in a small sidebar header row so it never overlaps terminal output. |
| Font settings | Terminal font is app-wide and lives in Appearance. Shell profiles must not expose font or appearance controls unless a full appearance-profile feature is intentionally designed. |
| Profile settings | Profiles are listed first, then edited one at a time. Do not show multiple profile forms inline. |
| Default profile | Default selection happens with the icon-only star action on each profile row. Do not reintroduce a separate default-profile dropdown. |
| Autosave | Settings save immediately on change. Do not add a save button for settings panes. |
| Native dialogs | Do not use native `confirm`, `alert`, or `prompt` for app UI. Use inline confirmation, in-app dialogs, or toasts. |
| Native app control UI | Use Blood’s native `ui` package for the window, controls and panels. The viewport maps a `vt` snapshot to native text and colour runs. Keep settings, forms and panels separate from the terminal grid. |
| Context sidebar plugins | Runnable plugins show actions only in their steady state. Never show item counts, Details/Hide controls, source paths, commands, working directories, or explanatory metadata there. A single icon-only management action may share the plugin header row. Non-executable manual references are the only exception: they must be muted, explicitly labeled as manual, and have no hover, focus, pointer, or click affordance. |

## Palette

| Token | Value | Usage |
| --- | --- | --- |
| App background | `#0b0b0e` | Main window and terminal-adjacent surfaces |
| Sidebar surface | `#111116` | Settings navigation and persistent chrome |
| Elevated surface | `#1a1a20` | Popovers and menus |
| Control fill | `rgba(255,255,255,0.05)` | Buttons, dropdowns, inactive controls |
| Control fill active | `rgba(255,255,255,0.15)` | Selected navigation and active rows |
| Divider | `rgba(255,255,255,0.10)` | Borders and separators |
| Text primary | `rgba(255,255,255,0.90)` | Primary labels and values |
| Text secondary | `rgba(255,255,255,0.55)` | Secondary row metadata |
| Text muted | `rgba(255,255,255,0.35)` | Hints and empty states |
| Focus accent | `rgba(56,189,248,0.60)` | Keyboard focus and resize affordances |
| Terminal selection | `#ffffff24` | Text selection overlay; preserve ANSI foreground colors |
| Danger | `rgba(239,68,68,0.30)` | Destructive hover states |

Rows and menu items must define hover states. Avoid single-hue pages by using neutral surfaces with restrained blue focus accents and red only for destructive actions.

## UI Themes

UI themes are separate from terminal color themes. They may tint the title bar,
tab chrome, and active tab accent. When no backdrop image is selected, decorative
themes may also draw a very dim terminal wash. They must not tint a selected
backdrop image, rewrite ANSI foreground/background colors, or reduce terminal
text contrast.

| Preset | Chrome Direction | Terminal Backdrop Rule |
| --- | --- | --- |
| Phantom | Neutral graphite | No decorative wash |
| Aurora | Cool cyan with restrained violet | Low-opacity multi-stop gradient wash |
| Ember | Warm red/orange balanced with violet | Low-opacity multi-stop gradient wash |
| Cobalt | Blue with teal and indigo accents | Low-opacity multi-stop gradient wash |
| Verdant | Green balanced with cyan and muted gold | Low-opacity multi-stop gradient wash |
| Violet | Purple with restrained magenta and indigo | Low-opacity multi-stop gradient wash |
| Amethyst | Gemlike purple with soft rose and blue | Low-opacity multi-stop gradient wash |
| Ultraviolet | Saturated violet balanced by blue | Low-opacity multi-stop gradient wash |
| Sapphire | Deep blue with cyan and indigo accents | Low-opacity multi-stop gradient wash |
| Glacier | Icy cyan-blue with pale highlight | Low-opacity multi-stop gradient wash |
| Lagoon | Teal-blue with green undertones | Low-opacity multi-stop gradient wash |
| Emerald | Rich green with teal and lime undertones | Low-opacity multi-stop gradient wash |
| Jade | Muted green-teal with a warm glint | Low-opacity multi-stop gradient wash |
| Silver | Dark metallic gray with cool highlights | Low-opacity multi-stop gradient wash |

Validate theme presets against the fixed list in `themes.blood`. Do not allow arbitrary CSS
strings, external images, or remote background URLs through config.

Terminal backdrop images live under `assets/backgrounds/` and
are compiled into the renderer as local assets only. The selected backdrop is a separate validated setting from
the UI color theme, surfaced directly below the UI theme dropdown in Appearance.
Keep them dark, low-detail, and low-opacity; artwork should read as embossed
texture behind text, not as an illustration competing with the terminal buffer.
Image opacity is a separate bounded setting from `0` to `60` and is applied as
actual percent opacity by the native renderer. Disable the slider when the
selected backdrop is `None`. Draw the backdrop across the full terminal pane
behind the `8px` terminal text inset, with terminal cells, cursor, selection,
IME, chrome, and overlays composited above it. When the selected backdrop is
`None`, decorative UI themes may draw the theme's wash below terminal cell
backgrounds, selection, cursor, and glyphs. Each wash stop must remain at or
below 5% opacity so it tints empty/default-background cells without rewriting
ANSI colours or reducing text contrast. Do not draw the wash over a selected
backdrop image. Phantom remains neutral with no wash.

| Backdrop | Rule |
| --- | --- |
| Phantom | Default branded fantasy backdrop |
| Dragon | Alternate fantasy backdrop |
| None | No image; keep only the theme's dim gradient wash |

## Typography

| Role | Face | Weight | Size | Notes |
| --- | --- | --- | --- | --- |
| Section heading | System sans | 500 | `16px` | Used once at the top of a settings pane |
| Sidebar heading | System sans | 600 | `12px` | Uppercase with positive tracking |
| Field label | System sans | 400 | `12px` | Muted, above the control |
| Body | System sans | 400 | `14px` | Primary UI copy |
| Metadata | System sans | 400 | `12px` | Hints, summaries, empty states |
| Terminal text | App-wide Appearance font | 400 | User setting | Use one terminal font across profiles unless appearance profiles are explicitly added |
| Code-like inputs | UI monospace | 400 | `12px` | Commands, args, paths, color values |

Do not scale font sizes with viewport width. Letter spacing should stay at `0` except uppercase sidebar labels.

## Spacing

| Token | Value | Usage |
| --- | --- | --- |
| `space-1` | `4px` | Tight icon and row gaps |
| `space-2` | `8px` | Control padding and small gaps |
| `space-3` | `12px` | Form row gaps |
| `space-4` | `16px` | Section grouping |
| `space-6` | `24px` | Pane vertical rhythm |
| `space-8` | `32px` | Main settings inset |

Settings forms should group related fields with `12px` gaps and avoid nesting cards inside cards.

## Sizing

| Token | Value | Usage |
| --- | --- | --- |
| Control height | `32px` minimum | Inputs, dropdowns, compact buttons |
| Icon button | `28px` or larger | Toolbar and inline actions |
| Row hit target | `40px` minimum | General clickable list rows; contextual sidebar rows use the compact desktop exception below |
| Context action row | `28px` | Task and deploy actions in the persistent sidebar |
| Context plugin header | `28px` | Accordion label, chevron, and at most one right-aligned management action |
| Context directory row | `24px` | Single-line directory navigation with 12px text |
| Settings sidebar | `160px` to `400px` | Resizable navigation |
| Tab sidebar | `144px` to `360px` | Resizable vertical terminal tabs |
| Settings content | `672px` max | Keeps form rows readable |

Inputs, dropdowns, and adjacent buttons should share heights within a row.

## Rounding And Surfaces

| Element | Radius | Guidance |
| --- | --- | --- |
| Window | `14px`, `0` maximized | Matches transparent macOS shell |
| Linux window edge | `14px`, `0` maximized | Use a 1px Breeze-like inset outline on undecorated Linux windows so dark desktops still show a clear app edge |
| Buttons and inputs | `4px` | Compact and utilitarian |
| Menus and panels | `4px` | Use borders and background contrast |
| Cards | `4px` | Use sparingly for repeated items only |

Prefer dividers and surface contrast over card-heavy layouts. Page sections should remain unframed unless a repeated item or modal needs containment.

## Forms And Navigation

| Pattern | Rule |
| --- | --- |
| Dropdowns | Use native Blood controls with a clear selected value, keyboard navigation and dismissal |
| Profile settings | Show a profile list first; edit one profile at a time in a detail screen |
| Default profiles | Set the default from an icon-only star action on each profile row, not a separate dropdown |
| Autosave | Every setting control should call the config update path immediately |
| Destructive actions | Put delete actions in the detail/edit screen, not the list row, and use inline confirmation before deleting |
| Back navigation | Detail screens should offer a clear back action near the title |
| Editable rows | The primary row area should be clickable, with separate icon affordances for secondary actions |
| Keybindings | Separate validated, editable configured shortcuts from a read-only list of app-owned built-in shortcuts. Built-in labels must reflect the active platform (`Cmd` on macOS, `Ctrl` on Linux) and share their action/shortcut authority with runtime input and command-palette entries. |
| Terminal tabs | Horizontal tabs fill the full space between vertical separators; selected tabs use only a bottom underline, while inactive tabs stay transparent except for temporary hover fill. Vertical tabs live in a left sidebar, use horizontal separators, and show selection with a right-aligned border. |
| Window chrome | Offer `system` and `custom` window chrome modes in Terminal settings. Custom chrome uses theme-tinted gradient backfill, `14px` window rounding where the platform supports transparent windows, and a subtle Linux border highlight; system chrome leaves the OS titlebar and frame untouched. |
| Window restoration | Remember the last settled normal-window size in logical pixels and restore it on launch. Debounce live resize updates; maximized, fullscreen, and minimized zero-size transitions must not replace the preferred normal size. |
| Tab reordering | Start drag-reorder only from the tab body after at least `8px` of movement. Close, new-tab, and Settings targets must not initiate reordering. While dragging, suppress ordinary tab and close hover fades, mark the source tab with an accent-tinted frame, and show a simple accent drop indicator at the insertion point. Do not add a ghost tab preview unless intentionally designed. |
| Terminal pane | Use a consistent `8px` text inset on all sides while letting the backdrop fill edge-to-edge; keep emulator blank-row trimming separate from intentional layout padding |
| Terminal scrollbar | Draw a slim terminal scrollbar inside the pane's right inset using native layout primitives. It should track scrollback offset, support thumb dragging, use a forgiving hit corridor, expand visually when any part of that corridor is hovered or dragged, page-scroll on empty-track clicks, and never be implemented as a floating overlay or steal PTY grid columns. |
| Settings action | Keep the Settings action as an icon-only chrome button near the top-right of the active chrome area; route it through the same settings toggle path as the keyboard shortcut and command palette. Draw the icon with tintable chrome geometry rather than font or emoji glyphs. |
| Chrome hover | Tabs, close buttons, New Tab, Settings, and Linux window controls use brief background-opacity fades on hover. Hovering a close button also keeps its parent tab hovered. Close and Settings icons fade toward the current UI theme accent; the Linux window close control uses the danger hover fill while minimize and maximize use the neutral chrome fill. Tab, close, New Tab, Settings, and Linux window-control hover targets use the pointer cursor; none scale on hover. |

## Accessibility

| Area | Rule |
| --- | --- |
| Contrast | Primary text and controls must remain readable against dark surfaces |
| Keyboard | Buttons, dropdowns, resize handles, and rows must be keyboard reachable |
| Focus | Focus states must be visible and not rely on color alone where practical |
| Hit targets | Interactive rows should normally be at least `40px`; dense desktop context actions may use `28px` action rows and `24px` single-line directory rows; compact icon buttons remain at least `28px` |
| Labels | Inputs and custom controls require visible labels or accessible names |

## Motion

Use minimal motion. Menu open/close can be instant; avoid animated settings transitions unless they improve orientation. Respect reduced-motion expectations by keeping essential state changes non-animated.

Chrome affordances may use short hover fades around `140ms`. Avoid springy, scaling, or decorative movement in tab chrome.

## Iconography

Use Lucide icons for actions and navigation. Icons inside buttons should have an accessible label or adjacent text. Prefer familiar action icons such as plus, edit, trash, back, terminal, and star for default selection.

## Component Library

| Component | Rule |
| --- | --- |
| Blood native UI | Use for settings, contextual side panels, command details, inspectors, forms, sliders, steppers, color controls, and future right-side panels in the application |
| Terminal renderer | The terminal viewport owns terminal cells, glyph rendering, cursor, selection, terminal backdrop, and the terminal scrollbar |
| Dropdowns | Use one consistent native menu treatment for each selector. |
| Icon buttons | Use for chrome-like icon-only actions |
| Settings `Section` | Provides title, hint, and vertical rhythm |
| Settings `Field` | Provides consistent label placement |
| Profile rows | Clickable list items with aligned metadata, an edit icon, and a star action for default selection |
| Ephemeral indicator | A small status icon in the titlebar near Settings when launch mode will not restore or save tabs |
| Window resizing | Leave edge resizing to the Blood window host. Keep the terminal scrollbar inside the pane. |

## Native Blood UI Rules

| Pattern | Rule |
| --- | --- |
| Control plane | Use Blood UI for every app surface |
| Command palette | Render as a centered native foreground overlay with a dimmed terminal backdrop, search input, keyboard selection, and clickable command rows. Include app-owned Find in Scrollback and Toggle Fullscreen commands with their built-in shortcut labels. Keep command execution in app state; the terminal renderer should not own palette widgets. |
| Panel placement | Settings float above the terminal. Persistent contextual workflows may use an edge-attached sidebar that intentionally reserves terminal grid space while preserving the full-window backdrop. |
| Panel navigation | Multi-section panels use a fixed vertical tab rail at the left of the panel. Keep the rail wide enough for readable labels and keep the active tab visually selected. |
| Styling | Use Phantom dark surfaces, compact spacing, low rounding, and cyan accent focus/selection states via `ui.Style`. Settings panels may be subtly translucent, but stay near-opaque enough for form readability. |
| Settings | Autosave on change through validated `AppConfig`; edit drafts may exist inside widgets, but committed config must still pass `validate_config` before use |
| Numeric controls | Use sliders, drag values, or paired steppers/text input; never rely on single-click increment-only behavior |
| Contextual panels | Model future panels as typed app state such as Settings, Search, Shell Profile, Command Details, or Task Output |
| Global notices | Errors and transient global notices are native overlays at the top of the scene. They render after settings, palettes, contextual sidebars, and dropdowns, so no app surface can obscure them. Do not draw global notices inside the terminal renderer. |
| Contextual actions | Directory-aware actions use an edge-attached native sidebar on the right of the main content area only; the titlebar and horizontal tab chrome always continue to the window's right edge. The open sidebar remains visible even when the current directory has no actions, reserves terminal glyph, cursor, selection, mouse, and scrollbar space, and leaves the full-window backdrop visible through its translucent surface. Sidebar opacity is capped below opaque even when other panels are configured to 100%, so the backdrop cannot disappear accidentally. Its default width remains compact, but the user may resize it freely from `100px` up to `50%` of the live viewport. Viewport clamping is presentation-only and must never overwrite the persisted preferred width during maximize, restore, or live window resizing. The left divider has a compact drag corridor entirely inside the sidebar, with resize cursor and hover/active emphasis; it must never extend into the terminal or overlap the terminal scrollbar hit corridor. Open/closed state and width persist. Closing it removes the reserved space and leaves a floating icon at the content area's top-right that reopens it. Sections are dense accordions separated by one thin horizontal divider. Each plugin has a validated numeric order independent of discovery timing; `Directories` is always first, followed by stable slots for contextual `Tasks` and `Deploy` sections even when either is absent. Each header is a fixed `28px` full-width row with an `11px` plugin label and a small leading chevron: right when collapsed and down when expanded. Built-in labels are `Tasks`, `Deploy`, and `Directories`; do not substitute project names or paths for these headings. A plugin may add at most one icon-only management action at the header's right edge; its hit target fills the header height, it must not toggle the accordion, and it requires an accessible tooltip. The selected recent/frequent directory set is displayed in case-insensitive alphanumeric path order, never recency order. Directory rows are fixed `24px`, retain 12px primary text, no inter-row gaps, a full-row hover fill, and a full-row click that always opens a new tab rooted at the revalidated path. Paths beneath the user's home directory display with a leading `~`; long paths keep their ending visible by eliding from the start. Default content is action-first with no redundant panel heading or help text, except concise labels that distinguish safe new-tab or manual-reference behavior from PTY command injection. Deploy requires review of the exact local source graph as specified in CTX-008. After trust, show an unlabeled operation dropdown and a separate run action. Do not repeat the project/directory name, add a Details row, or add an `Operation` field label. Nested submenu breadcrumbs appear as muted, non-selectable group headings and must never masquerade as operations. Execution still requires the explicit run action and a fresh source/operation verification. Task trust review is compact: one wrapped line per task showing the exact command (env prefix, quoted program and arguments) at no smaller than `11px`, with the working directory shown only when it differs from the project root; do not repeat the manifest path or wrap tasks in cards. Untrusted manifests expose Trust only while those exact command lines are presented for review. An idle sidebar must not capture terminal typing. During native live window resizing, keep the translucent surface but temporarily suppress the full-surface blur pass; restore blur once at the settled size. |
| Frequent commands | The sidebar plugin is scoped to the active tab and shows at most three muted manual-reference rows ranked by in-memory submission count. New and restored tabs start empty; commands and counts are never persisted. The section must visibly say that commands require manual typing, and its rows must expose no hover fill, focus, pointer cursor, click action, or synthesized PTY input. |
| Terminal boundary | native panels may overlay the terminal and capture input while open, but must not own terminal glyph rendering or PTY state. Do not resize the terminal grid for settings overlays. |
| Scrollback find | Render search as a compact single-row native surface at the terminal pane's top-right. Keep it left of an open contextual sidebar and reserve the closed sidebar button's top-right footprint when the sidebar is hidden. The row contains only its text input, four stateful option icons, a compact non-interactive `N of M`/`0`/`10000+` result label, and Previous/Next icon buttons; it overlays rather than resizing the terminal grid. Use `4px` rounding, a visible focus ring, non-color toggle state, tooltips and accessible names, and at least `28px` icon targets. |

## Context Sidebar Plugins

Context sidebar plugins are compact launchers, not inspectors. Their expanded
sections should expose the smallest useful set of actions for the current
directory and leave supporting implementation details out of the steady state.

| Pattern | Rule |
| --- | --- |
| Default content | Show executable actions only. Do not repeat counts, project names, manifest or config paths, commands, working directories, descriptions, or help text already implied by the section header and action labels. The Frequent Commands manual-reference section is the sole non-executable exception and must be visibly labeled and non-interactive. |
| Action labels | Begin with a clear verb and name the result, for example `Start API`, `Start all (new tabs)`, or `Run in new tab`. Distinguish actions that create several tabs or otherwise have a broader effect in the label itself. |
| Density | Render actions as contiguous `28px` full-width rows with `12px` text, no inter-row gaps, and a full-row hover/focus fill. Keep one compact inset around the action group; do not wrap each action in a card. |
| Progressive disclosure | Omit item counts and generic details toggles. Allow explicit review of an untrusted source before offering trust. Error details appear only with an actionable recovery path. |
| Header actions | Put at most one infrequent management action at the far right of a plugin header instead of adding another content row. Use a horizontal ellipsis for plugin configuration or management, a full-height hit target, and a specific tooltip; clicking it must not collapse the section. Tasks uses this pattern to edit the exact discovered `.phantom.yml`. |
| Task trust review | Untrusted `.phantom.yml` task sources are the exception to action-only content: show every task as one exact single-line command (environment prefix, quoted program and arguments) before enabling Trust, plus the working directory only when it is not the project root — a cwd outside the root keeps its full path. Do not show the manifest path (the header's edit action opens the exact discovered file) or wrap tasks in framed cards. Once trusted, return to action-only content. The separate Deploy review covers the complete local source graph. |
| Empty and error states | Use one concise muted empty-state line or one concise error with a recovery action. Do not leave disabled controls or explanatory scaffolding in an otherwise empty plugin. |
| Future plugin test | Before shipping, verify that every visible line either performs an action, is essential to a pending security decision, explains an error the user can act on, or is an explicitly labeled non-interactive manual reference. Remove everything else. |
