import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    visible: false

    readonly property string eventsPath: Quickshell.env("HOME") + "/.config/quickshell/events.json"
    property var events: []

    function sortEvents(list) {
        var copy = list.slice();
        copy.sort(function(a, b) {
            var da = new Date(a.date + "T00:00:00").getTime();
            var db = new Date(b.date + "T00:00:00").getTime();
            return da - db;
        });
        return copy;
    }

    function reload() {
        reader.running = false;
        reader.running = true;
    }

    function addEvent(dateStr, title, description) {
        var list = root.events.slice();
        list.push({
            id: Date.now().toString(),
            date: dateStr,
            title: title,
            description: description
        });
        var sorted = root.sortEvents(list);
        root.events = sorted;
        saveEvents(sorted);
    }

    function removeEvent(eventId) {
        var list = root.events.filter(function(ev) { return ev.id !== eventId; });
        root.events = list;
        saveEvents(list);
    }

    function saveEvents(list) {
        var payload = JSON.stringify(list, null, 2);
        writer.command = [
            "python3", "-c",
            "import sys, os; p=sys.argv[1]; d=sys.argv[2]; open(p+'.tmp','w').write(d); os.replace(p+'.tmp', p)",
            root.eventsPath,
            payload
        ];
        writer.running = false;
        writer.running = true;
    }

    Process {
        id: reader
        command: ["cat", root.eventsPath]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parsed = JSON.parse(this.text);
                    if (Array.isArray(parsed)) {
                        root.events = root.sortEvents(parsed);
                    }
                } catch(e) {
                    root.events = [];
                }
            }
        }
    }

    Process {
        id: writer
    }
}
