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
            onPowerMenuRequested: root.powerMenu.openMenu()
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
                    !controlCenterLoader.item.popupOpen &&
                    !controlCenterLoader.item.closing
                ) {
                    controlCenterLoader.active = false
                }
            })
        }
    }
}
