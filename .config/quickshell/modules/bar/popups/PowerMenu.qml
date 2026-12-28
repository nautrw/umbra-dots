import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.modules.common

Item {
    id: root

    visible: false

    readonly property var actions: [
        { label: "Lock", glyph: Icons.lock, command: ["swaylock"], key: Qt.Key_L},
        { label: "Logout", glyph: Icons.logout, command: ["mmsg", "dispatch", "quit"], key: Qt.Key_E},
        { label: "Suspend", glyph: Icons.suspend, command: ["systemctl", "suspend"], key: Qt.Key_U},
        { label: "Shutdown", glyph: Icons.power, command: ["systemctl", "poweroff"], key: Qt.Key_S},
        { label: "Reboot", glyph: Icons.reboot, command: ["systemctl", "reboot"], key: Qt.Key_R},
        { label: "Cancel", glyph: Icons.x, command: [], key: Qt.Key_Escape}
    ]

    function executeAction(action) {
        root.visible = false

        if (action.command.length > 0) {
            Qt.callLater(function() {
                Quickshell.execDetached(action.command)
            })
        }
    }

    function keyName(key) {
        switch (key) {
            case Qt.Key_L: return "L"
            case Qt.Key_E: return "E"
            case Qt.Key_U: return "U"
            case Qt.Key_S: return "S"
            case Qt.Key_R: return "R"
            case Qt.Key_Escape: return "Esc"
            default: return ""
        }
    }

    IpcHandler {
        target: "powerMenu"

        function toggle(): void {
            root.visible = !root.visible
        }

        function open(): void {
            root.visible = true
        }

        function close(): void {
            root.visible = false
        }
    }

    Variants {
        model: Quickshell.screens

        Loader {
            id: loader

            required property var modelData

            active: root.visible

            sourceComponent: PanelWindow {
                screen: loader.modelData

                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }

                color: "transparent"
                exclusiveZone: 0
                exclusionMode: ExclusionMode.Ignore
                focusable: true

                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

                FocusScope {
                    anchors.fill: parent
                    focus: true

                    Keys.onEscapePressed: root.visible = false

                    Rectangle {
                        anchors.fill: parent
                        color: "#B3000000"

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.visible = false
                        }
                    }

                    Keys.onPressed: event => {
                        for (let action of root.actions) {
                            if (event.key === action.key) {
                                root.executeAction(action)
                                event.accepted = true
                                return
                            }
                        }

                        event.accepted = false
                    }

                    GridLayout {
                        anchors.centerIn: parent
                        columns: 3
                        columnSpacing: 12
                        rowSpacing: 12

                        Repeater {
                            model: actions

                            delegate: Rectangle {
                                id: tile

                                required property var modelData

                                Layout.preferredWidth: 190
                                Layout.preferredHeight: 165

                                radius: Appearance.radius
                                color: mouse.containsMouse
                                ? Appearance.elevatedHover
                                : Appearance.elevated

                                border.color: Appearance.borderSubtle
                                border.width: 1

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 8

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter

                                        text: tile.modelData.glyph
                                        font.pixelSize: 42
                                        font.family: Icons.font
                                        color: Appearance.foreground
                                    }

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter

                                        text: tile.modelData.label
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: Appearance.fontSize
                                        color: Appearance.foreground
                                    }

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter

                                        text: root.keyName(tile.modelData.key)
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: Appearance.fontSize - 2
                                        color: Appearance.subtle
                                    }
                                }

                                MouseArea {
                                    id: mouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        root.executeAction(tile.modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
