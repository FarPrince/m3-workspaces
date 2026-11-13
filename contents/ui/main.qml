// M3 Expressive workspace switcher for KWin virtual desktops, for a
// horizontal (or vertical) Plasma panel. QML only, no native code.
//
// NOT INSTALLED OR TESTED. Written for later; install only when you decide to:
//   kpackagetool6 -t Plasma/Applet -i plasmoid/org.m3.workspaces
// and remove with:
//   kpackagetool6 -t Plasma/Applet -r org.m3.workspaces
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.plasma.workspace.dbus as DBus

PlasmoidItem {
    id: root

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property var cfg: Plasmoid.configuration
    preferredRepresentation: fullRepresentation

    // ---- desktops -------------------------------------------------------------

    TaskManager.VirtualDesktopInfo { id: desktops }

    // Screen this panel is on, for per-monitor desktops.
    readonly property string screenName: Screen.name
    onScreenNameChanged: refreshCurrent()
    property var current: desktops.currentDesktop
    function refreshCurrent() {
        current = cfg.perMonitor && screenName ? desktops.currentDesktopByScreenName(screenName) : desktops.currentDesktop;
    }
    Connections {
        target: desktops
        function onCurrentDesktopChanged() { root.refreshCurrent(); }
        function onCurrentDesktopForScreenChanged(name) { if (name === root.screenName) root.refreshCurrent(); }
    }
    Connections { target: root.cfg; function onPerMonitorChanged() { root.refreshCurrent(); } }

    readonly property var ids: {
        const all = desktops.desktopIds || [];
        return cfg.shown > 0 ? all.slice(0, cfg.shown) : all;
    }
    readonly property int currentIndex: ids.indexOf(current)

    readonly property var ignored: String(cfg.ignoredClasses || "").split(",").map(s => s.trim().toLowerCase()).filter(s => s)
    readonly property var iconMap: {
        const m = {};
        for (const part of String(cfg.workspaceIcons || "").split(",")) {
            const kv = part.split("=");
            if (kv.length === 2 && kv[0].trim()) m[kv[0].trim()] = kv[1].trim();
        }
        return m;
    }

    // KWin switches desktops by 1-based number over D-Bus.
    function activate(index) {
        if (index < 0 || index >= ids.length) return;
        DBus.SessionBus.asyncCall({
            service: "org.kde.KWin", path: "/KWin", iface: "org.kde.KWin", member: "setCurrentDesktop",
            arguments: [new DBus.int32(index + 1)], signature: "(i)"
        });
    }
    function step(delta) {
        const n = ids.length;
        if (!n) return;
        let i = currentIndex + delta;
        if (desktops.navigationWrappingAround) i = (i + n) % n;
        activate(Math.max(0, Math.min(n - 1, i)));
    }
    function labelFor(index) {
        const name = (desktops.desktopNames || [])[index] || String(index + 1);
        switch (cfg.displayType) {
        case 1: {
            const c = cfg.capitalisation;
            return c === 1 ? name.toUpperCase() : c === 2 ? name.toLowerCase()
                 : c === 3 ? name.charAt(0).toUpperCase() + name.slice(1).toLowerCase() : name;
        }
        case 2: case 3: return "";
        default: return String(index + 1);
        }
    }

    // ---- colours: Material roles taken from the Plasma colour scheme -----------

    // Material's dark-scheme roles from the accent's hue: a pale pill (tone 80)
    // with a deep number on it (tone 20). A grey accent stays grey.
    readonly property real accentHue: Math.max(0, Kirigami.Theme.highlightColor.hslHue)
    readonly property real accentSat: Kirigami.Theme.highlightColor.hslSaturation < 0.05 ? 0
        : Math.max(Kirigami.Theme.highlightColor.hslSaturation, 0.45)
    readonly property color primary: Qt.hsla(accentHue, accentSat, 0.80, 1)
    // Not named onPrimary: QML reads on + Capital as a signal handler, and the
    // property silently stays black.
    readonly property color textOnPrimary: Qt.hsla(accentHue, accentSat, 0.20, 1)
    readonly property color textOnSurface: Kirigami.Theme.textColor
    readonly property color textOnSurfaceVariant: Qt.alpha(Kirigami.Theme.textColor, 0.7)
    readonly property color container: Qt.alpha(Kirigami.Theme.textColor, 0.07)
    readonly property color occupied: Qt.tint(Qt.alpha(Kirigami.Theme.textColor, 0.13), Qt.alpha(primary, 0.18))

    // Material 3 Expressive motion (spatial: overshoot; effects: no overshoot).
    readonly property var spatial: [0.38, 1.21, 0.22, 1.0, 1.0, 1.0]
    readonly property var spatialFast: [0.42, 1.67, 0.21, 0.9, 1.0, 1.0]
    readonly property var effects: [0.34, 0.80, 0.34, 1.0, 1.0, 1.0]

    // ---- layout ---------------------------------------------------------------

    // Bumped when any workspace gains or loses windows, so neighbours re-check joins.
    property int busyRevision: 0

    readonly property real thickness: vertical ? width : height
    readonly property real slot: Math.max(22, Math.round(thickness * 0.66))

    fullRepresentation: Item {
        id: full

        // The panel sizes the widget from these hints on the representation.
        Layout.preferredWidth: root.vertical ? -1 : strip.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.preferredHeight: root.vertical ? strip.implicitHeight + Kirigami.Units.smallSpacing * 2 : -1
        Layout.minimumWidth: root.vertical ? -1 : Layout.preferredWidth
        Layout.minimumHeight: root.vertical ? Layout.preferredHeight : -1

        WheelHandler {
            enabled: root.cfg.scrollToSwitch
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            property real acc: 0
            onWheel: event => {
                acc += event.angleDelta.y || -event.angleDelta.x;
                if (Math.abs(acc) >= 120) { root.step(acc > 0 ? -1 : 1); acc = 0; }
            }
        }

        // Track behind the slots.
        Rectangle {
            id: track
            anchors.centerIn: parent
            width: root.vertical ? root.slot + 8 : strip.implicitWidth + 8
            height: root.vertical ? strip.implicitHeight + 8 : root.slot + 8
            radius: Math.min(width, height) / 2
            color: root.container
        }

        // Occupied backgrounds, drawn under the pill. They sit in their own layer
        // so the pill can go between them and the labels and window icons.
        Item {
            anchors.fill: parent
            Repeater {
                model: slots.count
                Rectangle {
                    required property int index
                    readonly property Item s: { slots.count; return slots.itemAt(index); }
                    readonly property real r: root.slot / 2
                    visible: !!s && s.visible && root.cfg.occupiedBg && s.busy
                    x: s ? strip.x + s.x : 0
                    y: s ? strip.y + s.y : 0
                    width: s ? s.width : 0
                    height: s ? s.height : 0
                    color: root.occupied
                    // Rounded ends only where the shape ends: before the first and after the last joined slot.
                    topLeftRadius: s && s.joinPrev ? 0 : r
                    topRightRadius: s && (root.vertical ? s.joinPrev : s.joinNext) ? 0 : r
                    bottomLeftRadius: s && (root.vertical ? s.joinNext : s.joinPrev) ? 0 : r
                    bottomRightRadius: s && s.joinNext ? 0 : r
                }
            }
        }

        // The current-workspace pill. With the trail on, the edge moving
        // toward the target leads and the other follows, so it stretches.
        Rectangle {
            id: pill
            visible: root.cfg.activeIndicator && root.currentIndex >= 0 && !!target
            readonly property Item target: { slots.count; return slots.itemAt(Math.max(0, root.currentIndex)); }
            readonly property real a: target ? (root.vertical ? target.y : target.x) + (root.vertical ? strip.y : strip.x) : 0
            readonly property real b: target ? a + (root.vertical ? target.height : target.width) : 0
            property real lead: a
            property real tail: b
            Behavior on lead { NumberAnimation { duration: root.cfg.activeTrail ? 260 : 400; easing.type: Easing.BezierSpline; easing.bezierCurve: root.cfg.activeTrail ? root.spatialFast : root.spatial } }
            Behavior on tail { NumberAnimation { duration: root.cfg.activeTrail ? 460 : 400; easing.type: Easing.BezierSpline; easing.bezierCurve: root.spatial } }
            x: root.vertical ? track.x + 4 : Math.min(lead, tail)
            y: root.vertical ? Math.min(lead, tail) : track.y + 4
            width: root.vertical ? root.slot : Math.abs(tail - lead)
            height: root.vertical ? Math.abs(tail - lead) : root.slot
            radius: root.slot / 2
            color: root.primary
            z: 1
        }

        Grid {
            id: strip
            anchors.centerIn: parent
            z: 2  // labels and window icons above the pill
            rows: root.vertical ? -1 : 1
            columns: root.vertical ? 1 : -1
            spacing: 0

            Repeater {
                id: slots
                model: root.ids

                Item {
                    id: ws
                    required property var modelData
                    required property int index
                    readonly property bool active: index === root.currentIndex
                    readonly property string wsIcon: root.iconMap[String(index + 1)] || ""
                    readonly property string label: root.labelFor(index)
                    // Windows on this workspace that count (not on all desktops, not ignored).
                    readonly property var windows: {
                        ws.revision;
                        const out = [];
                        for (let i = 0; i < counter.count; i++) {
                            const w = counter.itemAt(i);
                            if (w && w.counts) out.push(w);
                        }
                        return out;
                    }
                    readonly property bool busy: windows.length > 0
                    property int revision: 0
                    visible: root.cfg.showUnoccupied || busy || active
                    onBusyChanged: root.busyRevision++
                    onVisibleChanged: root.busyRevision++
                    function neighbourBusy(i) { root.busyRevision; const n = slots.itemAt(i); return !!n && n.busy && n.visible; }

                    // Occupied workspaces next to each other join into one shape.
                    readonly property bool joinPrev: busy && neighbourBusy(index - 1)
                    readonly property bool joinNext: busy && neighbourBusy(index + 1)

                    readonly property real content: (ws.wsIcon ? root.slot * 0.6 : labelText.visible ? labelText.implicitWidth : root.cfg.displayType === 2 ? 6 : 0)
                        + (icons.visible ? icons.implicitWidth + (ws.wsIcon || labelText.visible ? 4 : 0) : 0)
                    implicitWidth: root.vertical ? root.slot : Math.max(root.slot, content + root.slot * 0.6)
                    implicitHeight: root.vertical ? Math.max(root.slot, (icons.visible ? icons.implicitHeight + 4 : 0) + root.slot * 0.7) : root.slot

                    // Tasks on this desktop, counted per window.
                    TaskManager.TasksModel {
                        id: tasks
                        groupMode: TaskManager.TasksModel.GroupDisabled
                        filterByVirtualDesktop: true
                        virtualDesktop: ws.modelData
                        filterByActivity: true
                        filterByScreen: root.cfg.perMonitor
                        screenGeometry: Plasmoid.containment ? Plasmoid.containment.screenGeometry : Qt.rect(0, 0, 0, 0)
                        filterHidden: false
                        sortMode: TaskManager.TasksModel.SortVirtualDesktop
                    }
                    Repeater {
                        id: counter
                        model: tasks
                        delegate: Item {
                            required property var model
                            readonly property string appId: String(model.AppId || "").toLowerCase()
                            readonly property bool counts: model.IsWindow === true && model.IsOnAllVirtualDesktops !== true
                                && model.SkipPager !== true && root.ignored.indexOf(appId) < 0
                            readonly property var icon: model.decoration
                        }
                        onCountChanged: ws.revision++
                    }

                    Grid {
                        anchors.centerIn: parent
                        rows: root.vertical ? -1 : 1
                        columns: root.vertical ? 1 : -1
                        spacing: 4
                        verticalItemAlignment: Grid.AlignVCenter
                        horizontalItemAlignment: Grid.AlignHCenter

                        Kirigami.Icon {
                            visible: ws.wsIcon !== ""
                            source: ws.wsIcon
                            width: root.slot * 0.6; height: width
                            color: ws.active ? root.textOnPrimary : root.textOnSurface
                            isMask: true
                        }
                        Text {
                            id: labelText
                            visible: ws.wsIcon === "" && ws.label !== ""
                            text: ws.label
                            color: ws.active && root.cfg.activeIndicator ? root.textOnPrimary : ws.busy ? root.textOnSurface : root.textOnSurfaceVariant
                            font.pixelSize: Math.round(root.slot * 0.42)
                            font.weight: ws.active ? Font.Bold : Font.Medium
                            Behavior on color { ColorAnimation { duration: 200 } }
                        }
                        // Dot label (displayType 2), or the only mark of an empty workspace.
                        Rectangle {
                            visible: ws.wsIcon === "" && root.cfg.displayType === 2
                            width: ws.busy || ws.active ? 8 : 6; height: width; radius: width / 2
                            color: ws.active && root.cfg.activeIndicator ? root.textOnPrimary : root.textOnSurfaceVariant
                        }
                        Row {
                            id: icons
                            visible: root.cfg.showWindows && ws.busy
                            spacing: 2
                            Repeater {
                                model: ws.windows.slice(0, Math.max(1, root.cfg.maxWindowIcons))
                                delegate: Item {
                                    required property var modelData
                                    width: root.cfg.windowIcons ? Math.round(root.slot * 0.55) : 6
                                    height: Math.round(root.slot * 0.55)
                                    Kirigami.Icon {
                                        visible: root.cfg.windowIcons
                                        anchors.fill: parent
                                        source: parent.modelData.icon
                                    }
                                    Rectangle {
                                        visible: !root.cfg.windowIcons
                                        anchors.centerIn: parent
                                        width: 5; height: 5; radius: 2.5
                                        color: ws.active && root.cfg.activeIndicator ? root.textOnPrimary : root.textOnSurfaceVariant
                                    }
                                }
                            }
                            Text {
                                visible: ws.windows.length > root.cfg.maxWindowIcons
                                text: "+" + (ws.windows.length - root.cfg.maxWindowIcons)
                                color: ws.active && root.cfg.activeIndicator ? root.textOnPrimary : root.textOnSurfaceVariant
                                font.pixelSize: Math.round(root.slot * 0.34)
                                height: Math.round(root.slot * 0.55)
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    // Press: the slot squeezes a little, Material's expressive press.
                    scale: tap.pressed ? 0.92 : 1
                    Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: root.spatialFast } }
                    TapHandler { id: tap; onTapped: root.activate(ws.index) }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }

                    PlasmaCore.ToolTipArea {
                        anchors.fill: parent
                        mainText: (desktops.desktopNames || [])[ws.index] || ("Desktop " + (ws.index + 1))
                        subText: ws.windows.length === 0 ? "No windows"
                               : ws.windows.length === 1 ? "1 window" : ws.windows.length + " windows"
                    }
                }
            }
        }
    }

    Component.onCompleted: refreshCurrent()
}
