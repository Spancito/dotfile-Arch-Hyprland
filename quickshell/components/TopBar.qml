import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: bar

    required property var modelData
    property var audioWaveService: null
    property var lyricsService: null

    signal toggleMusicPopup(var screenObj, real moduleX)
    signal toggleCalendarPopup(var screenObj)
    signal toggleGamesPopup(var screenObj)
    signal toggleVolumePopup(var screenObj)

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }

    readonly property int sideMargin: Math.round(((screen ? screen.width : 1920) * (1 - Theme.barWidthFrac)) / 2)
    readonly property int barWidth: (screen ? screen.width : 1920) - sideMargin * 2

    implicitHeight: Theme.barHeight + Theme.shadowPad
    exclusiveZone: Theme.barHeight
    color: "transparent"

    Item {
        id: barFrame
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: bar.barWidth
        height: Theme.barHeight + Theme.shadowPad

        Shape {
            id: barBg
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            height: Theme.barHeight
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Theme.shadowColor
                shadowOpacity: Theme.shadowOpacity
                shadowBlur: Theme.shadowBlur
                shadowVerticalOffset: Theme.shadowOffsetY
            }

            ShapePath {
                fillColor: Theme.barSurface
                strokeWidth: 0
                strokeColor: "transparent"

                startX: 0
                startY: 0

                PathArc {
                    x: Theme.radiusTop
                    y: Theme.radiusTop
                    radiusX: Theme.radiusTop
                    radiusY: Theme.radiusTop
                    direction: PathArc.Clockwise
                }

                PathLine {
                    x: Theme.radiusTop
                    y: Theme.barHeight - Theme.radius
                }

                PathArc {
                    x: Theme.radiusTop + Theme.radius
                    y: Theme.barHeight
                    radiusX: Theme.radius
                    radiusY: Theme.radius
                    direction: PathArc.Counterclockwise
                }

                PathLine {
                    x: barBg.width - Theme.radiusTop - Theme.radius
                    y: Theme.barHeight
                }

                PathArc {
                    x: barBg.width - Theme.radiusTop
                    y: Theme.barHeight - Theme.radius
                    radiusX: Theme.radius
                    radiusY: Theme.radius
                    direction: PathArc.Counterclockwise
                }

                PathLine {
                    x: barBg.width - Theme.radiusTop
                    y: Theme.radiusTop
                }

                PathArc {
                    x: barBg.width
                    y: 0
                    radiusX: Theme.radiusTop
                    radiusY: Theme.radiusTop
                    direction: PathArc.Clockwise
                }

                PathLine {
                    x: 0
                    y: 0
                }
            }

            ShapePath {
                fillColor: "transparent"
                strokeWidth: 1
                strokeColor: Theme.primary

                startX: 0
                startY: 0

                PathArc {
                    x: Theme.radiusTop
                    y: Theme.radiusTop
                    radiusX: Theme.radiusTop
                    radiusY: Theme.radiusTop
                    direction: PathArc.Clockwise
                }

                PathLine {
                    x: Theme.radiusTop
                    y: Theme.barHeight - Theme.radius
                }

                PathArc {
                    x: Theme.radiusTop + Theme.radius
                    y: Theme.barHeight
                    radiusX: Theme.radius
                    radiusY: Theme.radius
                    direction: PathArc.Counterclockwise
                }

                PathLine {
                    x: barBg.width - Theme.radiusTop - Theme.radius
                    y: Theme.barHeight
                }

                PathArc {
                    x: barBg.width - Theme.radiusTop
                    y: Theme.barHeight - Theme.radius
                    radiusX: Theme.radius
                    radiusY: Theme.radius
                    direction: PathArc.Counterclockwise
                }

                PathLine {
                    x: barBg.width - Theme.radiusTop
                    y: Theme.radiusTop
                }

                PathArc {
                    x: barBg.width
                    y: 0
                    radiusX: Theme.radiusTop
                    radiusY: Theme.radiusTop
                    direction: PathArc.Clockwise
                }
            }
        }

        Item {
            id: barContent
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Theme.radiusTop + Theme.padH
            anchors.rightMargin: Theme.radiusTop + Theme.padH
            height: Theme.barHeight

            WorkspacesModule {
                id: workspacesMod
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                monitorName: bar.screen ? bar.screen.name : ""
            }

            Item {
                id: barLyricsBox
                anchors.left: workspacesMod.right
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 240
                height: 28
                clip: true
                visible: bar.lyricsService !== null && bar.lyricsService.enabled && bar.lyricsService.currentLine.length > 0

                property string activeText: bar.lyricsService ? bar.lyricsService.currentLine : ""

                onActiveTextChanged: {
                    lyricSlideUp.restart();
                    if (lyricText.implicitWidth > barLyricsBox.width) {
                        lyricScroll.restart();
                    } else {
                        lyricScroll.stop();
                        lyricText.x = 0;
                    }
                }

                Text {
                    id: lyricText
                    y: 4
                    text: barLyricsBox.activeText
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.primary

                    NumberAnimation {
                        id: lyricSlideUp
                        target: lyricText
                        property: "y"
                        from: 22
                        to: 4
                        duration: 240
                        easing.type: Easing.OutCubic
                    }

                    SequentialAnimation {
                        id: lyricScroll
                        PauseAnimation { duration: 700 }
                        NumberAnimation {
                            target: lyricText
                            property: "x"
                            from: 0
                            to: Math.min(0, barLyricsBox.width - lyricText.implicitWidth - 8)
                            duration: Math.max(1200, (lyricText.implicitWidth - barLyricsBox.width) * 28)
                            easing.type: Easing.Linear
                        }
                    }
                }
            }

            ClockModule {
                anchors.centerIn: parent
                onLeftClicked: bar.toggleCalendarPopup(bar.screen)
                onRightClicked: bar.toggleGamesPopup(bar.screen)
            }

            Row {
                id: rightRow
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                MediaModule {
                    anchors.verticalCenter: parent.verticalCenter
                    audioWaveService: bar.audioWaveService
                    lyricsService: bar.lyricsService
                    onLeftClicked: moduleX => bar.toggleMusicPopup(bar.screen, moduleX)
                }

                TrayModule {
                    anchors.verticalCenter: parent.verticalCenter
                    barWindow: bar
                }

                MouseBatteryModule {
                    anchors.verticalCenter: parent.verticalCenter
                }

                VolumeModule {
                    anchors.verticalCenter: parent.verticalCenter
                    onLeftClicked: bar.toggleVolumePopup(bar.screen)
                }
            }
        }
    }
}
