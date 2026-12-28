import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.modules.bar.popups
import qs.services

Item {
    id: dateViewItem

    implicitWidth: text.implicitWidth
    implicitHeight: text.implicitHeight

    ClickableText {
        id: text
        anchors.centerIn: parent
        text: `${Qt.formatDateTime(clock.date, "ddd MMM d hh:mm")}`
        onClicked: PopupManager.toggle(popup)
    }

    CalendarView {
        id: popup
    } 
}
