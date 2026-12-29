import QtQuick
import Quickshell
import qs.modules.common
import qs.services

PopupWindow {
    id: root

    default property alias contentData: animatedContent.data

    property bool popupOpen: false
    property int contentHeight: 0

    signal closeFinished()

    implicitHeight: contentHeight + Appearance.margin * 2
    height: implicitHeight
    grabFocus: false
    visible: false

    function openWithTransition() {
        popupOpen = true
        visible = true
    }

    function closePopup() {
        if (!popupOpen)
            return

        popupOpen = false
        if (!contentPositionAnimation.running && animatedContent.y === -animatedContent.height)
            finishClose()
    }

    function closeImmediately() {
        popupOpen = false
        visible = false
        closeFinished()
    }

    function finishClose() {
        if (popupOpen || !visible)
            return

        visible = false
        closeFinished()
    }

    onVisibleChanged: {
        if (!visible && popupOpen) {
            PopupManager.dismiss(root)
            popupOpen = false
            closeFinished()
        }
    }

    Item {
        id: animatedContent

        width: root.width
        height: root.contentHeight
        y: root.popupOpen ? Appearance.margin : -height

        Behavior on y {
            NumberAnimation {
                id: contentPositionAnimation

                duration: Appearance.transitionDuration
                easing.type: Easing.OutCubic

                onRunningChanged: {
                    if (!running && !root.popupOpen && root.visible)
                        root.finishClose()
                }
            }
        }
    }
}
