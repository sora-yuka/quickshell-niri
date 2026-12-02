pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.config

Singleton {
    id: root

    property MprisPlayer active: null
    readonly property bool playing: active?.isPlaying ?? false
    readonly property string artUrl: active?.trackArtUrl ?? ""
    readonly property bool available: active !== null && (playing || (active.trackTitle ?? "") !== "")

    property bool shown: false

    function refresh() {
        const list = Mpris.players.values;
        const playingOne = list.find(p => p.isPlaying);
        if (playingOne)
            active = playingOne;
        else if (!list.includes(active))
            active = list[0] ?? null;
    }

    onActiveChanged: {
        if (!active) {
            hideTimer.stop();
            shown = false;
        } else if (playing) {
            shown = true;
        }
    }

    onPlayingChanged: {
        if (playing) {
            hideTimer.stop();
            shown = true;
        } else if (shown) {
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: Theme.mediaTimeout
        onTriggered: root.shown = false
    }

    Connections {
        target: Mpris.players
        function onValuesChanged() { root.refresh() }
    }

    Instantiator {
        model: Mpris.players
        delegate: Connections {
            required property MprisPlayer modelData
            target: modelData
            function onIsPlayingChanged() { root.refresh() }
        }
    }

    Component.onCompleted: refresh()
}
