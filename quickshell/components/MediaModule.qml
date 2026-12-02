import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import ".."

Rectangle {
    id: root

    property var audioWaveService: null
    property var lyricsService: null
    readonly property var currentBars: root.audioWaveService ? root.audioWaveService.bars : []
    signal leftClicked(real moduleX)

    property string zenWindowTitle: ""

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

    readonly property bool isPlaying: activePlayer !== null && activePlayer.playbackState === MprisPlaybackState.Playing
    readonly property string rawTitle: {
        if (!activePlayer) return "";
        if (activePlayer.trackTitle && activePlayer.trackTitle.trim().length > 0) return activePlayer.trackTitle.trim();
        if (activePlayer.metadata && activePlayer.metadata["xesam:title"]) return String(activePlayer.metadata["xesam:title"]).trim();
        return "";
    }
    readonly property bool isGenericZen: rawTitle === "Zen is playing media" || rawTitle === ""
    readonly property string trackTitle: isGenericZen && zenWindowTitle.length > 0 ? zenWindowTitle : rawTitle
    readonly property string trackArtist: {
        if (!activePlayer || isGenericZen) return "";
        if (activePlayer.trackArtist && activePlayer.trackArtist.trim().length > 0) return activePlayer.trackArtist.trim();
        if (activePlayer.metadata && activePlayer.metadata["xesam:artist"]) return String(activePlayer.metadata["xesam:artist"]).trim();
        return "";
    }
    readonly property string displayText: {
        if (trackTitle.length > 0 && trackArtist.length > 0) return trackTitle + " - " + trackArtist;
        if (trackTitle.length > 0) return trackTitle;
        return "";
    }

    visible: activePlayer !== null && (isPlaying || trackTitle.length > 0)
    implicitWidth: visible ? Math.min(260, contentRow.implicitWidth + 20) : 0
    implicitHeight: 30
    radius: 15
    color: mouseArea.containsMouse ? Theme.chipHover : Theme.chip

    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutQuad } }

    Process {
        id: zenTitleProc
        command: ["python3", "-c", "
import json, subprocess, re
try:
    out = subprocess.check_output(['hyprctl', 'clients', '-j'], text=True)
    clients = json.loads(out)
    for c in clients:
        cls = (c.get('class') or '').lower()
        if 'zen' in cls:
            t = c.get('title') or ''
            t = re.sub(r'\\s*[—-]\\s*Zen Browser$', '', t).strip()
            if t:
                print(t)
                break
except Exception:
    pass
"]
        stdout: StdioCollector {
            onStreamFinished: {
                var t = this.text.trim();
                if (t.length > 0) root.zenWindowTitle = t;
            }
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.visible && root.isGenericZen
        triggeredOnStart: true
        onTriggered: {
            zenTitleProc.running = false;
            zenTitleProc.running = true;
        }
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 8
        width: Math.min(240, implicitWidth)

        Row {
            id: waveRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            width: 44
            height: 18

            Repeater {
                model: 10

                delegate: Item {
                    required property int index
                    readonly property real dist: Math.abs(index - 4.5) / 4.5
                    readonly property int bandIdx: root.currentBars.length > 0 ? Math.min(root.currentBars.length - 1, Math.round(dist * (root.currentBars.length - 1))) : 0
                    readonly property real val: root.currentBars.length > bandIdx ? root.currentBars[bandIdx] : 0
                    width: 2
                    height: 18

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2
                        height: Math.max(3, Math.round(val * 18))
                        radius: 1
                        color: root.audioWaveService && root.audioWaveService.active ? Theme.primary : Theme.textDim

                        Behavior on height { NumberAnimation { duration: 16; easing.type: Easing.Linear } }
                    }
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(170, implicitWidth)
            elide: Text.ElideRight
            text: root.displayText
            font.family: Theme.fontUI
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.isPlaying ? Theme.text : Theme.textDim
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            var pos = root.mapToItem(null, 0, 0);
            root.leftClicked(pos.x);
        }
    }
}
