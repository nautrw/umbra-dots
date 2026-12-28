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

    implicitWidth: 300
    implicitHeight: 300
    color: "transparent"
    visible: false
    grabFocus: true

    readonly property var today: SystemInfo.currentTime
    property int viewMonth: new Date().getMonth()
    property int viewYear: new Date().getFullYear()
    readonly property bool isCurrentMonth: viewMonth === today.getMonth() && viewYear === today.getFullYear()

    function shiftMonth(delta) {
        const date = new Date(viewYear, viewMonth + delta, 1);
        viewMonth = date.getMonth();
        viewYear = date.getFullYear();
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

        ColumnLayout {
            id: mainColumn
            anchors.fill: parent
            anchors.margins: Appearance.margin

            RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.margin

                ShellButton {
                    icon: Icons.caretLeft
                    onClicked: root.shiftMonth(-1)
                }

                Item {
                    Layout.fillWidth: true
                }


                RowLayout {
                    ClickableText {
                        text: Qt.locale().monthName(root.viewMonth)
                        onClicked: {
                            viewMonth = today.getMonth();
                            viewYear = today.getFullYear();
                        }

                        onWheel: (event) => {
                            root.shiftMonth(event.angleDelta.y > 0 ? -1 : 1)
                        }
                    }

                    ClickableText {
                        text: root.viewYear

                        onClicked: {
                            viewYear = today.getFullYear();
                        }

                        onWheel: (event) => {
                            viewYear += event.angleDelta.y > 0 ? 1 : -1
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                ShellButton {
                    icon: Icons.caretRight
                    onClicked: root.shiftMonth(1)
                }
            }
        
            DayOfWeekRow {
                Layout.fillWidth: true
                locale: Qt.locale()

                delegate: Text {
                    text: model.shortName
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.muted
                }
            }

            MonthGrid {
                id: grid

                month: root.viewMonth
                year: root.viewYear
                Layout.fillWidth: true
                locale: Qt.locale()

                delegate: Item {
                    id: cell

                    readonly property bool inMonth: model.month === root.viewMonth
                    readonly property bool isToday: model.day === root.today.getDate() && model.month === root.today.getMonth() && model.year === root.today.getFullYear()

                    implicitWidth: 30
                    implicitHeight: 30

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height)
                        height: width
                        radius: Appearance.radius
                        color: {
                            if (cellMouseArea.containsMouse) {
                                if (cell.isToday) {
                                    return Appearance.accentHover
                                } else if (cell.inMonth) {
                                    return Appearance.surfaceHover
                                }
                            }

                            return cell.isToday ? Appearance.accent : Appearance.background
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        anchors.centerIn: parent
                        text: model.day
                        color: cell.inMonth ? Appearance.foreground : Appearance.muted
                    }

                    MouseArea {
                        id: cellMouseArea

                        anchors.fill: parent
                        hoverEnabled: true
                    }
                }
            }
        }
    }
}
