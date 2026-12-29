import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

AnimatedPopupWindow {
    id: controlCenterWindow

    signal wifiMenuRequested()
    signal bluetoothMenuRequested()
    signal powerMenuRequested()

    implicitWidth: 400
    contentHeight: centerColumn.implicitHeight + Appearance.margin * 2
    color: "transparent"

    anchor {
        window: panel
        rect.x: (panel.width - controlCenterWindow.width - Appearance.margin)
        rect.y: panel.height
    }

    Rectangle {
        width: parent.width
        height: controlCenterWindow.contentHeight
        radius: Appearance.radius
        color: Appearance.background
        border.color: Appearance.borderSubtle
        border.width: 1

        ColumnLayout {
            id: centerColumn

            anchors.fill: parent
            anchors.margins: Appearance.margin
            spacing: Appearance.margin

            RowLayout {
                Item {
                    Layout.fillWidth: true
                }

                ShellButton {
                    icon: Icons.camera
                    enabled: true
                    tooltip: "Take a screenshot:\nLeft click jjits to copy\nRight click to save to ~/Pictures/Screenshots"

                    onClicked: (event) => {
                        PopupManager.close(controlCenterWindow)

                        if (event.button === Qt.LeftButton) {
                            Quickshell.execDetached(["sh", "-c", "grim -g \"$(slurp)\" - | wl-copy"])
                        } else {
                            Quickshell.execDetached(["sh", "-c", "grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"])
                        }
                    }
                }

                ShellButton {
                    icon: Icons.lock
                    enabled: true
                    tooltip: "Lock session"
                    onClicked: {
                        // grabFocus breaks swaylock focus so its necessary to
                        // close the popup
                        PopupManager.close(controlCenterWindow, true)
                        Quickshell.execDetached([
                            "swaylock"
                        ])
                    }
                }

                ShellButton {
                    icon: Icons.idleInhibitorIcon
                    enabled: true
                    tooltip: `Idle inhibitor ${IdleInhibitorControl.enabled ? "enabled" : "disabled"}`
                    onClicked: {
                        IdleInhibitorControl.toggleIdleInhibitor()
                    }
                }

                ShellButton {
                    icon: Icons.power
                    tooltip: "Show power menu"
                    enabled: true
                    onClicked: {
                        powerMenuRequested()
                    }
                }

            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: Icons.volumeIcon
                    color: Appearance.foreground
                    font.family: Icons.font
                    font.pixelSize: Appearance.fontSize
                }

                ProgressBar {
                    Layout.fillWidth: true
                    interactive: true

                    progress: {
                        const value = Math.round(Audio.volume * 100);
                        return value / 100;
                    }

                    onSeekRequested: (value) => {
                        Audio.setVolume(value)
                    }
                }

                Text {
                    text: `${Math.round(Audio.volume * 100)}%`
                    color: Appearance.muted
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSize
                }

            }

Rectangle {
                id: wifiCard

                Layout.fillWidth: true
                implicitHeight: 56
                radius: Appearance.radius
                color: Network.wifiEnabled ? Appearance.accent : Appearance.backgroundRaised
                border.color: Network.wifiEnabled ? Appearance.accent : Appearance.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Appearance.margin
                    anchors.rightMargin: Appearance.margin
                    spacing: Appearance.margin

                    Text {
                        text: Icons.wifiStatusIcon
                        color: Appearance.accentForeground
                        font.family: Icons.font
                        font.pixelSize: Appearance.fontSize
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            text: Network.connectedSsid || "Wi-Fi"
                            color: Appearance.accentForeground
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.fontSize
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: Network.connectedSsid ? "Connected" : (Network.wifiEnabled ? "Choose a network" : "Off")
                            color: Network.wifiEnabled ? Appearance.accentForeground : Appearance.muted
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.smallFontSize
                        }
                    }

                    Text {
                        text: Icons.caretRight
                        color: Network.wifiEnabled ? Appearance.accentForeground : Appearance.muted
                        font.family: Icons.font
                        font.pixelSize: Appearance.fontSize
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            if (!Network.busy)
                                Network.setWifiEnabled(!Network.wifiEnabled)
                        } else {
                            controlCenterWindow.wifiMenuRequested()
                        }
                    }
                }
            }

            Rectangle {
                id: bluetoothCard

                Layout.fillWidth: true
                implicitHeight: 56
                radius: Appearance.radius
                color: Bluetooth.connectedDevices.length > 0 ? Appearance.accent : Appearance.backgroundRaised
                border.color: Bluetooth.connectedDevices.length > 0 ? Appearance.accent : Appearance.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Appearance.margin
                    anchors.rightMargin: Appearance.margin
                    spacing: Appearance.margin

                    Text {
                        text: Icons.bluetoothStatusIcon
                        color: Bluetooth.connectedDevices.length > 0 ? Appearance.accentForeground : Appearance.muted
                        font.family: Icons.font
                        font.pixelSize: Appearance.fontSize
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            text: "Bluetooth"
                            color: Bluetooth.connectedDevices.length > 0 ? Appearance.accentForeground : Appearance.foreground
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.fontSize
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: !Bluetooth.available ? "Unavailable"
                                : Bluetooth.connectedDevices.length > 0
                                    ? `${Bluetooth.connectedDevices.length} connected`
                                    : Bluetooth.enabled ? "Not connected" : "Off"
                            color: Bluetooth.connectedDevices.length > 0 ? Appearance.accentForeground : Appearance.muted
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.smallFontSize
                        }
                    }

                    Text {
                        text: Icons.caretRight
                        color: Bluetooth.connectedDevices.length > 0 ? Appearance.accentForeground : Appearance.muted
                        font.family: Icons.font
                        font.pixelSize: Appearance.fontSize
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            if (Bluetooth.available && !Bluetooth.busy)
                                Bluetooth.toggleBluetooth();
                        } else {
                            controlCenterWindow.bluetoothMenuRequested();
                        }
                    }
                }
            }

        }

    }

}
