//@ pragma IconTheme Papirus
import QtQuick
import Quickshell
import Quickshell.Io
import "components"
import "services"
import "popups"
import "widgets"
import "."

ShellRoot {
    id: root

    AudioWaveService {
        id: waveService
    }

    LyricsService {
        id: lyricsSvc
    }

    EventsService {
        id: eventsSvc
    }

    WallpaperService {
        id: wallpaperSvc
    }

    MusicPopup {
        id: musicPopup
        lyricsService: lyricsSvc
    }

    CalendarPopup {
        id: calendarPopup
        eventsService: eventsSvc
    }

    GamesPomodoroPopup {
        id: gamesPopup
    }

    VolumeMixerPopup {
        id: volumePopup
    }

    WallpaperSelector {
        id: wallpaperSelector
        wallpaperService: wallpaperSvc
    }

    NotificationPopup {
        id: notificationPopup
    }

    function closeAllPopupsExcept(target) {
        if (target !== musicPopup) musicPopup.opened = false;
        if (target !== calendarPopup) calendarPopup.opened = false;
        if (target !== gamesPopup) gamesPopup.opened = false;
        if (target !== volumePopup) volumePopup.opened = false;
    }

    Variants {
        model: Quickshell.screens

        delegate: WallpaperLayer {
            required property var modelData
            wallpaperService: wallpaperSvc
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: BottomWaveWidget {
            audioWaveService: waveService
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: DesktopLyricsWidget {
            lyricsService: lyricsSvc
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: TopBar {
            audioWaveService: waveService
            lyricsService: lyricsSvc
            onToggleMusicPopup: (screenObj, moduleX) => {
                var willOpen = !(musicPopup.opened && musicPopup.targetScreen === screenObj);
                root.closeAllPopupsExcept(musicPopup);
                musicPopup.targetScreen = screenObj;
                musicPopup.targetX = Math.round(moduleX);
                musicPopup.opened = willOpen;
            }

            onToggleCalendarPopup: screenObj => {
                var willOpen = !(calendarPopup.opened && calendarPopup.targetScreen === screenObj);
                root.closeAllPopupsExcept(calendarPopup);
                calendarPopup.targetScreen = screenObj;
                calendarPopup.opened = willOpen;
            }

            onToggleGamesPopup: screenObj => {
                var willOpen = !(gamesPopup.opened && gamesPopup.targetScreen === screenObj);
                root.closeAllPopupsExcept(gamesPopup);
                gamesPopup.targetScreen = screenObj;
                gamesPopup.opened = willOpen;
            }

            onToggleVolumePopup: screenObj => {
                var willOpen = !(volumePopup.opened && volumePopup.targetScreen === screenObj);
                root.closeAllPopupsExcept(volumePopup);
                volumePopup.targetScreen = screenObj;
                volumePopup.opened = willOpen;
            }
        }
    }

    IpcHandler {
        target: "wallpaper"

        function toggle() {
            wallpaperSelector.opened = !wallpaperSelector.opened;
        }
        function open() {
            wallpaperSelector.opened = true;
        }
        function close() {
            wallpaperSelector.opened = false;
        }
        function nextRandom() {
            root.changeRandomWallpaper();
        }
        function reloadTheme() {
            Theme.reload();
        }
    }

    Timer {
        id: wallpaperLoopTimer
        interval: 3600000
        running: true
        repeat: true
        triggeredOnStart: false

        onTriggered: {
            root.changeRandomWallpaper();
        }
    }

    function changeRandomWallpaper() {
        wallpaperSvc.changeRandomWallpaper();
    }
}
