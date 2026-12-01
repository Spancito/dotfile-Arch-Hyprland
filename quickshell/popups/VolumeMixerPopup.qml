import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import ".."

PanelWindow {
    id: root

    property var targetScreen: null
    property bool opened: false

    screen: targetScreen
    visible: opened
    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0
    anchors {
        top: true
        right: true
    }
    margins.top: 4
    margins.right: 24
    implicitWidth: 320
    implicitHeight: Math.max(120, Math.min(360, appList.contentHeight + 64))
    color: "transparent"

    readonly property var streamNodes: {
        var out = [];
        var list = Pipewire.nodes.values;
        for (var i = 0; i < list.length; i++) {
            var n = list[i];
            if (n && n.isStream && n.audio) {
                out.push(n);
            }
        }
        return out;
    }

    PwObjectTracker {
        objects: root.streamNodes
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.popupBackground
        border.width: 1
        border.color: Theme.popupBorder

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            Text {
                text: "Mezclador de Audio"
                font.family: Theme.fontUI
                font.pixelSize: 14
                font.weight: Font.Bold
                color: Theme.text
            }

            Text {
                visible: root.streamNodes.length === 0
                text: "No hay aplicaciones reproduciendo audio"
                font.family: Theme.fontUI
                font.pixelSize: 12
                color: Theme.textDim
            }

            ListView {
                id: appList
                width: parent.width
                height: parent.height - 32
                spacing: 10
                clip: true
                model: root.streamNodes

                delegate: Rectangle {
                    required property var modelData
                    readonly property real vol: modelData.audio ? modelData.audio.volume : 0
                    readonly property bool isMuted: modelData.audio ? modelData.audio.muted : false

                    width: appList.width
                    height: 54
                    radius: 10
                    color: Theme.chip

                    Column {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 4

                        Row {
                            width: parent.width
                            spacing: 8

                            Text {
                                width: parent.width - 42
                                elide: Text.ElideRight
                                text: modelData.nickname || modelData.name || "Aplicación"
                                font.family: Theme.fontUI
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: Theme.text
                            }

                            Text {
                                width: 34
                                horizontalAlignment: Text.AlignRight
                                text: isMuted ? "Mute" : Math.round(vol * 100) + "%"
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                color: isMuted ? Theme.error : Theme.primary
                            }
                        }

                        Slider {
                            width: parent.width
                            height: 18
                            from: 0
                            to: 1.5
                            value: vol
                            onMoved: {
                                if (modelData.audio) {
                                    modelData.audio.volume = value;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
