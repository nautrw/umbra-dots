//@ pragma UseQApplication

import Quickshell
import "modules/bar"
import "modules/bar/popups"

ShellRoot {
    Bar {
        powerMenu: globalPowerMenu
    }

    PowerMenu {
        id: globalPowerMenu
    }
}
