import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    property date currentTime: systemClock.date

    SystemClock {
        id: systemClock
        precision: SystemClock.Seconds
    }
}
