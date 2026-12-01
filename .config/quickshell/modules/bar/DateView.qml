import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

Item {
    id: dateViewItem

    visible: MprisController.hasActiveSession

    implicitWidth: musicRow.implicitWidth
    implicitHeight: musicRow.implicitHeight

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: mouseArea.containsMouse
            ? Appearance.surfaceHover
            : "transparent"

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Row {
        id: musicRow
        anchors.centerIn: parent
        spacing: Appearance.margin

        Text {
            text: `${Qt.formatDateTime(clock.date, "ddd MMM d hh:mm")}`
            font.pixelSize: Appearance.fontSize
            color: Appearance.foreground
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: popup.visible = !popup.visible
    }

    CalendarView {
        id: popup
    } 
}
