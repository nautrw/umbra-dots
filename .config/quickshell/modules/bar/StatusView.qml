import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.modules.bar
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
            spacing: Appearance.margin / 2

            Text {
                text: {
                    const value = Math.round(Audio.value * 100);

                    if (50 <= value && value <= 100) {
                        return Icons.speakerHigh
                    } else if (1 <= value && value <= 49) {
                        return Icons.speakerLow
                    } else if (value === 0) {
                        return Icons.speakerX
                    }
                }
                color: Appearance.foreground
                font.family: Icons.font
                font.pixelSize: Appearance.fontSize
            }

            Text {
                text: `${Math.round(Audio.value * 100)}%`
                color: Appearance.foreground
                font.family: Appearance.fontFamily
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
    }
}
