import QtQuick
import QtQuick.Layouts
import qs.config

// A titled group of settings: a small uppercase heading, then rows.
// Hidden while none of its rows match the sidebar search.
ColumnLayout {
    id: root

    property string title
    property string glyph
    default property alias rows: body.data

    Layout.fillWidth: true
    spacing: 2
    // Checked against the rows' text directly; their own `visible` can't be
    // used since it is false whenever this section is hidden.
    readonly property bool matched: SettingsSearch.matches(title)
        || Array.from(body.children).some(r => r.label !== undefined && SettingsSearch.matches(r.label, r.description))
    visible: matched

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: 2
        spacing: 8

        Text {
            visible: root.glyph !== ""
            text: root.glyph
            color: Theme.textFaint
            font { family: Theme.iconFont; pixelSize: Theme.smallFontSize; }
        }

        Text {
            Layout.fillWidth: true
            text: root.title.toUpperCase()
            color: Theme.textDim
            font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 700; letterSpacing: 1.5; }
        }
    }

    ColumnLayout {
        id: body
        Layout.fillWidth: true
        spacing: 0
    }
}
