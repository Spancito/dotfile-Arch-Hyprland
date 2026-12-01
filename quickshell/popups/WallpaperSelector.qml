import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root

    property bool opened: false
    property var wallpapers: []
    property int selectedIndex: 0
    readonly property string wpDir: Quickshell.env("HOME") + "/.config/wallpapers/Pictures/Wallpapers"

    visible: opened
    focusable: true
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusiveZone: 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    onOpenedChanged: {
        if (opened) {
            listProc.running = false;
            listProc.running = true;
            keyScope.forceActiveFocus();
        }
    }

    Process {
        id: listProc
        command: ["bash", "-c", "find '" + root.wpDir + "' -maxdepth 1 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \\) | sort"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.trim().split("\n");
                var arr = [];
                for (var i = 0; i < lines.length; i++) {
                    if (lines[i].length > 0) arr.push(lines[i]);
                }
                root.wallpapers = arr;
                if (root.selectedIndex >= arr.length) {
                    root.selectedIndex = 0;
                }
            }
        }
    }

    Process {
        id: applyProc
    }

    function applyWallpaper(path) {
        if (!path || path.length === 0) return;
        var cmd = "pgrep -x awww-daemon >/dev/null 2>&1 || awww-daemon >/dev/null 2>&1 & " +
                  "awww img '" + path + "' --transition-type any --transition-angle 30 --transition-step 90 --transition-duration 1.5 & " +
                  "(HEX=$(python3 " + Quickshell.env("HOME") + "/.config/quickshell/scripts/dominant_color.py '" + path + "' 2>/dev/null); " +
                  "if [ -n \"$HEX\" ]; then matugen color hex \"$HEX\" --type scheme-fidelity; else matugen image '" + path + "' --type scheme-fidelity; fi; hyprctl reload); " +
                  "echo '" + path + "' > /tmp/current_wallpaper_path";
        applyProc.running = false;
        applyProc.command = ["bash", "-c", cmd];
        applyProc.running = true;
        root.opened = false;
    }

    function moveSelection(delta) {
        var count = root.wallpapers.length;
        if (count === 0) return;
        root.selectedIndex = (root.selectedIndex + delta + count) % count;
    }

    FocusScope {
        id: keyScope
        anchors.fill: parent
        focus: true

        Keys.onLeftPressed: root.moveSelection(-1)
        Keys.onRightPressed: root.moveSelection(1)
        Keys.onEscapePressed: root.opened = false
        Keys.onReturnPressed: {
            if (root.wallpapers.length > 0) {
                root.applyWallpaper(root.wallpapers[root.selectedIndex]);
            }
        }
        Keys.onEnterPressed: {
            if (root.wallpapers.length > 0) {
                root.applyWallpaper(root.wallpapers[root.selectedIndex]);
            }
        }
        Keys.onSpacePressed: {
            if (root.wallpapers.length > 0) {
                root.applyWallpaper(root.wallpapers[root.selectedIndex]);
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.55)

            MouseArea {
                anchors.fill: parent
                onClicked: root.opened = false
            }

            Item {
                id: wheelContainer
                anchors.centerIn: parent
                width: 900
                height: 400

                Repeater {
                    model: root.wallpapers

                    delegate: Item {
                        id: card
                        required property int index
                        required property string modelData

                        readonly property int count: root.wallpapers.length
                        readonly property int rawDiff: index - root.selectedIndex
                        readonly property int wrappedDiff: {
                            if (count === 0) return 0;
                            var d = rawDiff;
                            if (d > count / 2) d -= count;
                            if (d < -count / 2) d += count;
                            return d;
                        }
                        readonly property bool isVisibleSlot: Math.abs(wrappedDiff) <= 3
                        readonly property real angleRad: wrappedDiff * 0.36
                        readonly property real arcRadius: 420

                        visible: isVisibleSlot
                        width: 280
                        height: 175
                        z: 100 - Math.abs(wrappedDiff) * 10
                        scale: wrappedDiff === 0 ? 1.18 : Math.max(0.62, 1.0 - Math.abs(wrappedDiff) * 0.16)
                        opacity: wrappedDiff === 0 ? 1.0 : Math.max(0.25, 1.0 - Math.abs(wrappedDiff) * 0.25)
                        rotation: wrappedDiff * 10

                        x: (wheelContainer.width - width) / 2 + Math.sin(angleRad) * arcRadius
                        y: (wheelContainer.height - height) / 2 + (1 - Math.cos(angleRad)) * arcRadius * 0.45

                        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.radius
                            color: Theme.chip
                            border.width: card.wrappedDiff === 0 ? 3 : 1
                            border.color: card.wrappedDiff === 0 ? Theme.primary : Theme.hairline
                            clip: true

                            Image {
                                anchors.fill: parent
                                anchors.margins: 3
                                fillMode: Image.PreserveAspectCrop
                                source: "file://" + card.modelData
                                asynchronous: true
                                sourceSize.width: 320
                                sourceSize.height: 200
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (card.wrappedDiff === 0) {
                                    root.applyWallpaper(card.modelData);
                                } else {
                                    root.selectedIndex = card.index;
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors.bottom: wheelContainer.bottom
                anchors.bottomMargin: -24
                anchors.horizontalCenter: parent.horizontalCenter
                width: hintText.implicitWidth + 28
                height: 30
                radius: 15
                color: Theme.popupBackground
                border.width: 1
                border.color: Theme.popupBorder
            }
        }
    }
}
