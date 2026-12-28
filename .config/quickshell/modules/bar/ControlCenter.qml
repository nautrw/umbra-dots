import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

PopupWindow {
    id: controlCenterWindow

    signal powerMenuRequested()

    implicitWidth: 400
    implicitHeight: 75
    height: implicitHeight + Appearance.margin
    color: "transparent"
    visible: false
    grabFocus: true

    anchor {
        window: panel
        rect.x: (panel.width - controlCenterWindow.width - Appearance.margin)
        rect.y: panel.height
    }

    Rectangle {
        width: parent.width
        height: controlCenterWindow.implicitHeight
        y: controlCenterWindow.visible ? Appearance.margin : -height
        radius: Appearance.radius
        color: Appearance.background
        border.color: Appearance.borderSubtle
        border.width: 1

        Behavior on y {
            NumberAnimation {
                duration: Appearance.transitionDuration
                easing.type: Easing.OutCubic
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Appearance.margin
            spacing: Appearance.margin

            RowLayout {
                Item {
                    Layout.fillWidth: true
                }

                ShellButton {
                    icon: Icons.camera
                    enabled: true
                    tooltip: "Take a screenshot:\nLeft click jjits to copy\nRight click to save to ~/Pictures/Screenshots"

                    onClicked: (event) => {
                        PopupManager.close(controlCenterWindow)

                        if (event.button === Qt.LeftButton) {
                            Quickshell.execDetached(["sh", "-c", "grim -g \"$(slurp)\" - | wl-copy"])
                        } else {
                            Quickshell.execDetached(["sh", "-c", "grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"])
                        }
                    }
                }

                ShellButton {
                    icon: Icons.lock
                    enabled: true
                    tooltip: "Lock session"
                    onClicked: {
                        // grabFocus breaks swaylock focus so its necessary to
                        // close the popup
                        PopupManager.close(controlCenterWindow)
                        Quickshell.execDetached([
                            "swaylock"
                        ])
                    }
                }

                ShellButton {
                    icon: Icons.idleInhibitorIcon
                    enabled: true
                    tooltip: `Idle inhibitor ${IdleInhibitorControl.enabled ? "enabled" : "disabled"}`
                    onClicked: {
                        IdleInhibitorControl.toggleIdleInhibitor()
                    }
                }

                ShellButton {
                    icon: Icons.power
                    tooltip: "Show power menu"
                    enabled: true
                    onClicked: {
                        powerMenuRequested()
                    }
                }
            }

            RowLayout {
                Text {
                    text: Icons.volumeIcon
                    color: Appearance.foreground
                    font.family: Icons.font
                    font.pixelSize: Appearance.fontSize
                }

                ProgressBar {
                    Layout.fillWidth: true
                    interactive: true

                    progress: {
                        const value = Math.round(Audio.volume * 100);
                        return value / 100;
                    }

                    onSeekRequested: (value) => {
                        Audio.setVolume(value);
                    }
                }

                Text {
                    text: `${Math.round(Audio.volume * 100)}%`
                    color: Appearance.muted
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSize
                }
            }
        }
    }
}
