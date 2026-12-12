import Quickshell.Io

// Shape and default values of settings.json.
JsonAdapter {
    property JsonObject general: JsonObject {
        property string terminal: "ghostty"
        property string searchUrl: "https://google.com/search?q="
    }

    property JsonObject appearance: JsonObject {
        property string font: "SF Compact Display"
        property string iconFont: "JetBrainsMono NFP"
        property int fontSize: 14
        property real launcherOpacity: 0.43
        property real settingsOpacity: 0.8
        property bool animations: true
        property string avatar: ""            // image path; empty uses ~/.face, then an initial
    }

    property JsonObject bar: JsonObject {
        property string style: "notch"        // "notch" or "pill"
        property int width: 0                 // compact bar width; 0 fits the content
        property int panelWidth: 560          // control center and notifications
        property bool controlCenter: true     // open the control center on hover
        property string surface: "solid"      // "solid", "glass" or "blur"
        property string color: "#121212"
        property real surfaceOpacity: 0.45   // background alpha for glass / blur
        property string timeFormat: "hh:mm"
        property string dateFormat: "ddd d"
        property bool showMedia: true
        property bool showOsd: true
        property bool showWorkspaces: true
        property bool showLayout: true
        property bool showClipboard: true
        property bool showNotifications: true
        property int holdMs: 1500
        property int mediaTimeout: 3000
        property int seekStep: 5
        property real glowStrength: 1.0
    }

    property JsonObject launcher: JsonObject {
        property int width: 600               // also used by the clipboard panel
        property int maxApps: 5
        property int topMargin: 280
        property bool webSearch: true
        property bool terminalCommand: true
    }

    property JsonObject notifications: JsonObject {
        property bool doNotDisturb: false
        property int timeout: 5000            // used when the app doesn't set one
    }

    property JsonObject lock: JsonObject {
        property int idleMinutes: 0           // 0 disables auto-lock
        property int sleepMinutes: 1          // suspend after this long idle while locked; 0 disables
        property bool blur: true              // blurred screenshot behind the lock screen
        property string pamService: "login"   // file in /etc/pam.d
    }

    // Shell commands run by the power menu (via sh -c). An empty lock command
    // uses the built-in lock screen.
    property JsonObject power: JsonObject {
        property string lock: ""
        property string suspend: "systemctl suspend"
        property string logout: "niri msg action quit --skip-confirmation"
        property string reboot: "systemctl reboot"
        property string shutdown: "systemctl poweroff"
    }
}
