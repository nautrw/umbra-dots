import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.modules.bar
import qs.modules.bar.popups
import qs.modules.common
import qs.services

Item {
    id: musicStatusItem

    visible: MprisController.hasActiveSession

    property real levelOne: 3
    property real levelTwo: 3
    property real levelThree: 3

    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Appearance.margin / 2

        Item {
            implicitWidth: 13
            implicitHeight: 14
            anchors.verticalCenter: parent.verticalCenter

            Row {
                anchors.fill: parent
                spacing: 2

                Repeater {
                    model: [
                        musicStatusItem.levelOne,
                        musicStatusItem.levelTwo,
                        musicStatusItem.levelThree
                    ]

                    delegate: Item {
                        id: bar

                        required property real modelData

                        width: 3
                        height: 14

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter

                            width: 3
                            height: bar.modelData
                            radius: 1.5
                            color: Appearance.muted

                            Behavior on height {
                                NumberAnimation { duration: 120 }
                            }
                        }
                    }
                }
            }
        }

        ClickableText {
            id: text

            text: `${Utils.truncateText(MprisController.activeTrack?.title, 25)} – ${Utils.truncateText(MprisController.activeTrack?.artist, 25)}`
            fgColor: Appearance.muted

            onClicked: PopupManager.toggle(popup)
        }
    }

    Timer {
        interval: 130
        repeat: true
        running: MprisController.isPlaying
        triggeredOnStart: true

        onTriggered: {
            musicStatusItem.levelOne = 3 + Math.random() * 10
            musicStatusItem.levelTwo = 3 + Math.random() * 10
            musicStatusItem.levelThree = 3 + Math.random() * 10
        }
    }

    Connections {
        target: MprisController

        function onIsPlayingChanged() {
            if (!MprisController.isPlaying) {
                musicStatusItem.levelOne = 3
                musicStatusItem.levelTwo = 3
                musicStatusItem.levelThree = 3
            }
        }
    }

    MediaPlayer {
        id: popup
    } 
}
