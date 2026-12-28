import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.modules.bar
import qs.modules.common
import qs.services

AnimatedPopupWindow {
    id: wifiMenu

    signal backRequested()
    signal passwordRequested()

    readonly property int maxNetworkListHeight: 360

    implicitWidth: 420
    contentHeight: wifiColumn.implicitHeight + Appearance.margin * 2
    color: "transparent"

    onPopupOpenChanged: {
        if (popupOpen)
            Network.scan()
    }

    function requestPassword(ssid) {
        if (Network.requestPassword(ssid))
            passwordRequested()
    }

    anchor {
        window: panel
        rect.x: panel.width - wifiMenu.width - Appearance.margin
        rect.y: panel.height
    }

    Rectangle {
        width: parent.width
        height: wifiMenu.contentHeight
        radius: Appearance.radius
        color: Appearance.background
        border.color: Appearance.borderSubtle
        border.width: 1

        ColumnLayout {
            id: wifiColumn

            anchors.fill: parent
            anchors.margins: Appearance.margin
            spacing: Appearance.margin

            RowLayout {
                Layout.fillWidth: true

                ShellButton {
                    icon: Icons.caretLeft
                    tooltip: "Back to control center"
                    onClicked: wifiMenu.backRequested()
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: "Wi-Fi"
                        color: Appearance.foreground
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.fontSize
                    }

                    Text {
                        text: Network.connectedSsid || (Network.wifiEnabled ? "Not connected" : "Off")
                        color: Appearance.muted
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.smallFontSize
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                ShellButton {
                    icon: Icons.sync
                    tooltip: "Scan for networks"
                    enabled: Network.wifiEnabled && !Network.scanning && !Network.busy && !Network.passwordPromptRunning
                    onClicked: Network.scan()
                }

                AdwaitaSwitch {
                    checked: Network.wifiEnabled
                    enabled: !Network.busy && !Network.passwordPromptRunning
                    onToggled: (enabled) => Network.setWifiEnabled(enabled)
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(34, Math.min(Network.networks.length * 34, wifiMenu.maxNetworkListHeight))

                ListView {
                    id: networkList

                    anchors.fill: parent
                    clip: true
                    spacing: 2
                    interactive: contentHeight > height
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    model: Network.networks

                    ScrollBar.vertical: ScrollBar {
                        policy: networkList.contentHeight > networkList.height
                            ? ScrollBar.AsNeeded
                            : ScrollBar.AlwaysOff
                    }

                    delegate: Rectangle {
                        required property var modelData

                        width: networkList.width
                        height: 32
                        radius: Appearance.radius
                        color: modelData.active
                            ? Appearance.accentSubtle
                            : entryMouseArea.containsMouse ? Appearance.elevatedHover : Appearance.backgroundRaised

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Appearance.margin
                            anchors.rightMargin: Appearance.margin

                            Text {
                                text: modelData.active ? Icons.accept : Icons.wifiHigh
                                color: modelData.active ? Appearance.accent : Appearance.foreground
                                font.family: Icons.font
                                font.pixelSize: Appearance.fontSize
                            }

                            Text {
                                text: modelData.ssid
                                color: Appearance.foreground
                                font.family: Appearance.fontFamily
                                font.pixelSize: Appearance.fontSize
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: modelData.signal + "%"
                                color: Appearance.muted
                                font.family: Appearance.fontFamily
                                font.pixelSize: Appearance.smallFontSize
                            }

                            Text {
                                text: modelData.security ? Icons.lock : ""
                                color: Appearance.muted
                                font.family: Icons.font
                                font.pixelSize: Appearance.smallFontSize
                            }
                        }

                        MouseArea {
                            id: entryMouseArea

                            anchors.fill: parent
                            enabled: Network.wifiEnabled && !Network.busy && !Network.passwordPromptRunning
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                            cursorShape: enabled
                                ? containsMouse ? Qt.PointingHandCursor : Qt.ArrowCursor
                                : Qt.ForbiddenCursor
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    if (modelData.active)
                                        Network.disconnectNetwork(modelData.ssid)
                                    return
                                }

                                if (mouse.button === Qt.MiddleButton) {
                                    Network.forgetConnection(modelData.ssid)
                                    return
                                }

                                if (modelData.active)
                                    return

                                if (modelData.saved) {
                                    Network.connectNetwork(modelData.ssid, "")
                                } else if (modelData.security) {
                                    wifiMenu.requestPassword(modelData.ssid)
                                } else {
                                    Network.connectNetwork(modelData.ssid, "")
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: Network.networks.length === 0
                    text: !Network.wifiEnabled
                        ? "Turn Wi-Fi on to see networks"
                        : Network.scanning ? "Scanning…" : "No networks found"
                    color: Appearance.muted
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.smallFontSize
                }
            }

            Text {
                text: Network.error || " "
                color: Appearance.red
                font.family: Appearance.fontFamily
                font.pixelSize: Appearance.smallFontSize
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.preferredHeight: 32
            }
        }

    }
}
