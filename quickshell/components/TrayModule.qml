import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import ".."

Rectangle {
    id: root

    property var barWindow: null

    visible: SystemTray.items.values.length > 0
    implicitWidth: visible ? trayRow.implicitWidth + 14 : 0
    implicitHeight: 30
    radius: 15
    color: Theme.chip

    Row {
        id: trayRow
        anchors.centerIn: parent
        spacing: 6

        Repeater {
            model: SystemTray.items

            delegate: Item {
                id: trayItem
                required property var modelData
                width: 22
                height: 22

                Rectangle {
                    anchors.fill: parent
                    radius: 11
                    color: itemMouse.containsMouse ? Theme.chipHover : "transparent"
                }

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 16
                    source: trayItem.modelData.icon
                }

                MouseArea {
                    id: itemMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) {
                            trayItem.modelData.activate();
                        } else if (mouse.button === Qt.RightButton) {
                            if (trayItem.modelData.hasMenu && root.barWindow) {
                                var pos = trayItem.mapToItem(root.barWindow.contentItem, 0, trayItem.height + 6);
                                trayItem.modelData.display(root.barWindow, pos.x, pos.y);
                            } else {
                                trayItem.modelData.secondaryActivate();
                            }
                        }
                    }
                }
            }
        }
    }
}
