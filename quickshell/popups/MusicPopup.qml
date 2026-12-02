import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import ".."

PanelWindow {
    id: root

    property var targetScreen: null
    property var lyricsService: null
    property int targetX: 0
    property bool opened: false

    readonly property bool isSpotify: {
        if (!activePlayer) return false;
        var id = (activePlayer.identity || "").toLowerCase();
        var db = (activePlayer.dbusName || "").toLowerCase();
        return id.indexOf("spotify") !== -1 || db.indexOf("spotify") !== -1;
    }

    screen: targetScreen
    visible: opened
    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0
    anchors {
        top: true
        left: true
    }
    margins.top: 4
    margins.left: Math.max(8, Math.min(targetX, (targetScreen ? targetScreen.width : 1920) - implicitWidth - 8))
    implicitWidth: 320
    implicitHeight: 170
    color: "transparent"

    readonly property var activePlayer: {
        var list = Mpris.players.values;
        for (var i = 0; i < list.length; i++) {
            if (list[i].playbackState === MprisPlaybackState.Playing) return list[i];
        }
        for (var j = 0; j < list.length; j++) {
            if (list[j].trackTitle && list[j].trackTitle.trim().length > 0) return list[j];
        }
        return list.length > 0 ? list[0] : null;
    }

    readonly property bool isPlaying: activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.popupBackground
        border.width: 1
        border.color: Theme.popupBorder

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14

            Row {
                width: parent.width
                spacing: 12

                Rectangle {
                    width: 64
                    height: 64
                    radius: 12
                    color: Theme.chip
                    clip: true

                    Image {
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        source: root.activePlayer && root.activePlayer.trackArtUrl ? root.activePlayer.trackArtUrl : ""
                        visible: status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !root.activePlayer || !root.activePlayer.trackArtUrl
                        text: "󰎈"
                        font.pixelSize: 28
                        color: Theme.primary
                    }
                }

                Column {
                    width: parent.width - 76
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: root.activePlayer && root.activePlayer.trackTitle ? root.activePlayer.trackTitle : "Sin reproducción"
                        font.family: Theme.fontUI
                        font.pixelSize: 15
                        font.weight: Font.Bold
                        color: Theme.text
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: root.activePlayer && root.activePlayer.trackArtist ? root.activePlayer.trackArtist : "MPRIS"
                        font.family: Theme.fontUI
                        font.pixelSize: 12
                        color: Theme.textDim
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20

                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: prevMouse.containsMouse ? Theme.chipHover : Theme.chip

                    Text {
                        anchors.centerIn: parent
                        text: "󰒮"
                        font.pixelSize: 18
                        color: Theme.text
                    }

                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.activePlayer && root.activePlayer.canGoPrevious) {
                                root.activePlayer.previous();
                            }
                        }
                    }
                }

                Rectangle {
                    width: 46
                    height: 46
                    radius: 23
                    color: Theme.primary

                    Text {
                        anchors.centerIn: parent
                        text: root.isPlaying ? "󰏤" : "󰐊"
                        font.pixelSize: 22
                        color: Theme.on_primary
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.activePlayer && root.activePlayer.canTogglePlaying) {
                                root.activePlayer.togglePlaying();
                            }
                        }
                    }
                }

                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: nextMouse.containsMouse ? Theme.chipHover : Theme.chip

                    Text {
                        anchors.centerIn: parent
                        text: "󰒭"
                        font.pixelSize: 18
                        color: Theme.text
                    }

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.activePlayer && root.activePlayer.canGoNext) {
                                root.activePlayer.next();
                            }
                        }
                    }
                }

                Rectangle {
                    visible: root.isSpotify && root.lyricsService !== null
                    width: 40
                    height: 40
                    radius: 20
                    color: root.lyricsService && root.lyricsService.enabled ? Theme.primary : (lyricsMouse.containsMouse ? Theme.chipHover : Theme.chip)

                    Text {
                        anchors.centerIn: parent
                        text: "󰎈"
                        font.pixelSize: 18
                        color: root.lyricsService && root.lyricsService.enabled ? Theme.on_primary : Theme.text
                    }

                    MouseArea {
                        id: lyricsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.lyricsService) {
                                root.lyricsService.enabled = !root.lyricsService.enabled;
                            }
                        }
                    }
                }
            }
        }
    }
}
