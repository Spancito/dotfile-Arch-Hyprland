import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Scope {
    id: root

    property bool enabled: false
    property var lines: []
    property int currentIndex: -1
    property string lastTrackKey: ""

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

    readonly property string trackTitle: activePlayer && activePlayer.trackTitle ? activePlayer.trackTitle.trim() : ""
    readonly property string trackArtist: activePlayer && activePlayer.trackArtist ? activePlayer.trackArtist.trim() : ""
    readonly property string trackKey: trackTitle + "|" + trackArtist

    readonly property string prevLine: currentIndex > 0 && currentIndex - 1 < lines.length ? lines[currentIndex - 1].text : ""
    readonly property string currentLine: currentIndex >= 0 && currentIndex < lines.length ? lines[currentIndex].text : ""
    readonly property string nextLine: currentIndex >= -1 && currentIndex + 1 < lines.length ? lines[currentIndex + 1].text : ""

    onTrackKeyChanged: {
        if (trackKey === lastTrackKey) return;
        lastTrackKey = trackKey;
        lines = [];
        currentIndex = -1;
        if (trackTitle.length > 0 && trackTitle !== "Zen is playing media") {
            fetchLyrics();
        }
    }

    onEnabledChanged: {
        if (enabled && lines.length === 0 && trackTitle.length > 0 && trackTitle !== "Zen is playing media") {
            fetchLyrics();
        }
    }

    function fetchLyrics() {
        fetchProc.running = false;
        fetchProc.command = [
            "python3", "-c",
            "import sys, urllib.request, urllib.parse, json\n" +
            "t = sys.argv[1]\n" +
            "a = sys.argv[2]\n" +
            "u = 'https://lrclib.net/api/get?track_name=' + urllib.parse.quote(t) + '&artist_name=' + urllib.parse.quote(a)\n" +
            "try:\n" +
            "    req = urllib.request.Request(u, headers={'User-Agent': 'QuickshellLyrics/1.0'})\n" +
            "    with urllib.request.urlopen(req, timeout=5) as r:\n" +
            "        d = json.loads(r.read().decode())\n" +
            "        print(d.get('syncedLyrics') or '')\n" +
            "except Exception:\n" +
            "    try:\n" +
            "        u2 = 'https://lrclib.net/api/search?q=' + urllib.parse.quote(t + ' ' + a)\n" +
            "        req2 = urllib.request.Request(u2, headers={'User-Agent': 'QuickshellLyrics/1.0'})\n" +
            "        with urllib.request.urlopen(req2, timeout=5) as r2:\n" +
            "            arr = json.loads(r2.read().decode())\n" +
            "            if arr and isinstance(arr, list):\n" +
            "                print(arr[0].get('syncedLyrics') or '')\n" +
            "    except Exception:\n" +
            "        pass\n",
            root.trackTitle,
            root.trackArtist
        ];
        fetchProc.running = true;
    }

    function parseLrc(lrcText) {
        if (!lrcText || lrcText.trim().length === 0) {
            root.lines = [];
            return;
        }
        var out = [];
        var rawLines = lrcText.split("\n");
        var re = /^\[(\d+):(\d+(?:\.\d+)?)\](.*)$/;
        for (var i = 0; i < rawLines.length; i++) {
            var m = re.exec(rawLines[i].trim());
            if (m) {
                var mins = parseInt(m[1], 10);
                var secs = parseFloat(m[2]);
                var txt = m[3].trim();
                if (txt.length > 0) {
                    out.push({ timeMs: Math.round((mins * 60 + secs) * 1000), text: txt });
                }
            }
        }
        out.sort(function(a, b) { return a.timeMs - b.timeMs; });
        root.lines = out;
        root.syncPosition();
    }

    function syncPosition() {
        if (!activePlayer || lines.length === 0) return;
        var posMs = Math.round(activePlayer.position * 1000);
        var idx = -1;
        for (var i = 0; i < lines.length; i++) {
            if (lines[i].timeMs <= posMs) {
                idx = i;
            } else {
                break;
            }
        }
        if (idx !== root.currentIndex) {
            root.currentIndex = idx;
        }
    }

    Process {
        id: fetchProc
        stdout: StdioCollector {
            onStreamFinished: root.parseLrc(this.text)
        }
    }

    Timer {
        interval: 200
        repeat: true
        running: root.activePlayer !== null && root.lines.length > 0
        onTriggered: {
            if (root.activePlayer) {
                root.syncPosition();
            }
        }
    }
}
