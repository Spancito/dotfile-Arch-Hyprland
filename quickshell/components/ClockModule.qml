import QtQuick
import Quickshell
import ".."

Rectangle {
    id: root

    signal leftClicked()
    signal rightClicked()

    readonly property var clockLocale: Qt.locale("es_MX")

    implicitWidth: row.implicitWidth + 20
    implicitHeight: 30
    radius: 15
    color: mouseArea.containsMouse ? Theme.chipHover : Theme.chip

    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutQuad } }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 9

        Text {
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.text
            font.family: Theme.fontUI
            font.pixelSize: 14
            font.weight: Font.DemiBold
            text: root.clockLocale.toString(clock.date, "h:mm AP")
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 14
            color: Theme.hairline
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.textDim
            font.family: Theme.fontUI
            font.pixelSize: 12
            text: root.clockLocale.toString(clock.date, "ddd d MMM")
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                root.leftClicked();
            } else if (mouse.button === Qt.RightButton) {
                root.rightClicked();
            }
        }
    }
}
