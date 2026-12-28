import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property string tooltip: ""
    property int tooltipDelay: 750

    property color bgColor: Appearance.elevated
    property color hoverBgColor: Appearance.elevatedHover
    property color textColor: Appearance.foreground
    property bool enabled: true

    signal clicked(var event)

    radius: Appearance.radius
    color: {
        if (!enabled)
        return Appearance.backgroundRaised

        return (mouseArea.containsMouse ? hoverBgColor : bgColor)
    }

    width: contentRow.implicitWidth + 24
    height: 32

    Row {
        id: contentRow

        anchors.centerIn: parent
        spacing: 6

        Text {
            id: iconItem

            text: root.icon
            font.family: Icons.font
            font.pixelSize: Appearance.fontSize
            color: root.enabled ? root.textColor : Appearance.disabled

            visible: root.icon !== ""
            height: root.height
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            id: labelItem

            text: root.label
            font.pixelSize: Appearance.fontSize
            color: root.enabled ? root.textColor : Appearance.disabled

            visible: root.label !== ""
            height: root.height
            verticalAlignment: Text.AlignVCenter
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor

        onClicked: (event) => {
            if (root.enabled)
            root.clicked(event);
        }

        ToolTip {
            visible: mouseArea.containsMouse && root.tooltip !== ""
            text: root.tooltip
            delay: root.tooltipDelay


            contentItem: Text {
                text: root.tooltip
                font.family: Appearance.fontFamily
                font.pixelSize: Appearance.smallFontSize
                color: Appearance.foreground
            }

            background: Rectangle {
                color: Appearance.backgroundRaised
                border.color: Appearance.borderSubtle
                border.width: 1
                radius: Appearance.radius
            }

            padding: Appearance.margin
        }
    }
}
