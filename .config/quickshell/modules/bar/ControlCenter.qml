import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

PopupWindow {
    id: root

    implicitWidth: 400
    implicitHeight: 400
    color: "transparent"
    visible: false
    grabFocus: true

    anchor {
        window: panel
        rect.x: (panel.width - root.width - Appearance.margin)
        rect.y: panel.height + Appearance.margin
    }

    Rectangle {
        anchors.fill: parent
        radius: Appearance.radius
        color: Appearance.background
        border.color: Appearance.borderSubtle
        border.width: 1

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

                    onClicked: (event) => {
                        PopupManager.close(root)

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
                    onClicked: {
                        // grabFocus breaks swaylock focus so its necessary to
                        // close the popup
                        PopupManager.close(root)
                        Quickshell.execDetached([
                            "swaylock"
                        ])
                    }
                }

                ShellButton {
                    icon: Icons.power
                    enabled: true
                    onClicked: {
                        PopupManager.close(root)
                        Quickshell.execDetached(["wlogout"])
                    }
                }
            }

            RowLayout {
                Text {
                    text: {
                        const value = Math.round(Audio.value * 100);

                        if (50 <= value && value <= 100) {
                            return Icons.speakerHigh
                        } else if (1 <= value && value <= 49) {
                            return Icons.speakerLow
                        } else if (value === 0) {
                            return Icons.speakerX
                        }
                    }
                    color: Appearance.foreground
                    font.family: Icons.font
                    font.pixelSize: Appearance.fontSize
                }

                ProgressBar {
                    Layout.fillWidth: true
                    interactive: true

                    progress: {
                        const value = Math.round(Audio.value * 100);
                        return value / 100;
                    }

                    onSeekRequested: (value) => {
                        Audio.setVolume(value);
                    }
                }

                Text {
                    text: `${Math.round(Audio.value * 100)}%`
                    color: Appearance.muted
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSize
                }
            }
        }
    }
}
