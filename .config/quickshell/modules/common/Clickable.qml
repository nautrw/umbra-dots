import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

Item {
    id: root

    default property alias content: contentContainer.data

    property color bgColor: "transparent"
    property color hoverBgColor: Appearance.surfaceHover
    property bool enabled: true

    signal clicked()
    signal wheel(var event)

    implicitWidth: contentContainer.childrenRect.width
    implicitHeight: contentContainer.childrenRect.height

    Rectangle {
        anchors.fill: parent
        radius: Appearance.radius
        color: mouseArea.containsMouse
            ? root.hoverBgColor
            : root.bgColor

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Item {
        id: contentContainer
        anchors.fill: parent
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.enabled)
                root.clicked();
        }

        onWheel: (event) => {
            if (root.enabled)
                root.wheel(event);
        }
    }
}
