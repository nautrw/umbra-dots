import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

Item {
    id: root

    visible: MprisController.hasActiveSession

    property string text: ""
    property color fgColor: Appearance.foreground
    property int size: Appearance.fontSize

    property color bgColor: "transparent"
    property color hoverBgColor: Appearance.surfaceHover
    property bool enabled: true

    signal clicked()
    signal wheel(var event)

    implicitWidth: textRow.implicitWidth
    implicitHeight: textRow.implicitHeight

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

    Row {
        id: textRow
        anchors.centerIn: parent
        spacing: Appearance.margin

        Text {
            text: root.text
            color: root.fgColor
            font.pixelSize: root.size
        }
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
