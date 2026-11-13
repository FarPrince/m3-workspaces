# M3 Workspaces

A Material 3 Expressive workspace switcher for KDE Plasma 6 panels, for KWin virtual desktops. QML only.

- A sliding, stretching pill marks the current desktop, in Material's dark-scheme tones of your accent colour: a pale pill with a deep label.
- Desktops with windows get a tinted background, and neighbouring ones join into a single shape.
- Each desktop shows icons (or dots) for its windows. Scroll over the widget to switch desktops.

Settings: how many desktops to show, whether to show empty ones, the pill and its trail, labels (number, name, dot, none) and capitalisation, per-desktop icons, window icons or dots and how many, ignored apps, and per-screen desktops.

It pairs with [m3-widgets](https://github.com/FarPrince/m3-widgets) (desktop widgets) and [m3-launcher](https://github.com/FarPrince/m3-launcher), but works on its own.

## Install

Back up `~/.config/plasma-org.kde.plasma.desktop-appletsrc` first, then run these from this folder:

```
plasmawindowed org.m3.workspaces                    # try it in a window (after installing)
kpackagetool6 -t Plasma/Applet -i .                 # install for your user
kpackagetool6 -t Plasma/Applet -u .                 # update after a change
systemctl --user restart plasma-plasmashell         # make the panel load the update
kpackagetool6 -t Plasma/Applet -r org.m3.workspaces # remove
```

To add it to a panel, open the panel's edit mode, choose Add Widgets and search for "M3 Workspaces".

## Notes

- Don't name a QML property `on` followed by a capital letter, such as `onPrimary`. QML reads it as a signal handler, and the property silently stays black. The colour roles here are named `textOnPrimary` and so on for that reason.
- The panel keeps the old code until plasmashell restarts. Logging out and back in also reloads it.

## Layout

- `metadata.json`: the package.
- `contents/ui/main.qml`: the widget.
- `contents/ui/configGeneral.qml`, `contents/config/`: its settings page and settings.

## Licence

GPL-3.0-or-later.
