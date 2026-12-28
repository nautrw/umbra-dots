import QtQuick
import Quickshell
import qs.modules.bar.popups
import qs.modules.common
import qs.services

Item {
    id: musicStatusItem

    visible: MprisController.hasActiveSession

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

                Rectangle {
                    width: 3
                    height: MprisController.visualizerLevelOne
                    anchors.bottom: parent.bottom
                    radius: 1.5
                    color: Appearance.muted

                    Behavior on height {
                        NumberAnimation { duration: 120 }
                    }
                }

                Rectangle {
                    width: 3
                    height: MprisController.visualizerLevelTwo
                    anchors.bottom: parent.bottom
                    radius: 1.5
                    color: Appearance.muted

                    Behavior on height {
                        NumberAnimation { duration: 120 }
                    }
                }

                Rectangle {
                    width: 3
                    height: MprisController.visualizerLevelThree
                    anchors.bottom: parent.bottom
                    radius: 1.5
                    color: Appearance.muted

                    Behavior on height {
                        NumberAnimation { duration: 120 }
                    }
                }
            }
        }

        ClickableText {
            id: text

            text: `${Utils.truncateText(MprisController.activeTrack?.title, 25)} – ${Utils.truncateText(MprisController.activeTrack?.artist, 25)}`
            fgColor: Appearance.muted

            onClicked: {
                if (playerPopupLoader.active)
                    PopupManager.toggle(playerPopupLoader.item)
                else
                    playerPopupLoader.active = true
            }
        }
    }

    LazyLoader {
        id: playerPopupLoader

        active: false
        MediaPlayer {}
        onActiveChanged: {
            if (active)
                PopupManager.open(item)
        }
    }

    Connections {
        target: playerPopupLoader.item

        function onCloseFinished() {
            Qt.callLater(() => {
                if (
                    playerPopupLoader.item &&
                    !playerPopupLoader.item.popupOpen &&
                    !playerPopupLoader.item.closing
                ) {
                    playerPopupLoader.active = false
                }
            })
        }
    }
}
