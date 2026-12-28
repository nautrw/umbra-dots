pragma Singleton

import Quickshell

Singleton {
    id: root

    // idle inhibitor is actually in Bar.qml because it has to be tied to
    // a PanelWindow
    property bool enabled: false

    function toggleIdleInhibitor() {
        enabled = !enabled
    }

    function setIdleInhibitor(state) {
        enabled = state
    }
}
