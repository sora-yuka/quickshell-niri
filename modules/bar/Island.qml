import QtQuick
import qs.components
import qs.config
import qs.modules.bar.media
import qs.modules.bar.widgets
import qs.modules.power
import qs.services

// The notch at the top of the screen. Shows the clock by default, briefly
// swaps to an indicator on volume / workspace / layout / clipboard changes,
// expands into a notification card when one arrives, into the control center
// on hover, and into the power menu or notification history when opened.
Item {
    id: root

    // What the notch currently shows: "clock" (default), "osd", "workspace",
    // "layout", "clipboard" or "notification". Indicators are transient and
    // fall back after hideTimer; notifications stay until they time out.
    property string view: "clock"
    readonly property bool idle: view === "clock"
    readonly property bool mediaShown: Config.bar.showMedia && Media.shown
    property alias notch: notch
    property alias leftCorner: leftCorner
    property alias rightCorner: rightCorner

    // Whether this screen hosts in-bar panels (power menu, notification history)
    property bool focusedScreen: true
    readonly property string panel: !focusedScreen ? ""
        : Panels.powerOpen ? "power"
        : Panels.notificationsOpen ? "notifications" : ""
    readonly property bool panelOpen: panel !== ""

    property bool hovered: false
    // Set once the pointer has rested on the idle notch (see openTimer), so
    // brushing past it, or a notification closing under the pointer, doesn't
    // open the control center. Cleared when the pointer leaves.
    property bool cardRequested: false
    // Control center on hover; with it disabled, just the media card
    readonly property bool cardOpen: cardRequested && idle && !panelOpen
        && (Config.bar.controlCenter || (Config.bar.showMedia && Media.available))

    readonly property var notification: Config.bar.showNotifications ? Notifications.current : null
    readonly property bool notifOpen: view === "notification" && notification !== null && !panelOpen
    readonly property bool expanded: cardOpen || notifOpen || panelOpen

    implicitWidth: Math.max(Theme.osdWidth, Theme.panelWidth, Theme.barWidth) + Theme.barRadius * 2
    implicitHeight: Theme.barHeight + Theme.ccMaxHeight + Theme.mediaCardInset + Theme.barOffset

    // Pill: fully rounded while compact, card radius once expanded
    property real cornerRadius: Theme.barPill && !expanded ? Theme.barHeight / 2 : Theme.barRadius
    Behavior on cornerRadius { NumberAnimation { duration: Theme.resizeMs; easing.type: Easing.OutCubic } }

    function flash(name) {
        view = name
        hideTimer.restart()
    }

    // Where to go when nothing transient is showing
    function settle() {
        view = notification ? "notification" : "clock"
    }

    onNotificationChanged: {
        // The open control center already lists it, so skip the popup
        // (deferred: changing the queue from inside its own change handler loops)
        if (cardOpen && Config.bar.controlCenter && notification) {
            Qt.callLater(Notifications.next)
            return
        }
        if (view === "clock" || view === "notification") settle()
        if (notifOpen) notifTimer.restart()
    }

    // Give the opened panel keyboard focus
    onPanelChanged: {
        if (panel === "power") {
            powerMenu.currentIndex = 0
            powerMenu.forceActiveFocus()
        } else if (panel === "notifications") {
            center.forceActiveFocus()
        }
    }

    Connections {
        target: Audio
        // Not while the control center is open: its own slider shows the change
        function onChanged() { if (Config.bar.showOsd && !root.cardOpen) root.flash("osd") }
    }

    Connections {
        target: Niri
        function onWorkspaceSwitched(idx) { if (Config.bar.showWorkspaces) root.flash("workspace") }
        function onLayoutSwitched(code)   { if (Config.bar.showLayout) root.flash("layout") }
    }

    Connections {
        target: Clipboard
        function onCopied() { if (Config.bar.showClipboard) root.flash("clipboard") }
    }

    Timer {
        id: hideTimer
        interval: Theme.holdMs
        onTriggered: root.settle()
    }

    // Auto-dismiss the visible notification; paused while hovered, never for
    // critical ones.
    Timer {
        id: notifTimer
        interval: (root.notification?.expireTimeout ?? 0) > 0
            ? root.notification.expireTimeout * 1000 : Theme.notifTimeout
        running: root.notifOpen && !root.hovered && !notifCard.critical
        onTriggered: Notifications.next()
    }

    Timer {
        id: openTimer
        interval: Theme.hoverOpenMs
        onTriggered: if (root.idle && hover.hovered) root.cardRequested = true
    }

    Timer {
        id: closeTimer
        interval: Theme.mediaCloseMs
        onTriggered: {
            root.hovered = false
            root.cardRequested = false
        }
    }

    Corner {
        id: leftCorner
        visible: !Theme.barPill
        color: Theme.barBackground
        anchors.right: notch.left
        anchors.top: parent.top
    }

    Rectangle {
        id: notch
        clip: true
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Theme.barOffset
        height: root.panel === "power" ? Theme.barHeight + powerMenu.implicitHeight
              : root.panel === "notifications" ? Theme.barHeight + center.implicitHeight + Theme.mediaCardInset
              : root.cardOpen ? Theme.barHeight + controlCenter.implicitHeight + Theme.mediaCardInset
              : root.notifOpen ? Theme.barHeight + notifCard.height + Theme.mediaCardInset
              : Theme.barHeight
        Behavior on height { NumberAnimation { duration: Theme.resizeMs; easing.type: Easing.OutCubic } }

        HoverHandler {
            id: hover

            // Qt re-runs hover tests every frame against the last known
            // pointer position, so the notch growing or shifting under a
            // still (or stale) pointer reports a hover nobody made. Only
            // count it once the pointer actually moves inside the notch.
            property point enteredAt

            onHoveredChanged: {
                if (hovered) {
                    closeTimer.stop();
                    root.hovered = true;
                    enteredAt = point.position;
                } else {
                    openTimer.stop();
                    closeTimer.restart();
                }
            }

            onPointChanged: {
                if (!hovered || !root.idle || root.cardRequested || openTimer.running) return;
                const p = point.position;
                if (Math.abs(p.x - enteredAt.x) + Math.abs(p.y - enteredAt.y) > 4) openTimer.restart();
            }
        }

        width: {
            if (root.panel === "power") return powerMenu.implicitWidth;
            if (root.panel === "notifications") return Theme.notifWidth + Theme.mediaCardInset * 2;
            if (root.cardOpen) return Theme.panelWidth;
            if (root.notifOpen) return Theme.notifWidth + Theme.mediaCardInset * 2;
            // Compact views fit their content, but never below the configured width
            let w;
            switch (root.view) {
            case "osd":       w = Theme.osdWidth; break
            case "workspace": w = workspaces.implicitWidth + Theme.barPadding * 2; break
            case "layout":    w = layout.implicitWidth + Theme.barPadding * 2; break
            case "clipboard": w = clipboard.implicitWidth + Theme.barPadding * 2; break
            default:          w = clock.implicitWidth + Theme.barPadding * 2 + (root.mediaShown ? Theme.mediaExtra : 0)
            }
            return Math.max(w, Theme.barWidth);
        }
        Behavior on width { NumberAnimation { duration: Theme.resizeMs; easing.type: Easing.OutCubic } }

        color: Theme.barBackground
        border { color: Theme.barBorder; width: Theme.barPill ? 1 : 0; }
        topLeftRadius: Theme.barPill ? root.cornerRadius : 0
        topRightRadius: Theme.barPill ? root.cornerRadius : 0
        bottomLeftRadius: root.cornerRadius
        bottomRightRadius: root.cornerRadius

        Item {
            id: barContent
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: Theme.barHeight

            Clock {
                id: clock
                anchors.centerIn: parent
                opacity: root.idle || root.notifOpen || root.panelOpen ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
            }

            Workspaces {
                id: workspaces
                anchors.centerIn: parent
                enabled: root.view === "workspace"
                opacity: enabled ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
            }

            KeyboardLayout {
                id: layout
                anchors.centerIn: parent
                enabled: root.view === "layout"
                opacity: enabled ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
            }

            ClipboardIndicator {
                id: clipboard
                anchors.centerIn: parent
                enabled: root.view === "clipboard"
                opacity: enabled ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
            }

            MediaPill {
                id: pill
                anchors {
                    left: parent.left
                    leftMargin: Theme.barPadding / 2
                    verticalCenter: parent.verticalCenter
                }
                opacity: root.mediaShown && root.idle ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.slowFadeMs } }
            }

            MediaWave {
                anchors {
                    right: parent.right
                    rightMargin: Theme.barPadding / 2
                    verticalCenter: parent.verticalCenter
                }
                color: pill.dominant
                opacity: root.mediaShown && root.idle ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.slowFadeMs } }
            }

            VolumeOsd {
                anchors.fill: parent
                anchors.leftMargin: Theme.barPadding
                anchors.rightMargin: Theme.barPadding
                opacity: root.view === "osd" ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
            }
        }

        ControlCenter {
            id: controlCenter
            anchors {
                top: parent.top
                topMargin: Theme.barHeight
                horizontalCenter: parent.horizontalCenter
            }
            width: Theme.panelWidth - Theme.mediaCardInset * 2
            showControls: Config.bar.controlCenter
            active: root.cardOpen
            accent: pill.dominant
            opacity: root.cardOpen ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.slowFadeMs } }
        }

        NotificationCard {
            id: notifCard
            anchors {
                top: parent.top
                topMargin: Theme.barHeight
                horizontalCenter: parent.horizontalCenter
            }
            width: Theme.notifWidth
            notification: root.notification
            opacity: root.notifOpen ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.slowFadeMs } }
        }

        PowerMenu {
            id: powerMenu
            anchors {
                top: parent.top
                topMargin: Theme.barHeight
                horizontalCenter: parent.horizontalCenter
            }
            width: implicitWidth
            height: implicitHeight
            enabled: root.panel === "power"
            opacity: enabled ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.slowFadeMs } }
        }

        NotificationCenter {
            id: center
            anchors {
                top: parent.top
                topMargin: Theme.barHeight
                horizontalCenter: parent.horizontalCenter
            }
            width: Theme.notifWidth
            height: implicitHeight
            enabled: root.panel === "notifications"
            opacity: enabled ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.slowFadeMs } }
        }
    }

    Corner {
        id: rightCorner
        visible: !Theme.barPill
        color: Theme.barBackground
        anchors.left: notch.right
        anchors.top: parent.top
        mirrored: true
    }
}
