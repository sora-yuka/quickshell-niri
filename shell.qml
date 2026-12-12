import QtQuick
import Quickshell
import qs.modules.bar
import qs.modules.clipboard
import qs.modules.launcher
import qs.modules.lock
import qs.modules.settings
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Lock {}

    LazyLoader {
        active: Panels.launcherOpen
        Launcher {}
    }

    LazyLoader {
        active: Panels.clipboardOpen
        ClipboardPanel {}
    }

    LazyLoader {
        active: Panels.settingsOpen
        Settings {}
    }
}
