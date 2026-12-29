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

RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.margin

                Repeater {
                    model: [
                        {
                            "name": "CPU",
                            "value": SystemInfo.cpuUsage,
                            "details": SystemInfo.diagnosticsAvailable
                                ? `${SystemInfo.cpuCores} logical cores`
                                : SystemInfo.diagnosticsError || "Reading diagnostics..."
                        },
                        {
                            "name": "RAM",
                            "value": SystemInfo.diagnosticsAvailable && SystemInfo.memoryTotal > 0
                                ? Math.round(SystemInfo.memoryUsed * 100 / SystemInfo.memoryTotal)
                                : 0,
                            "details": SystemInfo.diagnosticsAvailable
                                ? `Used ${SystemInfo.formatSize(SystemInfo.memoryUsed)} of ${SystemInfo.formatSize(SystemInfo.memoryTotal)}\nAvailable ${SystemInfo.formatSize(SystemInfo.memoryTotal - SystemInfo.memoryUsed)}`
                                : SystemInfo.diagnosticsError || "Reading diagnostics..."
                        },
                        {
                            "name": "Disk",
                            "value": SystemInfo.diagnosticsAvailable && SystemInfo.diskTotal > 0
                                ? Math.round(SystemInfo.diskUsed * 100 / SystemInfo.diskTotal)
                                : 0,
                            "details": SystemInfo.diagnosticsAvailable
                                ? `Root filesystem\nUsed ${SystemInfo.formatSize(SystemInfo.diskUsed)} of ${SystemInfo.formatSize(SystemInfo.diskTotal)}\nFree ${SystemInfo.formatSize(SystemInfo.diskTotal - SystemInfo.diskUsed)}`
                                : SystemInfo.diagnosticsError || "Reading diagnostics..."
                        }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        implicitHeight: 104
                        radius: Appearance.radius
                        color: Appearance.backgroundRaised
                        border.color: Appearance.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            Item {
                                Layout.alignment: Qt.AlignHCenter
                                implicitWidth: 56
                                implicitHeight: 56

                                Canvas {
                                    id: gaugeCanvas

                                    property int usagePercent: modelData.value

                                    anchors.fill: parent
                                    onUsagePercentChanged: requestPaint()
                                    onPaint: {
                                        const context = getContext("2d");
                                        const center = width / 2;
                                        const radius = center - 4;

                                        context.clearRect(0, 0, width, height);
                                        context.lineWidth = 4;
                                        context.lineCap = "round";
                                        context.beginPath();
                                        context.strokeStyle = Appearance.borderSubtle;
                                        context.arc(center, center, radius, 0, 2 * Math.PI);
                                        context.stroke();

                                        context.beginPath();
                                        context.strokeStyle = Appearance.accent;
                                        context.arc(center, center, radius, -Math.PI / 2,
                                            -Math.PI / 2 + 2 * Math.PI * Math.max(0, Math.min(100, usagePercent)) / 100);
                                        context.stroke();
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: SystemInfo.diagnosticsAvailable ? `${modelData.value}%` : "--"
                                    color: Appearance.foreground
                                    font.family: Appearance.fontFamily
                                    font.pixelSize: Appearance.smallFontSize
                                }
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.name
                                color: Appearance.foreground
                                font.family: Appearance.fontFamily
                                font.pixelSize: Appearance.smallFontSize
                            }
                        }

                        MouseArea {
                            id: diagnosticsMouseArea

                            anchors.fill: parent
                            hoverEnabled: true

                            ToolTip {
                                visible: diagnosticsMouseArea.containsMouse
                                text: modelData.details
                                delay: 500

                                contentItem: Text {
                                    text: modelData.details
                                    font.family: Appearance.fontFamily
                                    font.pixelSize: Appearance.smallFontSize
                                    color: Appearance.foreground
                                }

                                background: Rectangle {
                                    color: Appearance.backgroundRaised
                                    border.color: Appearance.borderSubtle
                                    border.width: 1
                                    radius: Appearance.radius
                                }

                                padding: Appearance.margin
                            }
                        }
                    }
                }
            }

        }

    }

}
