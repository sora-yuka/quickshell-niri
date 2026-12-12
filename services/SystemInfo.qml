pragma Singleton
import QtQuick
import Quickshell

// Current user, for the avatar and lock screen.
Singleton {
    readonly property string user: Quickshell.env("USER") ?? ""
    readonly property string home: Quickshell.env("HOME") ?? ""
}
