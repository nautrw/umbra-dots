import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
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

        onClicked: PopupManager.toggle(popup)
    }

    ControlCenter {
        id: popup
        onPowerMenuRequested: PopupManager.open(powerMenu)
    }

    PowerMenu {
        id: powerMenu
    }
}
