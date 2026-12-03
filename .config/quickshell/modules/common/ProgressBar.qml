import QtQuick
import QtQuick.Effects
import qs.modules.common

Item {
    id: root

    property real progress: 0
    property bool interactive: false

    property color accent: Appearance.accent
    property color trackColor: Appearance.foreground

    property real trackHeight: isHovered ? 5 : 3

    readonly property bool isHovered:
        mouseArea.containsMouse || mouseArea.pressed

    readonly property real displayedProgress:
        mouseArea.pressed ? seekProgress : Math.max(0, Math.min(1, progress))

    property real seekProgress: 0

    signal seekRequested(real progress)

    implicitHeight: 16
    implicitWidth: 100

    Rectangle {
        id: backgroundTrack

        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }

        height: root.trackHeight
        radius: height / 2

        color: root.trackColor
        opacity: 0.15

        Behavior on height {
            NumberAnimation {
                duration: Appearance.animFast
                easing.type: Easing.OutQuad
            }
        }
    }

    Rectangle {
        id: activeTrack

        anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
        }

        width: root.displayedProgress * parent.width
        height: root.trackHeight

        radius: height / 2
        color: root.accent

        Behavior on width {
            enabled: !mouseArea.pressed

            NumberAnimation {
                duration: Appearance.animExpressive
                easing.type: Easing.OutQuad
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: Appearance.animFast
                easing.type: Easing.OutQuad
            }
        }
    }

    Rectangle {
        id: thumb

        x: Math.max(
            0,
            Math.min(
                parent.width - width,
                root.displayedProgress * parent.width - width / 2
            )
        )

        anchors.verticalCenter: parent.verticalCenter

        width: mouseArea.pressed ? 12 : (root.isHovered ? 10 : 6)
        height: width
        radius: width / 2

        color: root.accent

        visible: root.progress > 0 || root.isHovered

        Behavior on x {
            enabled: !mouseArea.pressed

            NumberAnimation {
                duration: Appearance.animExpressive
                easing.type: Easing.OutQuad
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: Appearance.animFast
                easing.type: Easing.OutQuad
            }
        }

        layer.enabled: root.isHovered

        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.accent
            shadowBlur: 1
            blurMax: (Appearance.size2Xs + 2) * 2
            shadowVerticalOffset: 0
            shadowHorizontalOffset: 0
            opacity: 0.4
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent

        enabled: root.interactive
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function updateProgress(mouse) {
            root.seekProgress = Math.max(
                0,
                Math.min(1, mouse.x / width)
            )
        }

        onPressed: (mouse) => {
            updateProgress(mouse)
        }

        onPositionChanged: (mouse) => {
            if (pressed)
                updateProgress(mouse)
        }

        onReleased: {
            root.seekRequested(root.seekProgress)
        }
    }
}
