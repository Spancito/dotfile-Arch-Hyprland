import QtQuick
import Quickshell
import Quickshell.Hyprland
import ".."

Row {
    id: root

    property string monitorName: ""

    readonly property var spanishNames: [
        "1", "2", "3", "4", "5",
        "6", "7", "8", "9", "10"
    ]

    readonly property int startId: monitorName === "DP-1" ? 6 : 1
    readonly property int endId: monitorName === "DP-1" ? 10 : 5

    spacing: 4

    Repeater {
        model: 5

        delegate: Rectangle {
            id: wsPill
            required property int index
            readonly property int wsId: root.startId + index
            readonly property string wsLabel: root.spanishNames[wsId - 1]
            readonly property var wsObj: {
                var list = Hyprland.workspaces.values;
                for (var i = 0; i < list.length; i++) {
                    if (list[i].id === wsId) return list[i];
                }
                return null;
            }
            readonly property bool isFocused: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId
            readonly property bool isOccupied: wsObj !== null

            height: 28
            width: labelText.implicitWidth + 18
            radius: 14
            color: isFocused
                ? Theme.primary
                : (wsMouse.containsMouse ? Theme.chipHover : (isOccupied ? Theme.chip : "transparent"))

            Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutQuad } }

            Text {
                id: labelText
                anchors.centerIn: parent
                text: wsPill.wsLabel
                font.family: Theme.fontUI
                font.pixelSize: 12
                font.weight: wsPill.isFocused ? Font.Bold : (wsPill.isOccupied ? Font.Medium : Font.Normal)
                color: wsPill.isFocused
                    ? Theme.on_primary
                    : (wsPill.isOccupied ? Theme.text : Theme.textDim)

                Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutQuad } }
            }

            MouseArea {
                id: wsMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace " + wsPill.wsId)
            }
        }
    }
}
