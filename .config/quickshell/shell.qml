//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import "modules/bar"
import "modules/bar/popups"

ShellRoot {
    Bar {
        powerMenu: globalPowerMenu
    }

    PopupDismissLayer {}

    PowerMenu {
        id: globalPowerMenu
    }

    IpcHandler {
        target: "powerMenu"

        function toggle(): void {
            globalPowerMenu.toggleMenu()
        }

        function open(): void {
            globalPowerMenu.openMenu()
        }

        function close(): void {
            globalPowerMenu.menuOpen = false
        }
    }
}
