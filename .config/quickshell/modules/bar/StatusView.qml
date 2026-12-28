import QtQuick
import QtQuick.Layouts
import qs.modules.bar
import qs.modules.bar.popups
import qs.modules.common
import qs.services

Item {
    id: root

    implicitWidth: statusViewClickable.implicitWidth
    implicitHeight: statusViewClickable.implicitHeight

    Clickable {
        id: statusViewClickable
        anchors.centerIn: parent

        RowLayout {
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

    Loader {
        id: controlCenterLoader

        active: false
        sourceComponent: ControlCenter {
            onPowerMenuRequested: PopupManager.open(powerMenu)
        }
        onLoaded: PopupManager.open(item)
    }

    PowerMenu {
        id: powerMenu
    }
}
