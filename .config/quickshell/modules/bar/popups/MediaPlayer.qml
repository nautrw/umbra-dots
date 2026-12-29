import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import qs.modules.bar
import qs.modules.common
import qs.services

AnimatedPopupWindow {
    id: root

    implicitWidth: 400
    contentHeight: 200
    color: "transparent"

    Connections {
        target: MprisController

        function onActivePlayerChanged() {
            if (MprisController.activePlayer === null || !MprisController.hasActiveSession) {
                PopupManager.close(root)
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

        radius: Appearance.radius
        color: Appearance.background
        border.color: Appearance.borderSubtle
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: Appearance.margin
            spacing: Appearance.margin

            // Album artwork
            Item {
                id: artSection

                Layout.preferredWidth: root.contentHeight - Appearance.margin * 2
                Layout.preferredHeight: root.contentHeight - Appearance.margin * 2

                Rectangle {
                    anchors.fill: parent
                    radius: Appearance.radius
                    color: Appearance.backgroundRaised
                    visible: !MprisController.activeTrack?.artUrl
                        || artImage.status !== Image.Ready

                    BusyIndicator {
                        anchors.centerIn: parent
                        running: !!MprisController.activeTrack?.artUrl
                            && artImage.status === Image.Loading
                        visible: running
                    }
                }

                Image {
                    id: artImage

                    anchors.fill: parent
                    source: root.visible
                        ? MprisController.activeTrack?.artUrl ?? ""
                        : ""
                    sourceSize.width: 184
                    sourceSize.height: 184
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    cache: true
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
                    visible: !!MprisController.activeTrack?.artUrl
                        && artImage.status === Image.Ready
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
