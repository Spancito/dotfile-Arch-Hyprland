import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import ".."

Rectangle {
    id: root

    signal leftClicked()

    readonly property var audioNode: Pipewire.defaultAudioSink
    readonly property real level: audioNode && audioNode.audio ? audioNode.audio.volume : 0
    readonly property bool muted: audioNode && audioNode.audio ? audioNode.audio.muted : false
    readonly property real meterValue: muted ? 0 : Math.max(0, Math.min(1, level))

    implicitWidth: 30
    implicitHeight: 30
    radius: 15
    color: mouseArea.containsMouse ? Theme.chipHover : Theme.chip

    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutQuad } }

    PwObjectTracker {
        objects: root.audioNode ? [root.audioNode] : []
    }

    Shape {
        anchors.centerIn: parent
        width: 26
        height: 26
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: 2
            strokeColor: Theme.hairline
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: 13
                centerY: 13
                radiusX: 11.5
                radiusY: 11.5
                startAngle: -90
                sweepAngle: 360
            }
        }

        ShapePath {
            strokeWidth: 2
            strokeColor: Theme.primary
            fillColor: "transparent"
            capStyle: root.meterValue > 0 ? ShapePath.RoundCap : ShapePath.FlatCap

            PathAngleArc {
                centerX: 13
                centerY: 13
                radiusX: 11.5
                radiusY: 11.5
                startAngle: -90
                sweepAngle: 360 * root.meterValue
            }
        }
    }

    readonly property string volumeIconName: root.muted || root.level <= 0.001 ? "audio-volume-muted" : (root.level < 0.33 ? "audio-volume-low" : (root.level < 0.66 ? "audio-volume-medium" : "audio-volume-high"))

    IconImage {
        anchors.centerIn: parent
        implicitSize: 16
        source: Quickshell.iconPath(root.volumeIconName, true)
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.leftClicked()
        onWheel: wheel => {
            if (!root.audioNode || !root.audioNode.audio) return;
            var delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            var next = Math.max(0, Math.min(1.5, root.audioNode.audio.volume + delta));
            root.audioNode.audio.volume = next;
        }
    }
}
