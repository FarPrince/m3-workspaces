# M3 Workspaces

A workspace switcher for KDE Plasma 6 panels, styled after Material 3 Expressive.

![The switcher on a dark panel: desktop 1 is current, desktops 1 and 2 have windows](docs/images/numbers.png)

The pale pill marks the desktop you're on. When you switch, it stretches toward the new desktop and then catches up. Desktops that have windows get a tinted background, and when two of them sit next to each other the backgrounds merge into one shape. Each desktop also shows the icons of the apps open on it.

Click a desktop to go there, or scroll over the widget to step through them.

It's plain QML, so there's nothing to compile. It works with KWin's virtual desktops and picks its colours from your accent colour.

## Looks

Desktop names instead of numbers, in uppercase:

![Desktop names MAIN, SECONDARY and DESKTOP 3](docs/images/names.png)

Dots only, with one small dot per window:

![Dot labels with window dots](docs/images/dots.png)

## Install

You need Plasma 6.2 or newer.

Before you start, back up `~/.config/plasma-org.kde.plasma.desktop-appletsrc`. That's where Plasma keeps your panel layout, so if something goes wrong you can put it back.

The simplest way is to download `org.m3.workspaces-<version>.tar.xz` from the [Releases](https://github.com/FarPrince/m3-workspaces/releases) page. Then either right-click your panel, choose **Add Widgets → Get New → Install Widget From Local File…** and pick the file, or run:

```bash
kpackagetool6 -t Plasma/Applet -i org.m3.workspaces-0.2.1.tar.xz
```

Or, to install from source, clone the repo and install it for your user:

```bash
git clone https://github.com/FarPrince/m3-workspaces.git
```

```bash
cd m3-workspaces && kpackagetool6 -t Plasma/Applet -i .
```

Then right-click your panel, choose **Add Widgets**, search for "M3 Workspaces" and drag it onto the panel.

To try it in a window first without touching your panel:

```bash
plasmawindowed org.m3.workspaces
```

### Updating

Pull the latest changes, then update the package:

```bash
kpackagetool6 -t Plasma/Applet -u .
```

The panel keeps running the old version until Plasma restarts. Log out and back in, or restart the shell:

```bash
systemctl --user restart plasma-plasmashell
```

### Removing

```bash
kpackagetool6 -t Plasma/Applet -r org.m3.workspaces
```

## Settings

Right-click the widget and choose **Configure M3 Workspaces**. You can change:

- **How many desktops to show.** "All" follows however many KWin has. You can also hide desktops that have no windows.
- **The pill.** Turn it off, or turn off the stretch so it slides in one piece.
- **Tinted backgrounds** for desktops that have windows.
- **Labels.** Numbers, desktop names (as written, UPPERCASE, lowercase or First letter), a dot, or nothing.
- **Icons per desktop.** For example `1=internet-web-browser,2=utilities-terminal` puts a browser icon on desktop 1 and a terminal icon on desktop 2, in place of their labels. Any icon name from your icon theme works.
- **Windows.** App icons or small dots, how many to show before it says "+2", and apps to leave out (by app id, for example `org.kde.krunner`).
- **Scrolling** to switch desktops.
- **Per-screen desktops.** If KWin gives each screen its own current desktop, the widget can follow the screen its panel is on.

Only windows in your current Activity count, and windows pinned to all desktops don't count either.

## Related projects

It goes well with [m3-widgets](https://github.com/FarPrince/m3-widgets) (desktop widgets) and [m3-launcher](https://github.com/FarPrince/m3-launcher), but works fine on its own.

## Contributing

The whole widget is in [`contents/ui/main.qml`](contents/ui/main.qml). The settings page is [`contents/ui/configGeneral.qml`](contents/ui/configGeneral.qml), and the settings themselves are in [`contents/config/main.xml`](contents/config/main.xml). [CLAUDE.md](CLAUDE.md) has notes on how the code fits together and the traps to avoid.

One trap is worth repeating here. Don't name a QML property `on` followed by a capital letter, like `onPrimary`. QML takes it for a signal handler, and the property silently stays black. That's why the colours here are called `textOnPrimary` and so on.

## Licence

GPL-3.0-or-later.
