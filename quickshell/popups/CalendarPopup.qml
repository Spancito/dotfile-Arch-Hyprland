import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root

    property var targetScreen: null
    property var eventsService: null
    property bool opened: false

    screen: targetScreen
    visible: opened
    focusable: true
    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0
    anchors {
        top: true
    }
    margins.top: 4
    implicitWidth: 380
    implicitHeight: formOpen ? 560 : 470
    color: "transparent"

    readonly property var clockLocale: Qt.locale("es_MX")
    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()
    property bool formOpen: false
    property string selectedDateStr: ""

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate();
    }

    function firstWeekday(year, month) {
        var d = new Date(year, month, 1).getDay();
        return d === 0 ? 6 : d - 1;
    }

    function formatDateStr(year, month, day) {
        var m = String(month + 1).padStart(2, "0");
        var d = String(day).padStart(2, "0");
        return year + "-" + m + "-" + d;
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
            spacing: 12

            Column {
                width: parent.width
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.clockLocale.toString(clock.date, "hh:mm:ss AP")
                    font.family: Theme.fontMono
                    font.pixelSize: 28
                    font.weight: Font.Bold
                    color: Theme.primary
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.clockLocale.toString(clock.date, "dddd, d 'de' MMMM yyyy")
                    font.family: Theme.fontUI
                    font.pixelSize: 12
                    color: Theme.textDim
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.hairline
            }

            Row {
                width: parent.width
                height: 28

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: prevM.containsMouse ? Theme.chipHover : Theme.chip
                    Text {
                        anchors.centerIn: parent
                        text: "<"
                        color: Theme.text
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: prevM
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.viewMonth === 0) {
                                root.viewMonth = 11;
                                root.viewYear -= 1;
                            } else {
                                root.viewMonth -= 1;
                            }
                        }
                    }
                }

                Text {
                    width: parent.width - 56
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: root.clockLocale.monthName(root.viewMonth) + " " + root.viewYear
                    font.family: Theme.fontUI
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Theme.text
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: nextM.containsMouse ? Theme.chipHover : Theme.chip
                    Text {
                        anchors.centerIn: parent
                        text: ">"
                        color: Theme.text
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: nextM
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.viewMonth === 11) {
                                root.viewMonth = 0;
                                root.viewYear += 1;
                            } else {
                                root.viewMonth += 1;
                            }
                        }
                    }
                }
            }

            Grid {
                width: parent.width
                columns: 7
                columnSpacing: 4
                rowSpacing: 4

                Repeater {
                    model: ["Lu", "Ma", "Mi", "Ju", "Vi", "Sá", "Do"]
                    delegate: Text {
                        required property string modelData
                        width: (parent.width - 24) / 7
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        font.family: Theme.fontUI
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: Theme.textDim
                    }
                }

                Repeater {
                    model: 42
                    delegate: Rectangle {
                        required property int index
                        readonly property int offset: root.firstWeekday(root.viewYear, root.viewMonth)
                        readonly property int totalDays: root.daysInMonth(root.viewYear, root.viewMonth)
                        readonly property int dayNum: index - offset + 1
                        readonly property bool validDay: dayNum >= 1 && dayNum <= totalDays
                        readonly property string dateStr: validDay ? root.formatDateStr(root.viewYear, root.viewMonth, dayNum) : ""
                        readonly property bool isToday: {
                            var now = new Date();
                            return validDay && now.getFullYear() === root.viewYear && now.getMonth() === root.viewMonth && now.getDate() === dayNum;
                        }
                        readonly property bool isPast: {
                            if (!validDay) return false;
                            var now = new Date();
                            var today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
                            var cellDate = new Date(root.viewYear, root.viewMonth, dayNum);
                            return cellDate < today;
                        }

                        width: (parent.width - 24) / 7
                        height: 28
                        radius: 8
                        color: isToday
                            ? Theme.primary
                            : (dayMouse.containsMouse && validDay ? Theme.chipHover : (validDay ? Theme.chip : "transparent"))

                        Text {
                            anchors.centerIn: parent
                            visible: validDay
                            text: validDay ? dayNum : ""
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.weight: isToday ? Font.Bold : Font.Normal
                            color: isToday ? Theme.on_primary : Theme.text
                        }

                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: validDay ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: mouse => {
                                if (!validDay || isPast) return;
                                if (mouse.button === Qt.RightButton) {
                                    root.selectedDateStr = dateStr;
                                    root.formOpen = true;
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: root.formOpen
                width: parent.width
                height: 110
                radius: 10
                color: Theme.chip
                border.width: 1
                border.color: Theme.primary

                Column {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 6

                    Text {
                        text: "Recordatorio para " + root.selectedDateStr
                        font.family: Theme.fontUI
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        color: Theme.primary
                    }

                    TextField {
                        id: titleInput
                        width: parent.width
                        height: 28
                        placeholderText: "Título"
                        color: Theme.text
                        font.pixelSize: 12
                        background: Rectangle {
                            color: Theme.surface
                            radius: 6
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: 6

                        TextField {
                            id: descInput
                            width: parent.width - 110
                            height: 28
                            placeholderText: "Descripción"
                            color: Theme.text
                            font.pixelSize: 12
                            background: Rectangle {
                                color: Theme.surface
                                radius: 6
                            }
                        }

                        Rectangle {
                            width: 50
                            height: 28
                            radius: 6
                            color: Theme.primary
                            Text {
                                anchors.centerIn: parent
                                text: "Guardar"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                color: Theme.on_primary
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (titleInput.text.trim().length > 0 && root.eventsService) {
                                        root.eventsService.addEvent(root.selectedDateStr, titleInput.text.trim(), descInput.text.trim());
                                        titleInput.text = "";
                                        descInput.text = "";
                                        root.formOpen = false;
                                    }
                                }
                            }
                        }

                        Rectangle {
                            width: 48
                            height: 28
                            radius: 6
                            color: Theme.surface
                            Text {
                                anchors.centerIn: parent
                                text: "Cerrar"
                                font.pixelSize: 11
                                color: Theme.textDim
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.formOpen = false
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

            Text {
                text: "Próximos eventos:"
                font.family: Theme.fontUI
                font.pixelSize: 11
                color: Theme.textDim
            }

            ListView {
                width: parent.width
                height: 76
                orientation: ListView.Horizontal
                spacing: 8
                clip: true
                model: root.eventsService ? root.eventsService.events : []

                delegate: Rectangle {
                    required property var modelData
                    width: 150
                    height: 74
                    radius: 10
                    color: Theme.chip

                    Column {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 2

                        Row {
                            width: parent.width
                            Text {
                                width: parent.width - 16
                                text: modelData.date
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                color: Theme.primary
                            }
                            Text {
                                text: "x"
                                font.pixelSize: 11
                                color: Theme.error
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (root.eventsService) root.eventsService.removeEvent(modelData.id);
                                    }
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: modelData.title
                            font.family: Theme.fontUI
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: Theme.text
                        }

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: modelData.description
                            font.family: Theme.fontUI
                            font.pixelSize: 10
                            color: Theme.textDim
                        }
                    }
                }
            }
        }
    }
}
