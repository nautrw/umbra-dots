import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.modules.common

Row {
    id: systemTrayRow

    property bool expanded: false
    property var panelWindow

    spacing: 4
    height: 26

    Rectangle {
        id: trayBackground

        visible: systemTrayRow.expanded || width > 0.5
        width: systemTrayRow.expanded
            ? (trayItemsLoader.item?.implicitWidth ?? 0) + 8
            : 0
        implicitHeight: 26
        height: 26
        clip: true
        radius: Appearance.radius
        color: Appearance.backgroundRaised

        Behavior on width {
            NumberAnimation {
                duration: Appearance.transitionDuration
                easing.type: Easing.OutCubic
            }
        }

        Loader {
            id: trayItemsLoader

            anchors.centerIn: parent
            active: systemTrayRow.expanded

            sourceComponent: Row {
                spacing: 4

                Repeater {
                    model: SystemTray.items

                    delegate: Item {
                        id: trayItem

                        required property var modelData
                        property real menuAnchorX: 0

                        implicitWidth: 24
                        implicitHeight: 26
                        width: 24
                        height: 26

                        QsMenuAnchor {
                            id: trayMenu

                            menu: trayItem.modelData.menu

                            anchor {
                                window: systemTrayRow.panelWindow
                                rect.x: trayItem.menuAnchorX
                                rect.y: systemTrayRow.panelWindow.height - 1
                                rect.width: 1
                                rect.height: 1
                                edges: Edges.Bottom
                                gravity: Edges.Bottom
                            }
                        }

                        Image {
                            anchors.centerIn: parent
                            source: trayItem.modelData.icon
                            width: 24
                            height: 24
                            sourceSize.width: 64
                            sourceSize.height: 64
                            fillMode: Image.PreserveAspectFit
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.LeftButton && !trayItem.modelData.onlyMenu)
                                    trayItem.modelData.activate();
                                else if (trayItem.modelData.hasMenu) {
                                    trayItem.menuAnchorX = trayItem.mapToItem(
                                        systemTrayRow.panelWindow.contentItem,
                                        0,
                                        0
                                    ).x + trayItem.width / 2;
                                    if (trayMenu.visible)
                                        trayMenu.close();
                                    else
                                        trayMenu.open();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Clickable {
        id: toggleButton

        bgColor: systemTrayRow.expanded ? Appearance.backgroundRaised : "transparent"
        hoverBgColor: Appearance.surfaceHover

        Text {
            width: 24
            height: 26
            text: systemTrayRow.expanded ? Icons.caretRight : Icons.caretLeft
            color: Appearance.foreground
            font.family: Icons.font
            font.pixelSize: Appearance.fontSize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        onClicked: systemTrayRow.expanded = !systemTrayRow.expanded
    }
}
