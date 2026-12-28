import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import qs.modules.bar
import qs.modules.common
import qs.services

PopupWindow {
    id: root

    implicitWidth: 400
    implicitHeight: 200
    color: "transparent"
    visible: false
    grabFocus: true // closes when clicked outside of

    Connections {
        target: MprisController

        function onActivePlayerChanged() {
            if (MprisController.activePlayer === null || !MprisController.hasActiveSession) {
                root.visible = false
            }
        }
    }

    anchor {
        window: panel
        rect.x: (panel.width / 2) - (root.width / 2)
        rect.y: panel.height
    }

    Rectangle {
        width: parent.width
        height: parent.height
        y: root.visible ? Appearance.margin : -height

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

        RowLayout {
            anchors.fill: parent
            anchors.margins: Appearance.margin
            spacing: Appearance.margin

            // Album artwork
            Item {
                id: artSection
                visible: !!MprisController.activeTrack?.artUrl

                Layout.preferredWidth: root.implicitHeight - Appearance.margin * 2
                Layout.preferredHeight: root.implicitHeight - Appearance.margin * 2

                Image {
                    id: artImage

                    anchors.fill: parent
                    source: MprisController.activeTrack?.artUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    cache: true
                    mipmap: true
                    visible: false
                }


                Rectangle {
                    id: artMask

                    anchors.fill: parent
                    radius: Appearance.radius
                    antialiasing: true
                    visible: false
                }

                MultiEffect {
                    anchors.fill: parent
                    source: artImage
                    maskEnabled: true
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                    visible: artImage.status === Image.Ready
                        && MprisController.activePlayer !== null

                    maskSource: ShaderEffectSource {
                        visible: false
                        hideSource: true
                        smooth: true
                        sourceItem: artMask
                    }
                }
            }

            // Track metadata
            ColumnLayout {
                id: metadataColumn

                Layout.fillWidth: true
                spacing: Appearance.margin

                Text {
                    Layout.fillWidth: true
                    text: MprisController.activeTrack?.title ?? "No track"
                    color: Appearance.foreground
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSize
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: MprisController.activeTrack?.artist ?? ""
                    color: Appearance.muted
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSize - 2
                    elide: Text.ElideRight
                }

                ProgressBar {
                    Layout.fillWidth: true
                    interactive: MprisController.activePlayer?.canSeek ?? false

                    progress: {
                        const player = MprisController.activePlayer;

                        return player && player.length > 0
                            ? player.position / player.length
                            : 0
                    }

                    onSeekRequested: (value) => {
                        const player = MprisController.activePlayer;

                        if (player && player.canSeek)
                            player.position = value * player.length
                    }
                }

                RowLayout {
                    Text {
                        text: `${Utils.formatTime(MprisController.activePlayer.position)}`
                        color: Appearance.muted
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.fontSize - 4
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: `-${Utils.formatTime(Math.max(0, MprisController.activePlayer?.length - MprisController.activePlayer?.position))}`
                        color: Appearance.muted
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.fontSize - 4
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 0

                    ShellButton {
                        icon: Icons.previous
                        enabled: MprisController.activePlayer?.canGoPrevious ?? false
                        onClicked: MprisController.activePlayer?.previous()
                    } 

                    Item {
                        Layout.fillWidth: true
                    }

                    ShellButton {
                        icon: MprisController.activePlayer?.isPlaying ? Icons.pause : Icons.play
                        enabled: MprisController.activePlayer?.canTogglePlaying ?? false
                        onClicked: MprisController.activePlayer?.togglePlaying()
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    ShellButton {
                        icon: Icons.next
                        enabled: MprisController.activePlayer?.canGoNext ?? false
                        onClicked: MprisController.activePlayer?.next()
                    }
                }
            }
        }
    }
}
