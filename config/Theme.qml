pragma Singleton
import QtQuick
import Quickshell

// Design tokens. Values the user can change live in Config and are re-exported
// here, so components only ever depend on Theme.
Singleton {
    id: root

    function withAlpha(c, a) {
        const q = Qt.color(c)
        return Qt.rgba(q.r, q.g, q.b, a)
    }

    // =========================================================================
    // 1. PALETTE (raw colors, never used directly by components)
    // =========================================================================

    readonly property color ink:  "#121212"
    readonly property color snow: "#fafafa"

    // Snow at different strengths
    readonly property color snowStrong: "#b3fafafa"   // 70%
    readonly property color snowDim:    "#99fafafa"   // 60%
    readonly property color snowSoft:   "#66fafafa"   // 40%
    readonly property color snowFaint:  "#33fafafa"   // 20%
    readonly property color snowGhost:  "#1afafafa"   // 10%

    // =========================================================================
    // 2. SEMANTIC COLORS (what components actually use)
    // =========================================================================

    // Surfaces
    readonly property color background:         ink
    readonly property color launcherBackground: withAlpha(ink, Config.appearance.launcherOpacity)
    readonly property color settingsBackground: withAlpha(ink, Config.appearance.settingsOpacity)
    readonly property color surface:            snowGhost   // inputs, tracks, cards
    readonly property color scrim:              "#99121212" // darkens blurred artwork

    // Text
    readonly property color text:      snow
    readonly property color textDim:   snowDim
    readonly property color textFaint: snowSoft

    // Subtle overlays: borders, hover/selection highlights, chips
    readonly property color border:    snowFaint
    readonly property color highlight: snowFaint
    readonly property color badge:     snowFaint
    readonly property color accent:    snowStrong

    // =========================================================================
    // 3. TYPOGRAPHY
    // =========================================================================

    readonly property string font:     Config.appearance.font
    readonly property string iconFont: Config.appearance.iconFont

    readonly property int fontSize:       Config.appearance.fontSize
    readonly property int smallFontSize:  fontSize - 2
    readonly property int titleFontSize:  fontSize + 2
    readonly property int searchFontSize: fontSize + 2
    readonly property int resultFontSize: searchFontSize
    readonly property int badgeFontSize:  fontSize - 1

    // =========================================================================
    // 4. MOTION (shared durations, in ms)
    // =========================================================================

    // Multiplier applied to every duration; 0 disables animations
    readonly property real motion: Config.appearance.animations ? 1 : 0

    readonly property int fastMs:     80 * motion    // list highlight, meters
    readonly property int fadeMs:     150 * motion   // opacity cross-fades
    readonly property int slowFadeMs: 200 * motion   // media elements fading in/out
    readonly property int rollMs:     220 * motion   // rolling text
    readonly property int resizeMs:   250 * motion   // notch / card size changes
    readonly property int colorMs:    400 * motion   // accent color changes
    readonly property int holdMs:     Config.bar.holdMs  // how long an indicator replaces the clock

    // =========================================================================
    // 5. BAR
    // =========================================================================

    readonly property int barHeight:  36
    readonly property int barRadius:  16
    readonly property int barPadding: 30
    readonly property int barSpacing: 10

    // "notch" hangs from the screen edge; "pill" floats below it
    // Minimum width of the compact bar; 0 lets it fit its content
    readonly property int barWidth:   Config.bar.width
    // Width of the notch when it expands (control center, notifications)
    readonly property int panelWidth: Config.bar.panelWidth

    readonly property bool barPill:   Config.bar.style === "pill"
    readonly property int  barOffset: barPill ? 8 : 0

    // Background: "solid" is opaque, "glass" translucent, "blur" translucent
    // over a blurred backdrop
    readonly property string barSurface: Config.bar.surface
    readonly property bool   barBlur:    barSurface === "blur"
    readonly property color  barBackground: barSurface === "solid"
        ? withAlpha(Config.bar.color, 1) : withAlpha(Config.bar.color, Config.bar.surfaceOpacity)
    // Glass gets a hairline edge so it still reads as a shape
    readonly property color  barBorder: barSurface === "glass" ? snowFaint : "transparent"

    // =========================================================================
    // 6. LAUNCHER
    // =========================================================================

    readonly property int searchWidth:  Config.launcher.width
    readonly property int searchRadius: 12
    readonly property int cardPadding:  4
    readonly property int topMargin:    Config.launcher.topMargin

    readonly property int rowHeight:  44
    readonly property int rowPadding: 12
    readonly property int rowSpacing: 12
    readonly property int rowRadius:  searchRadius
    readonly property int iconSize:   28

    // =========================================================================
    // 7. OSD (volume)
    // =========================================================================

    readonly property int   osdWidth:      250
    readonly property color osdBackground: snowGhost
    readonly property color osdHighlight:  snowStrong

    // =========================================================================
    // 8. MEDIA PILL
    // =========================================================================

    readonly property int mediaSize:    28
    readonly property int mediaWave:    20
    readonly property int mediaGap:     10
    readonly property int mediaRadius:  6
    readonly property int mediaTimeout: Config.bar.mediaTimeout
    readonly property int mediaExtra:   (mediaSize + mediaGap) * 2

    // Media card at the top of the control center
    readonly property int mediaCardWidth: panelWidth - mediaCardInset * 2
    readonly property int mediaCardHeight: 200
    readonly property int mediaCardInset:  16   // gap between the notch edge and its expanded content
    readonly property int mediaCardRadius: 8
    readonly property int mediaCardPad: 20
    readonly property int mediaCardArt: 80
    readonly property int mediaCardTrack: 5
    readonly property int mediaSeekStep: Config.bar.seekStep
    readonly property int mediaCloseMs: 200
    readonly property int hoverOpenMs:  250   // rest on the notch this long to open it


    // =========================================================================
    // 9. WORKSPACE DOTS
    // =========================================================================

    readonly property color wsActive:   snow
    readonly property color wsGlow:     wsActive
    readonly property color wsOccupied: snowStrong
    readonly property color wsEmpty:    snowFaint

    readonly property int wsDotSize:   2       // active glowing dot
    readonly property int wsDotIdle:   4       // other workspaces
    readonly property int wsSlotWidth: 20      // distance between workspaces

    readonly property int wsLeadMs:  110 * motion  // leading edge of the moving dot
    readonly property int wsTrailMs: 260 * motion  // trailing edge (stretch effect)

    readonly property int  wsGlowBlur:     16
    readonly property real wsGlowStrength: Config.bar.glowStrength

    // =========================================================================
    // 10. SETTINGS WINDOW
    // =========================================================================

    readonly property int settingsWidth:   920
    readonly property int settingsHeight:  620
    readonly property int settingsRadius:  18
    readonly property int settingsNav:     210   // sidebar width
    readonly property int settingsPadding: 24
    readonly property int settingsGap:     28    // between sections
    readonly property int avatarSize:      72
    readonly property color settingsSidebar: withAlpha(ink, 0.35)
    readonly property color divider:         snowGhost
    readonly property int controlHeight:   34
    readonly property int controlRadius:   8
    readonly property int switchWidth:     36
    readonly property int switchHeight:    20

    // =========================================================================
    // 11. POWER MENU (shown inside the notch)
    // =========================================================================

    readonly property int powerButton:  56
    readonly property int powerRadius:  14
    readonly property int powerSpacing: 20
    readonly property int powerPadding: 28
    readonly property int powerGlyph:   20

    // =========================================================================
    // 12. NOTIFICATIONS (shown inside the notch)
    // =========================================================================

    // Wide and short: icon on the left, text beside it
    readonly property int notifWidth:     panelWidth - mediaCardInset * 2
    readonly property int notifPadding:   14
    readonly property int notifIcon:      32
    readonly property int notifMaxHeight: 124
    readonly property int notifTimeout:   Config.notifications.timeout
    readonly property int notifCenterHeight: 460   // tallest the history panel grows

    // =========================================================================
    // 13. CONTROL CENTER (shown inside the notch on hover)
    // =========================================================================

    readonly property int   ccSpacing:    8
    readonly property int   ccTileHeight: 58
    readonly property int   ccTileRadius: 12
    readonly property int   ccSliderRow:  30
    readonly property color ccTileOn:     snowFaint
    readonly property int   ccNotifHeight: 280   // tallest the notification list grows
    // Tallest it gets: media card, tiles, two sliders and notifications
    readonly property int   ccMaxHeight:  mediaCardHeight + ccTileHeight + ccSliderRow * 2 + ccNotifHeight + ccSpacing * 6

    // =========================================================================
    // 14. CLIPBOARD
    // =========================================================================

    readonly property int clipPreviewWidth: 260   // max width of the bar indicator text
    readonly property int clipVisibleRows:  8     // history panel rows before scrolling

    // =========================================================================
    // 15. LOCK SCREEN
    // =========================================================================

    readonly property int lockClockSize: 96
    readonly property int lockFieldWidth: 300
    readonly property int lockBlur:      64
}
