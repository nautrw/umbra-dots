import QtQuick
import Quickshell
import qs.modules.common
import qs.services

PopupWindow {
    id: root

    default property alias contentData: animatedContent.data

    property bool popupOpen: false
    property bool closing: false
    property bool exitStarted: false
    property bool restoringFocus: false
    property int contentHeight: 0

    signal closeFinished()

    implicitHeight: contentHeight + Appearance.margin * 2
    height: implicitHeight
    grabFocus: !closing
    visible: false

    function openWithTransition() {
        const wasClosing = closing
        popupOpen = true
        closing = false
        exitStarted = false

        if (wasClosing && visible) {
            restoringFocus = true
            visible = false
            Qt.callLater(() => {
                restoringFocus = false
                if (popupOpen)
                    visible = true
            })
        } else {
            visible = true
        }
    }

    function closeWithTransition() {
        if (!popupOpen || closing)
            return

        popupOpen = false
        closing = true
        exitStarted = false
        visible = false
        Qt.callLater(() => {
            if (root.closing) {
                root.visible = true
                root.exitStarted = true
            }
        })
    }

    function closeImmediately() {
        popupOpen = false
        closing = false
        exitStarted = false
        restoringFocus = false
        visible = false
        closeFinished()
    }

    onVisibleChanged: {
        if (!visible && popupOpen && !closing && !restoringFocus) {
            PopupManager.dismiss(root)
            closeWithTransition()
        }
    }

    Item {
        id: animatedContent

        width: root.width
        height: root.contentHeight
        y: root.popupOpen || (root.closing && !root.exitStarted)
            ? Appearance.margin
            : -height

        Behavior on y {
            NumberAnimation {
                duration: Appearance.transitionDuration
                easing.type: Easing.OutCubic

                onFinished: {
                    if (root.closing) {
                        root.visible = false
                        root.closing = false
                        root.exitStarted = false
                        root.closeFinished()
                    }
                }
            }
        }
    }
}
