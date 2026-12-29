import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

AnimatedPopupWindow {
    id: bluetoothMenu

    signal backRequested()

    readonly property int menuContentHeight: Math.min(
        560,
        320 + Bluetooth.pairedDevices.length * 70 + Bluetooth.availableDevices.length * 64
    )
    property string pendingForgetAddress: ""

    implicitWidth: 420
    contentHeight: menuContentHeight
    color: "transparent"

    onPopupOpenChanged: {
        if (popupOpen)
            Bluetooth.refreshDevices();
        else
            Bluetooth.stopDiscovery();
    }

    function deviceIcon(iconName) {
        const name = String(iconName || "").toLowerCase();
        if (name.includes("headset") || name.includes("headphone"))
            return Icons.headphones;
        if (name.includes("speaker") || name.includes("audio"))
            return Icons.speaker;
        if (name.includes("keyboard"))
            return Icons.keyboard;
        if (name.includes("mouse"))
            return Icons.mouse;
        if (name.includes("gamepad") || name.includes("joystick"))
            return Icons.gamepad;
        if (name.includes("phone"))
            return Icons.phone;
        if (name.includes("watch"))
            return Icons.watch;
        if (name.includes("printer"))
            return Icons.printer;
        if (name.includes("camera"))
            return Icons.camera;
        return Icons.bluetooth;
    }

    anchor {
        window: panel
        rect.x: panel.width - bluetoothMenu.width - Appearance.margin
        rect.y: panel.height
    }

    Rectangle {
        width: parent.width
        height: bluetoothMenu.contentHeight
        radius: Appearance.radius
        color: Appearance.background
        border.color: Appearance.borderSubtle
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Appearance.margin
            spacing: Appearance.margin

            RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.margin

                ShellButton {
                    icon: Icons.caretLeft
                    tooltip: "Back to control center"
                    onClicked: bluetoothMenu.backRequested()
                }

                Text {
                    text: Icons.bluetooth
                    color: Bluetooth.enabled ? Appearance.accentHover : Appearance.muted
                    font.family: Icons.font
                    font.pixelSize: Appearance.fontSize
                }

                ColumnLayout {
                    spacing: 0

                    Text {
                        text: "Bluetooth"
                        color: Appearance.foreground
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.fontSize
                    }

                    Text {
                        text: !Bluetooth.available ? "Unavailable"
                            : Bluetooth.enabled ? "On" : "Off"
                        color: Bluetooth.enabled ? Appearance.accentHover : Appearance.muted
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.smallFontSize
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                ShellButton {
                    icon: Icons.sync
                    tooltip: "Refresh Bluetooth devices"
                    enabled: Bluetooth.available && !Bluetooth.busy
                    onClicked: Bluetooth.refreshDevices()
                }

                AdwaitaSwitch {
                    checked: Bluetooth.enabled
                    enabled: Bluetooth.available && !Bluetooth.busy
                    onToggled: (value) => Bluetooth.setBluetoothEnabled(value)
                }
            }

            ScrollView {
                id: deviceScroll

                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth
                ScrollBar.vertical.policy: ScrollBar.AsNeeded

                ColumnLayout {
                    width: deviceScroll.availableWidth
                    spacing: Appearance.margin

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "Paired devices"
                            color: Appearance.foreground
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.fontSize
                            Layout.fillWidth: true
                        }

                        Text {
                            text: `${Bluetooth.pairedDevices.length}`
                            color: Appearance.muted
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.smallFontSize
                        }
                    }

                    Repeater {
                        model: Bluetooth.pairedDevices

                        delegate: Rectangle {
                            id: pairedDeviceRow

                            required property var modelData

                            Layout.fillWidth: true
                            implicitHeight: 62
                            radius: Appearance.radius
                            color: modelData.connected ? Appearance.accentSubtle : Appearance.backgroundRaised
                            border.color: modelData.connected ? Appearance.accent : Appearance.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Appearance.margin
                                anchors.rightMargin: Appearance.margin
                                spacing: Appearance.margin

                                Text {
                                    text: bluetoothMenu.deviceIcon(pairedDeviceRow.modelData.icon)
                                    color: pairedDeviceRow.modelData.connected ? Appearance.accentHover : Appearance.foreground
                                    font.family: Icons.font
                                    font.pixelSize: Appearance.fontSize
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Text {
                                        text: pairedDeviceRow.modelData.name
                                        color: Appearance.foreground
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: Appearance.smallFontSize
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: (pairedDeviceRow.modelData.connected ? "Connected" : "Not connected")
                                            + (pairedDeviceRow.modelData.battery >= 0
                                                ? ` · ${pairedDeviceRow.modelData.battery}%`
                                                : "")
                                        color: pairedDeviceRow.modelData.connected ? Appearance.accentHover : Appearance.muted
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: Appearance.smallFontSize
                                    }
                                }

                                ShellButton {
                                    label: pairedDeviceRow.modelData.connected ? "Disconnect" : "Connect"
                                    enabled: Bluetooth.enabled && !Bluetooth.busy
                                    onClicked: {
                                        if (pairedDeviceRow.modelData.connected)
                                            Bluetooth.disconnectDevice(pairedDeviceRow.modelData.address);
                                        else
                                            Bluetooth.connectDevice(pairedDeviceRow.modelData.address);
                                    }
                                }

                                ShellButton {
                                    icon: Icons.trash
                                    label: bluetoothMenu.pendingForgetAddress === pairedDeviceRow.modelData.address
                                        ? "Confirm" : "Forget"
                                    tooltip: bluetoothMenu.pendingForgetAddress === pairedDeviceRow.modelData.address
                                        ? "Click again to forget this device"
                                        : "Forget this paired device"
                                    enabled: Bluetooth.enabled && !Bluetooth.busy
                                    onClicked: {
                                        if (bluetoothMenu.pendingForgetAddress === pairedDeviceRow.modelData.address) {
                                            bluetoothMenu.pendingForgetAddress = "";
                                            Bluetooth.removeDevice(pairedDeviceRow.modelData.address);
                                        } else {
                                            bluetoothMenu.pendingForgetAddress = pairedDeviceRow.modelData.address;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        visible: Bluetooth.pairedDevices.length === 0
                        text: Bluetooth.available
                            ? "No paired devices"
                            : "Bluetooth hardware is unavailable"
                        color: Appearance.muted
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.smallFontSize
                        Layout.fillWidth: true
                        Layout.leftMargin: Appearance.margin
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: Appearance.borderSubtle
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "Available devices"
                            color: Appearance.foreground
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.fontSize
                            Layout.fillWidth: true
                        }

                        BusyIndicator {
                            running: Bluetooth.discovering
                            visible: running
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                        }

                        Text {
                            visible: Bluetooth.discovering
                            text: "Searching…"
                            color: Appearance.muted
                            font.family: Appearance.fontFamily
                            font.pixelSize: Appearance.smallFontSize
                        }

                        ShellButton {
                            icon: Bluetooth.discovering ? Icons.cancel : Icons.plus
                            label: Bluetooth.discovering ? "Stop finding" : "Find devices"
                            Layout.alignment: Qt.AlignRight
                            enabled: Bluetooth.available && Bluetooth.enabled && !Bluetooth.busy
                            tooltip: Bluetooth.discovering
                                ? "Stop searching for devices"
                                : "Search for nearby Bluetooth devices"
                            onClicked: {
                                if (Bluetooth.discovering)
                                    Bluetooth.stopDiscovery();
                                else
                                    Bluetooth.startDiscovery();
                            }
                        }
                    }

                    Repeater {
                        model: Bluetooth.availableDevices

                        delegate: Rectangle {
                            id: availableDeviceRow

                            required property var modelData

                            Layout.fillWidth: true
                            implicitHeight: 56
                            radius: Appearance.radius
                            color: Appearance.backgroundRaised
                            border.color: Appearance.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Appearance.margin
                                anchors.rightMargin: Appearance.margin
                                spacing: Appearance.margin

                                Text {
                                    text: bluetoothMenu.deviceIcon(availableDeviceRow.modelData.icon)
                                    color: Appearance.foreground
                                    font.family: Icons.font
                                    font.pixelSize: Appearance.fontSize
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Text {
                                        text: availableDeviceRow.modelData.name
                                        color: Appearance.foreground
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: Appearance.smallFontSize
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: "Not paired"
                                        color: Appearance.muted
                                        font.family: Appearance.fontFamily
                                        font.pixelSize: Appearance.smallFontSize
                                    }
                                }

                                ShellButton {
                                    label: "Pair"
                                    enabled: Bluetooth.enabled && !Bluetooth.busy
                                    onClicked: Bluetooth.pairDevice(availableDeviceRow.modelData.address)
                                }
                            }
                        }
                    }

                    Text {
                        visible: Bluetooth.availableDevices.length === 0 && !Bluetooth.discovering
                        text: !Bluetooth.available
                            ? "Bluetooth hardware is unavailable"
                            : !Bluetooth.enabled
                                ? "Turn Bluetooth on to discover devices"
                                : "No available devices"
                        color: Appearance.muted
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.smallFontSize
                        Layout.fillWidth: true
                        Layout.leftMargin: Appearance.margin
                    }

                    Text {
                        text: Bluetooth.error || Bluetooth.notice || " "
                        color: Bluetooth.error ? Appearance.red : Appearance.accentHover
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.smallFontSize
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
