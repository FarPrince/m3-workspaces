// Settings page of the M3 workspace switcher (System Settings style form).
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_shown: shown.value
    property alias cfg_activeIndicator: activeIndicator.checked
    property alias cfg_activeTrail: activeTrail.checked
    property alias cfg_occupiedBg: occupiedBg.checked
    property alias cfg_showUnoccupied: showUnoccupied.checked
    property alias cfg_displayType: displayType.currentIndex
    property alias cfg_capitalisation: capitalisation.currentIndex
    property alias cfg_workspaceIcons: workspaceIcons.text
    property alias cfg_showWindows: showWindows.checked
    property alias cfg_maxWindowIcons: maxWindowIcons.value
    property alias cfg_windowIcons: windowIcons.checked
    property alias cfg_scrollToSwitch: scrollToSwitch.checked
    property alias cfg_perMonitor: perMonitor.checked
    property alias cfg_ignoredClasses: ignoredClasses.text

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: shown
            Kirigami.FormData.label: "Workspaces shown:"
            from: 0; to: 20
            textFromValue: v => v === 0 ? "All" : String(v)
        }
        QQC2.CheckBox { id: showUnoccupied; text: "Show empty workspaces" }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox { id: activeIndicator; Kirigami.FormData.label: "Current workspace:"; text: "Mark with a pill" }
        QQC2.CheckBox { id: activeTrail; text: "Stretch the pill while it moves"; enabled: activeIndicator.checked }
        QQC2.CheckBox { id: occupiedBg; text: "Tint workspaces that have windows" }

        Item { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: displayType
            Kirigami.FormData.label: "Label:"
            model: ["Number", "Desktop name", "Dot", "None"]
        }
        QQC2.ComboBox {
            id: capitalisation
            Kirigami.FormData.label: "Capitalisation:"
            enabled: displayType.currentIndex === 1
            model: ["As named", "UPPERCASE", "lowercase", "First letter"]
        }
        QQC2.TextField {
            id: workspaceIcons
            Kirigami.FormData.label: "Workspace icons:"
            placeholderText: "1=internet-web-browser,2=utilities-terminal"
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox { id: showWindows; Kirigami.FormData.label: "Windows:"; text: "Show each workspace's windows" }
        QQC2.CheckBox { id: windowIcons; text: "As app icons (otherwise dots)"; enabled: showWindows.checked }
        QQC2.SpinBox { id: maxWindowIcons; Kirigami.FormData.label: "Most shown:"; from: 1; to: 10; enabled: showWindows.checked }
        QQC2.TextField {
            id: ignoredClasses
            Kirigami.FormData.label: "Ignore apps:"
            placeholderText: "app ids, comma separated"
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox { id: scrollToSwitch; Kirigami.FormData.label: "Behaviour:"; text: "Scroll to switch workspace" }
        QQC2.CheckBox { id: perMonitor; text: "Follow this screen's desktop (per-screen desktops)" }
    }
}
