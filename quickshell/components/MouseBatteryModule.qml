import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import ".."

Rectangle {
    id: root

    property int percentage: -1
    property string statusText: ""
    readonly property real meterValue: percentage >= 0 ? Math.max(0, Math.min(1, percentage / 100.0)) : 0
    readonly property bool isCharging: statusText.toLowerCase() === "charging"

    visible: percentage >= 0
    implicitWidth: visible ? 30 : 0
    implicitHeight: 30
    radius: 15
    color: mouseArea.containsMouse ? Theme.chipHover : Theme.chip

    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutQuad } }

    Process {
        id: batReader
        command: [
            "bash", "-c",
            "for d in /sys/class/power_supply/hidpp_battery_*; do " +
            "if [ -f \"$d/capacity\" ]; then " +
            "cat \"$d/capacity\"; " +
            "cat \"$d/status\" 2>/dev/null || echo ''; " +
            "break; fi; done"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.trim().split("\n");
                if (lines.length >= 1 && lines[0].length > 0) {
                    var val = parseInt(lines[0], 10);
                    root.percentage = isNaN(val) ? -1 : val;
                    root.statusText = lines.length >= 2 ? lines[1].trim() : "";
                } else {
                    root.percentage = -1;
                    root.statusText = "";
                }
            }
        }
    }

    Timer {
        interval: 15000
        repeat: true
        running: true
        onTriggered: {
            batReader.running = false;
            batReader.running = true;
        }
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
            strokeColor: root.percentage <= 15 ? Theme.error : Theme.primary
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

    IconImage {
        anchors.centerIn: parent
        implicitSize: 16
        source: Quickshell.iconPath("input-mouse", true)
        layer.enabled: true
        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: Theme.text
            brightness: 1.4
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
    }

    PopupWindow {
        anchor.item: root
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 8
        visible: mouseArea.containsMouse && root.percentage >= 0
        implicitWidth: tipText.implicitWidth + 20
        implicitHeight: 28
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: Theme.popupBackground
            border.width: 1
            border.color: Theme.primary

            Text {
                id: tipText
                anchors.centerIn: parent
                text: root.percentage + "%" + (root.isCharging ? " (Cargando)" : "")
                font.family: Theme.fontUI
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.text
            }
        }
    }
}
