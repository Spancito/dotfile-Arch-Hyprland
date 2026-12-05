import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    readonly property string wpDir: Quickshell.env("HOME") + "/.config/wallpapers/Pictures/Wallpapers"
    readonly property string thumbScript: Quickshell.env("HOME") + "/.config/quickshell/scripts/video_thumb.sh"
    readonly property string dominantScript: Quickshell.env("HOME") + "/.config/quickshell/scripts/dominant_color.py"
    readonly property string findExpr: "\\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' -o -iname '*.m4v' \\)"

    signal currentWallpaperChanged(string path, bool isVideo)

    property string currentPath: ""
    property bool currentIsVideo: false

    function isVideoFile(path) {
        if (!path) return false;
        var lower = path.toLowerCase();
        return lower.endsWith(".mp4") ||
               lower.endsWith(".webm") ||
               lower.endsWith(".mkv") ||
               lower.endsWith(".mov") ||
               lower.endsWith(".m4v");
    }

    function applyWallpaper(path) {
        if (!path || path.length === 0) return;

        var isVid = isVideoFile(path);
        root.currentPath = path;
        root.currentIsVideo = isVid;
        root.currentWallpaperChanged(path, isVid);

        var cmd = "";
        if (isVid) {
            cmd = "THUMB=$(\"" + root.thumbScript + "\" '" + path + "' 2>/dev/null); " +
                  "TARGET=\"${THUMB:-" + path + "}\"; ";
        } else {
            cmd = "(pgrep -x awww-daemon >/dev/null 2>&1 || awww-daemon >/dev/null 2>&1 &) ; " +
                  "awww img '" + path + "' --transition-type outer --transition-angle 30 --transition-step 90 --transition-duration 1.5 & " +
                  "TARGET='" + path + "'; ";
        }

        cmd += "HEX=$(python3 \"" + root.dominantScript + "\" \"$TARGET\" 2>/dev/null); " +
               "if [ -n \"$HEX\" ]; then matugen color hex \"$HEX\" --type scheme-fidelity; " +
               "else matugen image \"$TARGET\" --type scheme-fidelity; fi; " +
               "hyprctl reload; " +
               "printf '%s\\n' '" + path + "' > /tmp/current_wallpaper_path";

        matugenProc.running = false;
        matugenProc.command = ["bash", "-c", cmd];
        matugenProc.running = true;
    }

    function changeRandomWallpaper() {
        randomPickProc.running = false;
        randomPickProc.running = true;
    }

    Component.onCompleted: {
        restoreProc.running = true;
    }

    Process {
        id: matugenProc
    }

    Process {
        id: randomPickProc
        command: ["bash", "-c", "find '" + root.wpDir + "' -maxdepth 1 -type f " + root.findExpr + " | shuf -n 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                var picked = this.text.trim();
                if (picked.length > 0) {
                    root.applyWallpaper(picked);
                }
            }
        }
    }

    Process {
        id: restoreProc
        command: ["bash", "-c", "if [ -s /tmp/current_wallpaper_path ]; then cat /tmp/current_wallpaper_path; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                var saved = this.text.trim();
                if (saved.length > 0) {
                    root.currentPath = saved;
                    root.currentIsVideo = root.isVideoFile(saved);
                    root.currentWallpaperChanged(saved, root.isVideoFile(saved));
                }
            }
        }
    }
}
