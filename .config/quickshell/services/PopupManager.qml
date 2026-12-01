pragma Singleton
import Quickshell

Singleton {
    id: root

    property var activePopup: null

    function open(popup) {
        if (activePopup && activePopup !== popup)
            activePopup.visible = false

        activePopup = popup
        popup.visible = true
    }

    function close(popup) {
        popup.visible = false

        if (activePopup === popup)
            activePopup = null
    }

    function toggle(popup) {
        if (popup.visible)
            close(popup)
        else
            open(popup)
    }
}
