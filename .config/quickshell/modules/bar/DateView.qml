import QtQuick
import Quickshell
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

    LazyLoader {
        id: calendarLoader

        active: false
        CalendarView {}
        onActiveChanged: {
            if (active)
                PopupManager.open(item)
        }
    }

    Connections {
        target: calendarLoader.item

        function onCloseFinished() {
            Qt.callLater(() => {
                if (
                    calendarLoader.item &&
                    !calendarLoader.item.popupOpen &&
                    !calendarLoader.item.closing
                ) {
                    calendarLoader.active = false
                }
            })
        }
    }
}
