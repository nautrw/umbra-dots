import QtQuick
import qs.modules.common

Item {
    id: root

    property bool checked: false

    signal toggled(bool checked)

    implicitWidth: 44
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Appearance.accent : Appearance.backgroundRaised
        border.color: root.checked ? Appearance.accent : Appearance.borderStrong
        border.width: 1

        Behavior on color {
            ColorAnimation { duration: Appearance.transitionDuration }
        }
    }

    Rectangle {
        width: 18
        height: 18
        y: (parent.height - height) / 2
        x: root.checked ? parent.width - width - 3 : 3
        radius: width / 2
        color: root.enabled ? Appearance.foreground : Appearance.disabled

        Behavior on x {
            NumberAnimation {
                duration: Appearance.transitionDuration
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor
        onClicked: root.toggled(!root.checked)
    }
}
