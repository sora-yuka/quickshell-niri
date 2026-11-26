pragma Singleton
import QtQuick
import Quickshell


Singleton {
    id: root

    // =========================================================================
    // 1. PALETTE  (two base colors, everything else is derived from them)
    // =========================================================================

    readonly property color ink:  "#121212"   // dark items / surfaces
    readonly property color snow: "#fafafa"   // light items / accents

    // Light at different strengths (used for dim text, borders, tracks...)
    readonly property color snowStrong: "#b3fafafa"   // 70%
    readonly property color snowDim:    "#99fafafa"   // 60%
    readonly property color snowSoft:   "#66fafafa"   // 40%
    readonly property color snowFaint:  "#33fafafa"   // 20%
    readonly property color snowGhost:  "#1afafafa"   // 10%

    // =========================================================================
    // 2. SURFACES AND TEXT
    // =========================================================================

    readonly property color bg:        ink
    readonly property color cardColor: "#6d121212"    // ink at ~43% alpha

    readonly property color text:      snow
    readonly property color textDim:   snowDim

    // Interactive states (launcher)
    readonly property color searchBorderColor: snowFaint
    readonly property color highlight:         snowFaint
    readonly property color badge:             snowFaint
    readonly property color selection:         snowSoft

    // =========================================================================
    // 3. CENTER PILL  (clock <-> workspaces <-> language swap)
    // =========================================================================

    readonly property int swapHoldMs:   1000    // how long an indicator replaces the clock
    readonly property int swapMs:       240    // cross-fade between clock / workspaces / language
    readonly property int pillWidthMs:  300    // pill resizing animation
    readonly property int pillPadding:  34     // horizontal padding inside the pill
    readonly property int rollMs:       260    // rolling text animation (clock, language, title)
    readonly property int rollOffset:   10     // px the text travels while rolling

    // Workspace indicator (glowing dots)
    readonly property color wsActive:   snow
    readonly property color wsGlow:     snow
    readonly property color wsOccupied: snowStrong
    readonly property color wsEmpty:    "#40fafafa"

    readonly property int wsDotSize:   3       // active glowing dot
    readonly property int wsDotIdle:   4       // other workspaces
    readonly property int wsSlotWidth: 20      // distance between workspaces
    readonly property int wsLeadMs:    110     // leading edge of the moving dot
    readonly property int wsTrailMs:   260     // trailing edge (stretch effect)

    readonly property int  wsGlowBlur:     16
    readonly property real wsGlowStrength: 1.0

    // =========================================================================
    // 4. MEDIA PILL  (album art + title + sound wave)
    // =========================================================================

    readonly property int mediaHeight:   36
    readonly property int mediaGap:      -10    // space between media pill and center pill
    readonly property int mediaTitleMax: 70

    readonly property color waveColor:     snow
    readonly property int   waveBarWidth:  2
    readonly property int   waveBarGap:    3
    readonly property int   waveMaxHeight: 12
    readonly property int   mediaFadeMs:   250

    // =========================================================================
    // 5. VOLUME / BRIGHTNESS OSD
    // =========================================================================

    readonly property int osdHeight:       1
    readonly property int osdCapsuleWidth: 230
    readonly property int osdTrackHeight:  6
    readonly property int osdBottomMargin: 90
    readonly property int osdHoldMs:       1500
    readonly property int osdFadeMs:       220

    // =========================================================================
    // 6. TYPOGRAPHY
    // =========================================================================

    readonly property string fontFamily: "SF Pro Display"

    readonly property int fontSize:       14
    readonly property int searchFontSize: 15
    readonly property int resultFontSize: 15
    readonly property int badgeFontSize:  13

    // =========================================================================
    // 7. LAYOUT, SIZING AND SPACING
    // =========================================================================

    // Bar
    readonly property int barHeight: 36
    readonly property int barRadius: 16

    // Launcher container and placement
    readonly property int searchWidth:  600
    readonly property int searchRadius: 8
    readonly property int cardPadding:  4
    readonly property int topMargin:    200

    // Launcher rows and icons
    readonly property int rowHeight:  48
    readonly property int rowRadius:  6
    readonly property int rowPadding: 8
    readonly property int rowSpacing: 14
    readonly property int iconSize:   32
}
