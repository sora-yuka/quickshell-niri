import QtQuick
import QtQuick.Layouts
import qs.config

// One column of sections: anything in the default property first, then
// `leftCards`, then `rightCards`. (The two lists are kept so pages can group
// related sections; they no longer sit side by side.)
ColumnLayout {
    id: root

    default property alias header: top.data
    property alias leftCards: leftCol.data
    property alias rightCards: rightCol.data

    spacing: Theme.settingsGap

    ColumnLayout {
        id: top
        Layout.fillWidth: true
        visible: SettingsSearch.query === "" && children.length > 0
        spacing: Theme.settingsGap
    }

    // Collapse when searching hides every section, so no gap is left behind
    ColumnLayout {
        id: leftCol
        Layout.fillWidth: true
        visible: Array.from(children).some(c => c.matched !== false)
        spacing: Theme.settingsGap
    }

    ColumnLayout {
        id: rightCol
        Layout.fillWidth: true
        visible: Array.from(children).some(c => c.matched !== false)
        spacing: Theme.settingsGap
    }
}
