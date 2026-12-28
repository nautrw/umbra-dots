import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs.modules.bar
import qs.modules.common
import qs.services

Variants {
    id: barRoot

    property Item powerMenu

    model: Quickshell.screens

    PanelWindow {
        id: panel

        required property var modelData

        IdleInhibitor { 
            window: panel
            enabled: IdleInhibitorControl.enabled
        }

        screen: modelData
        implicitHeight: 26
        exclusiveZone: 26
        color: Appearance.backgroundDark

        anchors {
            top: true
            left: true
            right: true
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // LEFT SECTION
            Item {
                Layout.fillWidth: true
                Layout.preferredWidth: 1

                Row {
                    spacing: Appearance.margin
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: Appearance.margin

                    WorkspacesRow {
                    }

                    WindowTitleRow {
                    }

                }

            }

            // CENTER SECTION
            Item {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true

                Row {
                    anchors.centerIn: parent
                    spacing: Appearance.margin

                    DateView {
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    MusicStatus {
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // RIGHT SECTION
            Item {
                Layout.fillWidth: true
                Layout.preferredWidth: 1

                RowLayout{
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Appearance.margin
                    anchors.rightMargin: Appearance.margin

                    SystemTrayRow {
                        panelWindow: panel
                    }

                    StatusView {
                        powerMenu: barRoot.powerMenu
                    }
                }
            }
        }
    }
}
