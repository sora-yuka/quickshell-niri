pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var levels: [0, 0, 0, 0, 0, 0]

    Process {
        running: Media.playing
        command: ["cava", "-p", Quickshell.shellPath("config/cava.conf")]

        stdout: SplitParser {
            onRead: data => {
                const v = data.split(";")
                    .filter(s => s.length > 0)
                    .map(s => Math.min(Number(s) / 100, 1));
                if (v.length > 0)
                    root.levels = v;
            }
        }

        onRunningChanged: {
            if (!running)
                root.levels = [0, 0, 0, 0, 0, 0];
        }
    }
}
