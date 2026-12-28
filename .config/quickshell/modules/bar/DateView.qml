import QtQuick
import qs.modules.bar.popups
import qs.modules.common
import qs.services

Item {
    id: dateViewItem

    implicitWidth: text.implicitWidth
    implicitHeight: text.implicitHeight

    ClickableText {
        id: text
        anchors.centerIn: parent
        text: `${Qt.formatDateTime(SystemInfo.currentTime, "ddd MMM d hh:mm")}`
        onClicked: {
            if (calendarLoader.active)
                PopupManager.toggle(calendarLoader.item)
            else
                calendarLoader.active = true
        }
    }

    Loader {
        id: calendarLoader

        active: false
        sourceComponent: CalendarView {}
        onLoaded: PopupManager.open(item)
    }
}
