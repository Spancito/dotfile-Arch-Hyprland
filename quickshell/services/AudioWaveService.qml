import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property var bars: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property var bars48: {
        var arr = [];
        for (var i = 0; i < 48; i++) arr.push(0);
        return arr;
    }
    property bool active: false

    readonly property string scriptPath: Quickshell.env("HOME") + "/.config/quickshell/scripts/audio_waves.py"

    Process {
        id: waveProc
        command: ["python3", "-u", root.scriptPath]
        running: true
        stdout: SplitParser {
            onRead: data => {
                if (!data) return;
                var parts = data.trim().split(";");
                var next48 = [];
                var hasSound = false;
                for (var i = 0; i < 48; i++) {
                    var v = i < parts.length ? parseInt(parts[i], 10) : 0;
                    if (isNaN(v)) v = 0;
                    if (v > 3) hasSound = true;
                    next48.push(Math.max(0, Math.min(1, v / 100.0)));
                }
                var next10 = [];
                for (var j = 0; j < 10; j++) {
                    var start = Math.floor(j * 4.8);
                    var end = Math.min(48, Math.floor((j + 1) * 4.8));
                    var peak = 0;
                    for (var k = start; k < end; k++) {
                        if (next48[k] > peak) peak = next48[k];
                    }
                    next10.push(peak);
                }
                root.bars48 = next48;
                root.bars = next10;
                root.active = hasSound;
            }
        }
        onExited: {
            restartTimer.start();
        }
    }

    Timer {
        id: restartTimer
        interval: 2000
        repeat: false
        onTriggered: waveProc.running = true
    }

    Component.onDestruction: {
        restartTimer.stop();
        waveProc.running = false;
    }
}
