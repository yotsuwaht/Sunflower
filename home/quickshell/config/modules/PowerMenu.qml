import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../core" as Core

PanelWindow {
    id: menu

    property bool opened: false
    property string confirmAction: ""

    readonly property real orbitRadius: 185
    readonly property int buttonSize: 112

    visible: opened
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: 0
        bottom: 0
         left: 0
        right: 0
    }

    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    WlrLayershell.namespace: "sunflower-power-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened
    ? WlrKeyboardFocus.OnDemand
    : WlrKeyboardFocus.None

    function dismiss() {
        confirmAction = "";
        opened = false;
    }

    function toggleMenu() {
        if (opened)
            dismiss();
        else
            opened = true;
    }

    function activate(action) {
        if (action === "reboot" || action === "shutdown") {
            if (confirmAction !== action) {
                confirmAction = action;
                return;
            }
        }

        dismiss();

        switch (action) {
        case "lock":
            Quickshell.execDetached(["hyprlock"]);
            break;
        case "logout":
            Quickshell.execDetached(["hyprctl", "dispatch", "exit"]);
            break;
        case "suspend":
            Quickshell.execDetached([
        "sh",
        "-c",
        "hyprlock & sleep 2; systemctl suspend"
    ]);
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "shutdown":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        }
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            menu.toggleMenu();
        }

        function open(): void {
            menu.opened = true;
        }

        function close(): void {
            menu.dismiss();
        }

        function inspect(): void {
            Quickshell.execDetached([
             "sh", "-c",
            "hyprctl layers > /tmp/power-menu-layers.txt"
        ]);
}

     }

    onOpenedChanged: {
    if (opened)
        focusItem.forceActiveFocus();
    }

    Item {
        id: focusItem

        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: menu.dismiss()

        Rectangle {
             anchors.fill: parent
             color: Qt.rgba(
             Core.Theme.background.r,
            Core.Theme.background.g,
            Core.Theme.background.b,
            0.01
            )
        }

        MouseArea {
            anchors.fill: parent
            onClicked: menu.dismiss()
        }

        Repeater {
            model: [
                { id: "lock", label: "Lock", icon: "" },
                { id: "logout", label: "Log out", icon: "⇥" },
                { id: "suspend", label: "Suspend", icon: "☾" },
                { id: "reboot", label: "Reboot", icon: "↻" },
                { id: "shutdown", label: "Shut down", icon: "⏻" }
            ]

            delegate: Rectangle {
                id: actionButton

                required property var modelData
                required property int index

                width: menu.buttonSize
                height: menu.buttonSize
                radius: width / 2

                x: focusItem.width / 2
                    + Math.cos((-90 + index * 72) * Math.PI / 180)
                    * menu.orbitRadius - width / 2

                y: focusItem.height / 2
                    + Math.sin((-90 + index * 72) * Math.PI / 180)
                    * menu.orbitRadius - height / 2

                color: mouse.containsMouse
                    ? Core.Theme.surfaceHover
                    : Core.Theme.surfaceGlass

                border.width: Math.max(1, Core.Theme.borderWidth)
                border.color: menu.confirmAction === modelData.id
                    ? Core.Theme.error
                    : Core.Theme.border

                Behavior on color {
                    ColorAnimation {
                        duration: Core.Theme.durFast
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter

                        text: actionButton.modelData.icon
                        color: menu.confirmAction === actionButton.modelData.id
                            ? Core.Theme.error
                            : Core.Theme.accent

                        font.family: Core.Theme.iconFont
                        font.pixelSize: 28
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter

                        text: menu.confirmAction === actionButton.modelData.id
                            ? "Confirm " + actionButton.modelData.label
                            : actionButton.modelData.label

                        color: Core.Theme.foreground
                        font.family: Core.Theme.fontMono
                        font.pixelSize: Core.Theme.fontSizeSmall
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: menu.activate(actionButton.modelData.id)
                }
            }
        }
    }
}
