<h1 align="center">M3 Workspaces</h1>

<p align="center">
  <b>A virtual desktop switcher for KDE Plasma 6 panels, styled after Material 3 Expressive.</b><br>
  Plain QML. Nothing to compile.
</p>

<p align="center">
  <img src="docs/images/numbers.png" alt="The switcher on a dark panel: desktop 1 is current, desktops 1 and 2 have windows">
</p>

## Features

- **A pill that stretches.** It marks the desktop you're on, stretches toward the new one when you switch, then catches up.
- **Desktops with windows stand out.** They get a tinted background, and neighbours merge into one shape.
- **App icons per desktop** for the windows open there.
- **Click** a desktop to go there, or **scroll** over the widget to step through them.
- Works with KWin's virtual desktops and takes its colours from your Plasma accent colour.

## Looks

| Names | Dots |
|---|---|
| ![Desktop names MAIN, SECONDARY and DESKTOP 3](docs/images/names.png) | ![Dot labels with window dots](docs/images/dots.png) |

Labels can be numbers, desktop names, a dot, or nothing. Windows show as app icons or small dots.

## Install

You need Plasma 6.2 or newer. Back up `~/.config/plasma-org.kde.plasma.desktop-appletsrc` first, since that's where Plasma keeps your panel layout.

Download `org.m3.workspaces-<version>.tar.xz` from [Releases](https://github.com/FarPrince/m3-workspaces/releases), then either use **Add Widgets → Get New → Install Widget From Local File…** on your panel, or run:

```bash
kpackagetool6 -t Plasma/Applet -i org.m3.workspaces-0.2.1.tar.xz
```

Then right-click the panel, choose **Add Widgets**, search for "M3 Workspaces" and drag it on.

<details>
<summary><b>Install from source, update, remove, try without touching your panel</b></summary>

From source:

```bash
git clone https://github.com/FarPrince/m3-workspaces.git
cd m3-workspaces && kpackagetool6 -t Plasma/Applet -i .
```

Try it in a window first:

```bash
plasmawindowed org.m3.workspaces
```

Update (pull the latest changes, then):

```bash
kpackagetool6 -t Plasma/Applet -u .
systemctl --user restart plasma-plasmashell   # or log out and back in
```

Remove:

```bash
kpackagetool6 -t Plasma/Applet -r org.m3.workspaces
```

</details>

## Settings

Right-click the widget and choose **Configure M3 Workspaces**.

| Setting | What it does |
|---|---|
| Desktops to show | "All" follows however many KWin has. You can also hide desktops with no windows. |
| Pill | Turn it off, or turn off the stretch so it slides in one piece. |
| Tinted backgrounds | For desktops that have windows. |
| Labels | Numbers, desktop names (as written, UPPERCASE, lowercase or First letter), a dot, or nothing. |
| Icons per desktop | For example `1=internet-web-browser,2=utilities-terminal`. Any icon name from your icon theme works. |
| Windows | App icons or small dots, how many to show before "+2", and apps to leave out (by app id, e.g. `org.kde.krunner`). |
| Scrolling | Scroll to switch desktops. |
| Per-screen desktops | If KWin gives each screen its own current desktop, the widget follows the screen its panel is on. |

Only windows in your current Activity count, and windows pinned to all desktops don't.

## Related projects

Goes well with [m3-widgets](https://github.com/FarPrince/m3-widgets) (desktop widgets), [m3-panel](https://github.com/FarPrince/m3-panel) (more panel widgets) and [m3-launcher](https://github.com/FarPrince/m3-launcher), but works fine alone.

## Contributing

The whole widget is in [`contents/ui/main.qml`](contents/ui/main.qml). The settings page is [`configGeneral.qml`](contents/ui/configGeneral.qml) and the settings themselves are in [`main.xml`](contents/config/main.xml). [CLAUDE.md](CLAUDE.md) explains how the code fits together.

One trap: don't name a QML property `on` followed by a capital letter, like `onPrimary`. QML takes it for a signal handler and the property silently stays black. That's why colours here are called `textOnPrimary` and so on.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
