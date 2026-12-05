import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    required property var wallpaperService

    WlrLayershell.layer: WlrLayer.Background
    exclusiveZone: -1
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    visible: slotA.opacity > 0.01 || slotB.opacity > 0.01 || (root.wallpaperService && root.wallpaperService.currentIsVideo)

    property bool activeIsA: true
    property string loadedPath: ""

    Connections {
        target: root.wallpaperService
        function onCurrentWallpaperChanged(path, isVideo) {
            root.loadWallpaper(path, isVideo);
        }
    }

    Component.onCompleted: {
        if (root.wallpaperService && root.wallpaperService.currentPath.length > 0) {
            root.loadWallpaper(root.wallpaperService.currentPath, root.wallpaperService.currentIsVideo);
        }
    }

    function loadWallpaper(path, isVideo) {
        if (!path || path.length === 0) return;
        if (path === root.loadedPath) return;
        root.loadedPath = path;

        if (!isVideo) {
            slotA.fadeOutAndStop();
            slotB.fadeOutAndStop();
            return;
        }

        var incoming = root.activeIsA ? slotB : slotA;
        var current = root.activeIsA ? slotA : slotB;

        current.z = 1;
        incoming.z = 2;
        incoming.opacity = 0;
        incoming.scale = 1.12;
        incoming.isVideo = true;
        incoming.readyToShow = false;
        incoming.vidSource = "file://" + path;
        incoming.playVideo();
    }

    function finishTransition(incomingSlot) {
        var outgoing = (incomingSlot === slotA) ? slotB : slotA;
        outgoing.stopVideo();
        outgoing.opacity = 0;
        outgoing.z = 0;
        incomingSlot.z = 1;
        root.activeIsA = (incomingSlot === slotA);
    }

    component WallpaperSlot: Item {
        id: slot
        anchors.fill: parent
        opacity: 0

        property bool isVideo: false
        property string vidSource: ""
        property bool readyToShow: false

        function playVideo() {
            player.play();
        }

        function stopVideo() {
            player.stop();
            vidSource = "";
        }

        function fadeOutAndStop() {
            fadeOutAnim.start();
        }

        function triggerFadeIn() {
            if (readyToShow) return;
            readyToShow = true;
            outerAnim.start();
        }

        NumberAnimation {
            id: fadeOutAnim
            target: slot
            property: "opacity"
            to: 0.0
            duration: 450
            easing.type: Easing.InOutCubic
            running: false
            onFinished: {
                slot.stopVideo();
                slot.z = 0;
            }
        }

        ParallelAnimation {
            id: outerAnim
            NumberAnimation {
                target: slot
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: 800
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: slot
                property: "scale"
                from: 1.12
                to: 1.0
                duration: 800
                easing.type: Easing.OutCubic
            }
            onFinished: {
                if (slot.opacity >= 0.99) {
                    root.finishTransition(slot);
                }
            }
        }

        MediaPlayer {
            id: player
            source: slot.vidSource
            loops: -1
            audioOutput: AudioOutput {
                muted: true
                volume: 0
            }
            videoOutput: videoOut
            onPlayingChanged: {
                if (slot.isVideo && slot.vidSource.length > 0 && player.playing) {
                    slot.triggerFadeIn();
                }
            }
        }

        VideoOutput {
            id: videoOut
            anchors.fill: parent
            fillMode: VideoOutput.PreserveAspectCrop
            visible: slot.isVideo
        }
    }

    WallpaperSlot {
        id: slotA
    }

    WallpaperSlot {
        id: slotB
    }
}
