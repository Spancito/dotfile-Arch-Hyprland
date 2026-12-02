import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root

    required property var modelData
    property var lyricsService: null

    screen: modelData
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    implicitWidth: 680
    implicitHeight: 110
    visible: lyricsService !== null && lyricsService.currentLine.length > 0

    anchors {
        top: true
    }
    margins.top: 48

    Column {
        anchors.centerIn: parent
        width: parent.width
        spacing: 6

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.lyricsService ? root.lyricsService.prevLine : ""
            font.family: Theme.fontUI
            font.pixelSize: 13
            color: Theme.textDim
            opacity: 0.35
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.lyricsService ? root.lyricsService.currentLine : ""
            font.family: Theme.fontUI
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: Theme.primary
            opacity: 0.88
            style: Text.Outline
            styleColor: Qt.rgba(0, 0, 0, 0.35)
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.lyricsService ? root.lyricsService.nextLine : ""
            font.family: Theme.fontUI
            font.pixelSize: 13
            color: Theme.textDim
            opacity: 0.35
        }
    }
}
