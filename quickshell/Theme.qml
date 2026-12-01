pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string colorsPath: Quickshell.env("HOME") + "/.config/hypr/colors/colors.lua"
    property var colorsJson: ({})

    function parseLuaColors(content) {
        if (!content || content.length === 0) return;
        var out = {};
        var lines = content.split("\n");
        var re = /M\.([a-zA-Z0-9_]+)\s*=\s*"rgba\(([0-9a-fA-F]{6})[0-9a-fA-F]{2}\)"/;
        for (var i = 0; i < lines.length; i++) {
            var m = re.exec(lines[i]);
            if (m) {
                out[m[1]] = "#" + m[2];
            }
        }
        root.colorsJson = out;
    }

    FileView {
        id: colorFile
        path: root.colorsPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.parseLuaColors(text())
    }

    function reload() {
        colorFile.reload();
    }

    property color primary: colorsJson.primary || "#adcae3"
    property color on_primary: colorsJson.on_primary || "#153347"
    property color secondary: colorsJson.secondary || "#bdc8d3"
    property color on_secondary: colorsJson.on_secondary || "#27323a"
    property color tertiary: colorsJson.tertiary || "#edbd97"
    property color on_tertiary: colorsJson.on_tertiary || "#472a0e"
    property color surface: colorsJson.surface || "#121315"
    property color on_surface: colorsJson.on_surface || "#e3e2e4"
    property color surface_container_low: colorsJson.surface_container_low || "#1a1c1d"
    property color surface_container: colorsJson.surface_container || "#1e2021"
    property color surface_container_high: colorsJson.surface_container_high || "#292a2c"
    property color surface_container_highest: colorsJson.surface_container_highest || "#343536"
    property color on_surface_variant: colorsJson.on_surface_variant || "#c3c7cd"
    property color outline: colorsJson.outline || "#8d9197"
    property color outline_variant: colorsJson.outline_variant || "#42474c"
    property color error: colorsJson.error || "#ffb4ab"
    property color on_error: colorsJson.on_error || "#690005"

    readonly property color barSurface: Qt.rgba(surface_container.r, surface_container.g, surface_container.b, 0.80)
    readonly property color text: on_surface
    readonly property color textDim: on_surface_variant
    readonly property color chip: surface_container_high
    readonly property color chipHover: surface_container_highest
    readonly property color hairline: outline_variant
    readonly property color popupBackground: surface_container
    readonly property color popupBorder: primary
    readonly property color activeAccent: primary
    readonly property color shadowColor: "#000000"
    readonly property real shadowOpacity: 0.30
    readonly property real shadowBlur: 0.45
    readonly property int shadowOffsetY: 2
    readonly property int shadowPad: 12

    readonly property int barHeight: 40
    readonly property int radius: 16
    readonly property int radiusTop: 18
    readonly property int padH: 14
    readonly property real barWidthFrac: 0.88
    readonly property string fontUI: "Sans"
    readonly property string fontMono: "Monospace"

    Behavior on primary { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on on_primary { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on secondary { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on tertiary { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on surface { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on on_surface { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on surface_container { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on surface_container_high { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on on_surface_variant { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
    Behavior on outline { ColorAnimation { duration: 200; easing.type: Easing.OutQuad } }
}
