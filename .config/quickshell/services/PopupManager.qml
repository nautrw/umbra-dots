pragma Singleton
import Quickshell

Singleton {
    id: root

    property var activePopup: null

    function open(popup) {
        if (activePopup && activePopup !== popup)
            close(activePopup)

        activePopup = popup
        if (typeof popup.openWithTransition === "function")
            popup.openWithTransition()
        else
            popup.visible = true
    }

    function close(popup, immediate = false) {
        if (immediate && typeof popup.closeImmediately === "function")
            popup.closeImmediately()
        else if (!immediate && typeof popup.closeWithTransition === "function")
            popup.closeWithTransition()
        else
            popup.visible = false

        if (activePopup === popup)
            activePopup = null
    }

    function dismiss(popup) {
        if (activePopup === popup)
            activePopup = null
    }

    function toggle(popup) {
        const isOpen = typeof popup.popupOpen === "boolean" ? popup.popupOpen : popup.visible

        if (isOpen)
            close(popup)
        else
            open(popup)
    }
}
