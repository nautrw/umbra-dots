import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.modules.bar
import qs.modules.bar.popups
import qs.modules.common
import qs.services

Item {
    id: root

    property var powerMenu

    implicitWidth: statusViewClickable.implicitWidth
    implicitHeight: statusViewClickable.implicitHeight

    Clickable {
        id: statusViewClickable
        anchors.centerIn: parent
        implicitWidth: statusContent.implicitWidth
        implicitHeight: statusContent.implicitHeight

        RowLayout {
            id: statusContent
            anchors.centerIn: parent
            spacing: Appearance.margin

            RowLayout {
                spacing: Appearance.margin / 2

                Text {
                    text: Icons.volumeIcon
                    color: Appearance.foreground
                    font.family: Icons.font
                    font.pixelSize: Appearance.fontSize
                }

                Text {
                    text: `${Math.round(Audio.volume * 100)}%`
                    color: Appearance.foreground
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSize
                }
            }

            Text {
                text: Icons.wifiStatusIcon
                color: Appearance.foreground
                font.family: Icons.font
                font.pixelSize: Appearance.fontSize
            }

            Text {
                text: Icons.bluetoothStatusIcon
                color: Appearance.foreground
                font.family: Icons.font
                font.pixelSize: Appearance.fontSize
                visible: Bluetooth.enabled
            }

            Text {
                text: Icons.webcam
                color: Appearance.green
                font.family: Icons.font
                font.pixelSize: Appearance.fontSize
                visible: SystemInfo.webcamInUse
            }

            Text {
                text: Icons.idleInhibitorIcon
                color: Appearance.foreground
                font.family: Icons.font
                font.pixelSize: Appearance.fontSize
            }
        }

        onWheel: (event) => {
            if (event.angleDelta.y > 0) {
                Audio.incrementVolume()
            } else {
                Audio.decrementVolume()
            }
        }

        onClicked: {
            if (controlCenterLoader.active)
                PopupManager.toggle(controlCenterLoader.item)
            else
                controlCenterLoader.active = true
        }
    }

    LazyLoader {
        id: controlCenterLoader

        active: false
        ControlCenter {
            onWifiMenuRequested: {
                if (controlCenterLoader.active)
                    PopupManager.close(controlCenterLoader.item, true)

                if (wifiMenuLoader.active)
                    PopupManager.open(wifiMenuLoader.item)
                else
                    wifiMenuLoader.active = true
            }
            onBluetoothMenuRequested: {
                if (controlCenterLoader.active)
                    PopupManager.close(controlCenterLoader.item, true)

                if (bluetoothMenuLoader.active)
                    PopupManager.open(bluetoothMenuLoader.item)
                else
                    bluetoothMenuLoader.active = true
            }
            onPowerMenuRequested: root.powerMenu.openMenu()
        }
        onActiveChanged: {
            if (active)
                PopupManager.open(item)
        }
    }

    LazyLoader {
        id: wifiMenuLoader

        active: false
        WifiMenu {
            onBackRequested: {
                PopupManager.close(wifiMenuLoader.item, true)

                if (controlCenterLoader.active)
                    PopupManager.open(controlCenterLoader.item)
                else
                    controlCenterLoader.active = true
            }
            onPasswordRequested: PopupManager.close(wifiMenuLoader.item, true)
        }
        onActiveChanged: {
            if (active)
                PopupManager.open(item)
        }
    }

    LazyLoader {
        id: bluetoothMenuLoader

        active: false
        BluetoothMenu {
            onBackRequested: {
                PopupManager.close(bluetoothMenuLoader.item, true)

                if (controlCenterLoader.active)
                    PopupManager.open(controlCenterLoader.item)
                else
                    controlCenterLoader.active = true
            }
        }
        onActiveChanged: {
            if (active)
                PopupManager.open(item)
        }
    }

    Connections {
        target: controlCenterLoader.item

        function onCloseFinished() {
            Qt.callLater(() => {
                if (
                    controlCenterLoader.item &&
                    !controlCenterLoader.item.popupOpen
                ) {
                    controlCenterLoader.active = false
                }
            })
        }
    }

    Connections {
        target: wifiMenuLoader.item

        function onCloseFinished() {
            Qt.callLater(() => {
                if (
                    wifiMenuLoader.item &&
                    !wifiMenuLoader.item.popupOpen
                ) {
                    wifiMenuLoader.active = false
                }
            })
        }
    }

    Connections {
        target: bluetoothMenuLoader.item

        function onCloseFinished() {
            Qt.callLater(() => {
                if (
                    bluetoothMenuLoader.item &&
                    !bluetoothMenuLoader.item.popupOpen
                ) {
                    bluetoothMenuLoader.active = false
                }
            })
        }
    }
}
