import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root

    property var targetScreen: null
    property bool opened: false
    property bool soundEnabled: false

    screen: targetScreen
    visible: opened
    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0
    anchors {
        top: true
    }
    margins.top: 4
    implicitWidth: 380
    implicitHeight: 590
    color: "transparent"

    property int activeGame: 0

    property int pomoMode: 0
    property int pomoSeconds: 1500
    property bool pomoRunning: false

    Process {
        id: sfxProc
    }

    function playSfx() {
        if (!soundEnabled) return;
        sfxProc.running = false;
        sfxProc.command = ["bash", "-c", "paplay /usr/share/sounds/freedesktop/stereo/message.oga >/dev/null 2>&1 || canberra-gtk-play -i bell >/dev/null 2>&1 || true"];
        sfxProc.running = true;
    }

    function setPomoMode(mode) {
        pomoRunning = false;
        pomoMode = mode;
        if (mode === 0) pomoSeconds = 1500;
        else if (mode === 1) pomoSeconds = 300;
        else pomoSeconds = 900;
    }

    function formatPomo(sec) {
        var m = Math.floor(sec / 60);
        var s = sec % 60;
        return String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0");
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.pomoRunning
        onTriggered: {
            if (root.pomoSeconds > 0) {
                root.pomoSeconds -= 1;
            } else {
                root.pomoRunning = false;
                root.playSfx();
            }
        }
    }

    readonly property var bbShapes: [
        [[0,0]],
        [[0,0],[0,1]],
        [[0,0],[1,0]],
        [[0,0],[0,1],[0,2]],
        [[0,0],[1,0],[2,0]],
        [[0,0],[0,1],[1,0],[1,1]],
        [[0,0],[1,0],[1,1]]
    ]

    property var bbGrid: {
        var arr = [];
        for (var i = 0; i < 36; i++) arr.push(0);
        return arr;
    }
    property int bbScore: 0
    property var bbTray: [1, 3, 5]
    property int bbSelectedSlot: 0

    function bbRefillTray() {
        var t = [];
        for (var i = 0; i < 3; i++) {
            t.push(Math.floor(Math.random() * bbShapes.length));
        }
        bbTray = t;
        bbSelectedSlot = 0;
    }

    function bbPlace(idx) {
        if (bbSelectedSlot < 0 || bbTray[bbSelectedSlot] < 0) return;
        var shape = bbShapes[bbTray[bbSelectedSlot]];
        var r = Math.floor(idx / 6);
        var c = idx % 6;
        var g = bbGrid.slice();

        for (var k = 0; k < shape.length; k++) {
            var nr = r + shape[k][0];
            var nc = c + shape[k][1];
            if (nr < 0 || nr >= 6 || nc < 0 || nc >= 6) return;
            if (g[nr * 6 + nc] !== 0) return;
        }

        for (var k2 = 0; k2 < shape.length; k2++) {
            var nr2 = r + shape[k2][0];
            var nc2 = c + shape[k2][1];
            g[nr2 * 6 + nc2] = 1;
        }
        bbScore += shape.length * 10;
        playSfx();

        var fullRows = [];
        for (var row = 0; row < 6; row++) {
            var fr = true;
            for (var col = 0; col < 6; col++) {
                if (g[row * 6 + col] === 0) fr = false;
            }
            if (fr) fullRows.push(row);
        }

        var fullCols = [];
        for (var col2 = 0; col2 < 6; col2++) {
            var fc = true;
            for (var row2 = 0; row2 < 6; row2++) {
                if (g[row2 * 6 + col2] === 0) fc = false;
            }
            if (fc) fullCols.push(col2);
        }

        for (var ri = 0; ri < fullRows.length; ri++) {
            for (var cc = 0; cc < 6; cc++) g[fullRows[ri] * 6 + cc] = 0;
            bbScore += 60;
        }
        for (var ci = 0; ci < fullCols.length; ci++) {
            for (var rr = 0; rr < 6; rr++) g[rr * 6 + fullCols[ci]] = 0;
            bbScore += 60;
        }

        bbGrid = g;

        var nextTray = bbTray.slice();
        nextTray[bbSelectedSlot] = -1;
        bbTray = nextTray;

        var nextSlot = -1;
        for (var s = 0; s < 3; s++) {
            if (nextTray[s] >= 0) {
                nextSlot = s;
                break;
            }
        }
        if (nextSlot === -1) {
            bbRefillTray();
        } else {
            bbSelectedSlot = nextSlot;
        }
    }

    function bbReset() {
        var arr = [];
        for (var i = 0; i < 36; i++) arr.push(0);
        bbGrid = arr;
        bbScore = 0;
        bbRefillTray();
    }

    property var numpuzBoard: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 0]
    property int numpuzMoves: 0

    function shuffleNumpuz() {
        var b = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 0];
        for (var i = b.length - 1; i > 0; i--) {
            var j = Math.floor(Math.random() * (i + 1));
            var tmp = b[i];
            b[i] = b[j];
            b[j] = tmp;
        }
        numpuzBoard = b;
        numpuzMoves = 0;
    }

    function moveNumpuz(idx) {
        var emptyIdx = numpuzBoard.indexOf(0);
        var r1 = Math.floor(idx / 4), c1 = idx % 4;
        var r2 = Math.floor(emptyIdx / 4), c2 = emptyIdx % 4;
        if (Math.abs(r1 - r2) + Math.abs(c1 - c2) === 1) {
            var b = numpuzBoard.slice();
            b[emptyIdx] = b[idx];
            b[idx] = 0;
            numpuzBoard = b;
            numpuzMoves += 1;
            playSfx();
        }
    }

    property var simonSeq: []
    property int simonStep: 0
    property int simonLit: -1
    property bool simonShowing: false
    property int simonScore: 0

    function startSimon() {
        simonSeq = [Math.floor(Math.random() * 9)];
        simonScore = 0;
        simonStep = 0;
        playSimonSeq();
    }

    function playSimonSeq() {
        simonShowing = true;
        simonStep = 0;
        simonShowTimer.start();
    }

    Timer {
        id: simonShowTimer
        interval: 550
        repeat: true
        onTriggered: {
            if (root.simonStep < root.simonSeq.length) {
                root.simonLit = root.simonSeq[root.simonStep];
                root.playSfx();
                simonOffTimer.start();
                root.simonStep += 1;
            } else {
                stop();
                root.simonShowing = false;
                root.simonStep = 0;
            }
        }
    }

    Timer {
        id: simonOffTimer
        interval: 300
        repeat: false
        onTriggered: root.simonLit = -1
    }

    function pressSimon(padIdx) {
        if (simonShowing || simonSeq.length === 0) return;
        simonLit = padIdx;
        simonOffTimer.start();
        playSfx();
        if (padIdx === simonSeq[simonStep]) {
            simonStep += 1;
            if (simonStep === simonSeq.length) {
                simonScore += 1;
                var next = simonSeq.slice();
                next.push(Math.floor(Math.random() * 9));
                simonSeq = next;
                playSimonSeq();
            }
        } else {
            simonSeq = [];
            simonScore = 0;
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.popupBackground
        border.width: 1
        border.color: Theme.popupBorder

        Column {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            Row {
                width: parent.width
                spacing: 6

                Repeater {
                    model: ["Block Blast", "Numpuz", "Simón Dice"]
                    delegate: Rectangle {
                        required property int index
                        required property string modelData
                        width: (parent.width - 48) / 3
                        height: 30
                        radius: 10
                        color: root.activeGame === index ? Theme.primary : Theme.chip

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.family: Theme.fontUI
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            color: root.activeGame === index ? Theme.on_primary : Theme.text
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.activeGame = index
                        }
                    }
                }

                Rectangle {
                    width: 30
                    height: 30
                    radius: 10
                    color: root.soundEnabled ? Theme.primary : Theme.chip

                    Text {
                        anchors.centerIn: parent
                        text: root.soundEnabled ? "󰕾" : "󰝟"
                        font.pixelSize: 14
                        color: root.soundEnabled ? Theme.on_primary : Theme.textDim
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.soundEnabled = !root.soundEnabled
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 340
                radius: 12
                color: Theme.surface

                Column {
                    visible: root.activeGame === 0
                    anchors.centerIn: parent
                    spacing: 8

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 16
                        Text {
                            text: "Puntos: " + root.bbScore
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            color: Theme.text
                        }
                        Text {
                            text: "Reiniciar"
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: Theme.primary
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.bbReset()
                            }
                        }
                    }

                    Grid {
                        anchors.horizontalCenter: parent.horizontalCenter
                        columns: 6
                        spacing: 4

                        Repeater {
                            model: 36
                            delegate: Rectangle {
                                required property int index
                                width: 32
                                height: 32
                                radius: 6
                                color: root.bbGrid[index] === 1 ? Theme.primary : Theme.chip
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.bbPlace(index)
                                }
                            }
                        }
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 10

                        Repeater {
                            model: 3
                            delegate: Rectangle {
                                required property int index
                                readonly property int shapeIdx: root.bbTray[index]
                                width: 76
                                height: 64
                                radius: 10
                                color: root.bbSelectedSlot === index && shapeIdx >= 0 ? Theme.chipHover : Theme.chip
                                border.width: root.bbSelectedSlot === index && shapeIdx >= 0 ? 2 : 0
                                border.color: Theme.primary

                                Grid {
                                    anchors.centerIn: parent
                                    visible: shapeIdx >= 0
                                    columns: 3
                                    spacing: 3

                                    Repeater {
                                        model: 9
                                        delegate: Rectangle {
                                            required property int index
                                            readonly property int cellR: Math.floor(index / 3)
                                            readonly property int cellC: index % 3
                                            readonly property bool filled: {
                                                if (shapeIdx < 0) return false;
                                                var sh = root.bbShapes[shapeIdx];
                                                for (var k = 0; k < sh.length; k++) {
                                                    if (sh[k][0] === cellR && sh[k][1] === cellC) return true;
                                                }
                                                return false;
                                            }
                                            width: 14
                                            height: 14
                                            radius: 3
                                            color: filled ? Theme.primary : "transparent"
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: shapeIdx >= 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: {
                                        if (shapeIdx >= 0) root.bbSelectedSlot = index;
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    visible: root.activeGame === 1
                    anchors.centerIn: parent
                    spacing: 8

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 16
                        Text {
                            text: "Movimientos: " + root.numpuzMoves
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            color: Theme.text
                        }
                        Text {
                            text: "Mezclar"
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: Theme.primary
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.shuffleNumpuz()
                            }
                        }
                    }

                    Grid {
                        anchors.horizontalCenter: parent.horizontalCenter
                        columns: 4
                        spacing: 6

                        Repeater {
                            model: 16
                            delegate: Rectangle {
                                required property int index
                                readonly property int val: root.numpuzBoard[index]
                                width: 58
                                height: 58
                                radius: 10
                                color: val === 0 ? "transparent" : Theme.chip
                                border.width: val === 0 ? 1 : 0
                                border.color: Theme.hairline

                                Text {
                                    anchors.centerIn: parent
                                    visible: val !== 0
                                    text: val
                                    font.family: Theme.fontMono
                                    font.pixelSize: 16
                                    font.weight: Font.Bold
                                    color: Theme.text
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: val !== 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: root.moveNumpuz(index)
                                }
                            }
                        }
                    }
                }

                Column {
                    visible: root.activeGame === 2
                    anchors.centerIn: parent
                    spacing: 8

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 16
                        Text {
                            text: "Racha: " + root.simonScore
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            color: Theme.text
                        }
                        Text {
                            text: "Iniciar"
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: Theme.primary
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.startSimon()
                            }
                        }
                    }

                    Grid {
                        anchors.horizontalCenter: parent.horizontalCenter
                        columns: 3
                        spacing: 8

                        Repeater {
                            model: [
                                "#e06c75", "#98c379", "#e5c07b",
                                "#61afef", "#c678dd", "#56b6c2",
                                "#d19a66", "#be5046", "#7ec8e3"
                            ]
                            delegate: Rectangle {
                                required property int index
                                required property string modelData
                                width: 76
                                height: 76
                                radius: 12
                                color: modelData
                                opacity: root.simonLit === index ? 1.0 : 0.42

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.pressSimon(index)
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.hairline
            }

            Column {
                width: parent.width
                spacing: 8

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8

                    Repeater {
                        model: ["25 min", "5 min", "15 min"]
                        delegate: Rectangle {
                            required property int index
                            required property string modelData
                            width: 80
                            height: 26
                            radius: 8
                            color: root.pomoMode === index ? Theme.primary : Theme.chip

                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                font.family: Theme.fontUI
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                color: root.pomoMode === index ? Theme.on_primary : Theme.text
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.setPomoMode(index)
                            }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.formatPomo(root.pomoSeconds)
                    font.family: Theme.fontMono
                    font.pixelSize: 28
                    font.weight: Font.Bold
                    color: Theme.text
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 12

                    Rectangle {
                        width: 96
                        height: 28
                        radius: 10
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: root.pomoRunning ? "Pausar" : "Iniciar"
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: Theme.on_primary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.pomoRunning = !root.pomoRunning
                        }
                    }

                    Rectangle {
                        width: 96
                        height: 28
                        radius: 10
                        color: Theme.chip

                        Text {
                            anchors.centerIn: parent
                            text: "Reiniciar"
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            color: Theme.text
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.setPomoMode(root.pomoMode)
                        }
                    }
                }
            }
        }
    }
}
