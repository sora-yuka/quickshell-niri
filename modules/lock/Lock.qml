import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.config
import qs.services

// Session lock (ext-session-lock). Session.locked drives it; only a successful
// PAM conversation unlocks. If the shell crashes the compositor stays locked.
Scope {
    id: root

    property string message: ""
    property bool busy: false
    property string pending: ""
    signal failed()

    function submit(password) {
        if (password === "") return
        message = ""
        if (pam.active && pam.responseRequired) {
            pam.respond(password)
            return
        }
        if (busy) return
        busy = true
        pending = password
        pam.start()
    }

    PamContext {
        id: pam
        config: Config.lock.pamService

        onResponseRequiredChanged: {
            if (!responseRequired) return
            if (root.pending !== "") {
                respond(root.pending)
                root.pending = ""
            } else {
                // Extra prompt (e.g. a second factor): show it and wait
                root.message = message
            }
        }

        onCompleted: result => {
            root.busy = false
            root.pending = ""
            if (result === PamResult.Success) {
                root.message = ""
                // Release the lock before the loader destroys it; destroying a
                // still-locked WlSessionLock leaves the compositor locked
                loader.item.locked = false
                Session.unlock()
            } else {
                root.message = result === PamResult.MaxTries ? "Too many attempts" : "Incorrect password"
                root.failed()
            }
        }

        onError: error => {
            root.busy = false
            root.pending = ""
            root.message = "Authentication error"
            root.failed()
        }
    }

    // A fresh lock object per lock, so locking again after an unlock always
    // brings the surfaces back
    LazyLoader {
        id: loader
        active: Session.locked
        onActiveChanged: if (active) root.message = ""

        WlSessionLock {
            locked: true

            WlSessionLockSurface {
                id: surface
                color: Theme.background

                LockContent {
                    anchors.fill: parent
                    screen: surface.screen
                    // Not `lock: lock`: inside LockContent that name is its own (unset)
                    // lock property, not this Scope
                    lock: root
                }
            }
        }
    }
}
