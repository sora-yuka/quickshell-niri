pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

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
    readonly property color background:     ink
    readonly property color cardBackground: "#6d121212"

    // Text
    readonly property color text:    snow
    readonly property color textDim: snowDim

    // Subtle overlays: borders, hover/selection highlights, chips
    readonly property color border:    snowFaint
    readonly property color highlight: snowFaint
    readonly property color badge:     snowFaint

    // =========================================================================
    // 3. TYPOGRAPHY
    // =========================================================================

    readonly property string font:     "SF Compact Display"
    readonly property string iconFont: "JetBrainsMono NFP"

    readonly property int fontSize:       14
    readonly property int searchFontSize: 16
    readonly property int resultFontSize: searchFontSize
    readonly property int badgeFontSize:  13

    // =========================================================================
    // 4. MOTION (shared durations, in ms)
    // =========================================================================

    readonly property int fadeMs:   150    // opacity cross-fades
    readonly property int resizeMs: 250    // notch width changes
    readonly property int rollMs:   220    // rolling text
    readonly property int holdMs:   1500   // how long an indicator replaces the clock

    // =========================================================================
    // 5. BAR
    // =========================================================================

    readonly property int barHeight:  36
    readonly property int barRadius:  16
    readonly property int barPadding: 30
    readonly property int barSpacing: 10

    // =========================================================================
    // 6. LAUNCHER
    // =========================================================================

    readonly property int searchWidth:  600
    readonly property int searchRadius: 12
    readonly property int cardPadding:  4
    readonly property int topMargin:    280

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
    readonly property int mediaTimeout: 3000
    readonly property int mediaExtra:   (mediaSize + mediaGap) * 2

    // Expanded card shown when hovering the notch
    readonly property int mediaCardWidth: 480
    readonly property int mediaCardHeight: 200
    readonly property int mediaCardInset:  10
    readonly property int mediaCardRadius: 8
    readonly property int mediaCardPad: 20
    readonly property int mediaCardArt: 80
    readonly property int mediaCardTrack: 5
    readonly property int mediaSeekStep: 5
    readonly property int mediaCloseMs: 200

    readonly property int mediaNotchWidth: mediaCardWidth + mediaCardInset * 2
    readonly property int mediaNotchHeight: barHeight + mediaCardHeight + mediaCardInset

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

    readonly property int wsLeadMs:  110       // leading edge of the moving dot
    readonly property int wsTrailMs: 260       // trailing edge (stretch effect)

    readonly property int  wsGlowBlur:     16
    readonly property real wsGlowStrength: 1.0
}
