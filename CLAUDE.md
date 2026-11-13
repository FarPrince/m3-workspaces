# CLAUDE.md

A KDE Plasma 6 panel widget (plasmoid) that switches KWin virtual desktops, styled after Material 3 Expressive. It's QML only, with no build step. The package root is the repo root (`metadata.json`, plugin id `org.m3.workspaces`).

## Files

- `contents/ui/main.qml`: the whole widget.
- `contents/ui/configGeneral.qml`: the settings page. Each `cfg_<name>` alias must match an entry in `main.xml`.
- `contents/config/main.xml`: settings and their defaults. `config.qml` registers the page.
- `docs/images/`: README screenshots.

## How main.qml works

- **Desktops.** `TaskManager.VirtualDesktopInfo` provides `ids` (cut to `cfg.shown`) and `current`. Per-screen mode uses `currentDesktopByScreenName(Screen.name)`. Switching goes through D-Bus with `org.kde.KWin /KWin setCurrentDesktop(int)`, which is 1-based. VirtualDesktopInfo has no activate method.
- **Windows.** There is one `TaskManager.TasksModel` for every window, filtered by the current Activity (through `ActivityInfo`) and, in per-screen mode, by screen. An `Instantiator` turns each row into a QtObject, and `windowsByDesktop` groups those objects by desktop id. Don't go back to one TasksModel per desktop: that rebuilt N proxy models every time `ids` changed.
- **Slot state.** `slotInfo[i]` holds `{busy, shown}`, computed in one pass. `occupiedRuns` groups occupied slots that sit next to each other on screen into `[first, last]` runs. Hidden slots don't break a run.
- **Occupied backgrounds.** Each run is drawn as one fully rounded Rectangle spanning from its first slot to its last, which is M3E's connected container. Don't go back to one rectangle per slot with squared inner corners: translucent rectangles meeting at fractional x positions leave visible vertical seams.
- **Layers.** The occupied backgrounds sit at the bottom, then the pill (z 1), then the strip of labels and icons (z 2). The backgrounds and the pill find slot items through `slots.itemAt()` and must depend on `root.slotsRevision`. Assigning a new `ids` array rebuilds every delegate without necessarily changing `count`. Slot sizes are rounded to whole pixels so edges and icons stay crisp.
- **Pill motion.** The `lead` and `tail` edges animate with different curves to give the stretch. Their Behaviors stay off for the first 500 ms so the pill doesn't slide in on startup.

## Rules

- Never name a QML property `on` + Capital letter (`onPrimary`). QML reads it as a signal handler and the colour silently stays black. Use `textOnPrimary`.
- Colours are Material dark-scheme tones from the Plasma accent: the pill is tone 80 and its label tone 20. The user chose these, so keep them.
- `filterByActivity` on a TasksModel does nothing unless `activity` is set.
- Minimum Plasma is 6.2 (`X-Plasma-API-Minimum-Version`). `org.kde.plasma.workspace.dbus` needs Plasma 6.1 or newer.
- Don't restart plasmashell or update the installed package without asking. A broken panel widget can take the shell down with it.

## Releasing

Bump `Version` in `metadata.json`, commit, then build the archive with a top-level `org.m3.workspaces/` folder and attach it to a GitHub release tagged `v<version>`:

```bash
V=0.2.1; git archive --format=tar --prefix=org.m3.workspaces/ HEAD metadata.json contents README.md | xz -9 > org.m3.workspaces-$V.tar.xz
```

Test it first with `kpackagetool6 -t Plasma/Applet -p "$(mktemp -d)" -i org.m3.workspaces-$V.tar.xz`.

## Checking changes

Lint the QML (warnings about `QObject` members and unqualified access are expected):

```bash
qmllint-qt6 contents/ui/main.qml contents/ui/configGeneral.qml
```

To run it without touching the installed copy, put a copy of the package in a temporary data dir and open it in a window:

```bash
T=$(mktemp -d); mkdir -p $T/plasma/plasmoids && cp -r . $T/plasma/plasmoids/org.m3.workspaces && XDG_DATA_HOME=$T XDG_DATA_DIRS=$T:/usr/share plasmawindowed org.m3.workspaces
```

To see `console.log` output, add `QT_FORCE_STDERR_LOGGING=1 QT_LOGGING_RULES="qml=true;js=true"`.

To retake the README screenshots, copy `kdeglobals` into a temporary `XDG_CONFIG_HOME` so your colour scheme applies. Grab `fullRepresentationItem` with `grabToImage` one tick after each config change (not in the same tick, or you catch the pill mid-animation). Then crop to the alpha bounding box and put it on a `#1e1f22` background.
