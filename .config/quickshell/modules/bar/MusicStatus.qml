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

    implicitWidth: text.implicitWidth
    implicitHeight: text.implicitHeight

    ClickableText {
        id: text
        anchors.centerIn: parent

        text: `${Utils.truncateText(MprisController.activeTrack?.title, 25)} – ${Utils.truncateText(MprisController.activeTrack?.artist, 25)}`
        fgColor: Appearance.muted

        onClicked: PopupManager.toggle(popup)
    }

    MediaPlayer {
        id: popup
    } 
}
