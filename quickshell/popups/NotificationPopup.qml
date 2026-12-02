import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import Quickshell.Widgets
import ".."

Scope {
    id: root

    property var activeNotifications: []

    NotificationServer {
        id: server
        keepOnReload: false
        onNotification: notification => {
            notification.tracked = true;
            var list = root.activeNotifications.slice();
            list.unshift(notification);
            if (list.length > 4) {
                var removed = list.pop();
                if (removed) removed.dismiss();
            }
            root.activeNotifications = list;

            notification.closed.connect(function() {
                root.removeNotification(notification);
            });
        }
    }

    function removeNotification(notif) {
        root.activeNotifications = root.activeNotifications.filter(function(n) {
            return n !== notif;
        });
    }

    PanelWindow {
        visible: root.activeNotifications.length > 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusiveZone: 0
        anchors {
            top: true
            right: true
        }
        margins.top: 4
        margins.right: 16
        implicitWidth: 320
        implicitHeight: notifCol.implicitHeight + 16
        color: "transparent"

        Column {
            id: notifCol
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 8

            Repeater {
                model: root.activeNotifications

                delegate: Rectangle {
                    id: card
                    required property var modelData
                    width: notifCol.width
                    height: Math.max(58, textCol.implicitHeight + 20)
                    radius: Theme.radius
                    color: Theme.popupBackground
                    border.width: 1
                    border.color: Theme.primary

                    Timer {
                        interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : 3000
                        running: true
                        repeat: false
                        onTriggered: card.modelData.expire()
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Rectangle {
                            width: 36
                            height: 36
                            radius: 10
                            color: Theme.chip
                            anchors.verticalCenter: parent.verticalCenter

                            readonly property string resolvedIcon: card.modelData.image !== "" ? card.modelData.image : Quickshell.iconPath(card.modelData.appIcon, true)
                            readonly property bool isMicIcon: (card.modelData.appIcon || "").toLowerCase().indexOf("microphone") !== -1

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 22
                                source: parent.resolvedIcon
                                visible: parent.resolvedIcon !== ""
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: parent.resolvedIcon === ""
                                font.pixelSize: 18
                                color: Theme.primary
                                text: {
                                    var ic = (card.modelData.appIcon || "").toLowerCase();
                                    if (ic.indexOf("muted") !== -1) return "󰍭";
                                    if (ic.indexOf("microphone") !== -1) return "󰍬";
                                    return "󰂚";
                                }
                            }
                        }

                        Column {
                            id: textCol
                            width: parent.width - (card.modelData.appIcon !== "" || card.modelData.image !== "" ? 46 : 0)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: card.modelData.summary || card.modelData.appName || "Notificación"
                                font.family: Theme.fontUI
                                font.pixelSize: 13
                                font.weight: Font.Bold
                                color: Theme.text
                            }

                            Text {
                                width: parent.width
                                visible: card.modelData.body !== ""
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                                text: card.modelData.body
                                font.family: Theme.fontUI
                                font.pixelSize: 12
                                color: Theme.textDim
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.modelData.dismiss()
                    }
                }
            }
        }
    }
}
