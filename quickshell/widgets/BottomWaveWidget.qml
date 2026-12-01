import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root

    required property var modelData
    property var audioWaveService: null

    screen: modelData
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    implicitHeight: 160

    anchors {
        left: true
        right: true
        bottom: true
    }

    readonly property var currentBars: root.audioWaveService ? root.audioWaveService.bars48 : []
    readonly property bool isActive: root.audioWaveService ? root.audioWaveService.active : false

    Item {
        anchors.fill: parent
        opacity: root.isActive ? 1.0 : 0.0

        Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutQuad } }

        Repeater {
            model: 48

            delegate: Item {
                id: slot
                required property int index
                readonly property real dist: Math.abs(index - 23.5) / 23.5
                readonly property int bandIdx: root.currentBars.length > 0 ? Math.min(root.currentBars.length - 1, Math.round(dist * (root.currentBars.length - 1))) : 0
                readonly property real val: root.currentBars.length > bandIdx ? root.currentBars[bandIdx] : 0
                readonly property real slotWidth: parent.width / 48

                x: index * slotWidth + (slotWidth - 3) / 2
                y: 0
                width: 3
                height: parent.height

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: 3
                    height: Math.max(2, Math.round(slot.val * parent.height))
                    radius: 1.5

                    Behavior on height { NumberAnimation { duration: 16; easing.type: Easing.Linear } }

                    gradient: Gradient {
                        GradientStop {
                            position: 0.0
                            color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.90)
                        }
                        GradientStop {
                            position: 0.55
                            color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.42)
                        }
                        GradientStop {
                            position: 1.0
                            color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.03)
                        }
                    }
                }
            }
        }
    }
}
