import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.modules.settings.controls
import qs.modules.settings.pages
import qs.services

// Sidebar (title, search, pages, config path + reset) on the left, the
// current page as one scrolling column of sections on the right. Typing in
// the search shows matching settings from every page at once.
//   /    focus the search        Tab / Shift+Tab   switch pages
//   Esc  clear the search, then close
Overlay {
    id: settings

    namespace: "settings"
    cardWidth: Theme.settingsWidth
    cardHeight: Theme.settingsHeight
    radius: Theme.settingsRadius
    color: Theme.settingsBackground
    bordered: true

    onCloseRequested: Panels.close()

    readonly property var pages: [
        { label: "General",       glyph: "", page: generalPage },
        { label: "Appearance",    glyph: "", page: appearancePage },
        { label: "Bar",           glyph: "", page: barPage },
        { label: "Launcher",      glyph: "", page: launcherPage },
        { label: "Notifications", glyph: "", page: notificationsPage },
        { label: "Power",         glyph: "", page: powerPage }
    ]
    property int currentPage: 0
    readonly property bool searching: SettingsSearch.query.trim() !== ""

    function switchPage(step) {
        search.text = ""
        currentPage = (currentPage + step + pages.length) % pages.length
    }

    Component.onDestruction: SettingsSearch.query = ""

    Component { id: generalPage;       GeneralPage {} }
    Component { id: appearancePage;    AppearancePage {} }
    Component { id: barPage;           BarPage {} }
    Component { id: launcherPage;      LauncherPage {} }
    Component { id: notificationsPage; NotificationsPage {} }
    Component { id: powerPage;         PowerPage {} }

    FocusScope {
        id: scope
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()

        Keys.onEscapePressed: settings.closeRequested()
        Keys.onTabPressed: settings.switchPage(1)
        Keys.onBacktabPressed: settings.switchPage(-1)
        Keys.onPressed: event => {
            if (event.text === "/") {
                search.focusInput()
                event.accepted = true
            }
        }

        // Clicking empty space commits and unfocuses any text field
        MouseArea {
            anchors.fill: parent
            onClicked: scope.forceActiveFocus()
        }

        // ---- sidebar ------------------------------------------------------
        Rectangle {
            id: sidebar
            anchors { top: parent.top; bottom: parent.bottom; left: parent.left; }
            width: Theme.settingsNav
            color: Theme.settingsSidebar
            topLeftRadius: Theme.settingsRadius
            bottomLeftRadius: Theme.settingsRadius

            ColumnLayout {
                anchors { fill: parent; margins: 14; topMargin: Theme.settingsPadding; }
                spacing: 4

                Text {
                    Layout.leftMargin: 8
                    text: "Settings"
                    color: Theme.text
                    font { family: Theme.font; pixelSize: Theme.titleFontSize + 8; weight: 700; }
                }

                Text {
                    Layout.leftMargin: 8
                    Layout.bottomMargin: 14
                    text: "QUICKSHELL"
                    color: Theme.textFaint
                    font { family: Theme.font; pixelSize: Theme.smallFontSize - 1; weight: 600; letterSpacing: 2.5; }
                }

                SearchBox {
                    id: search
                    Layout.fillWidth: true
                    Layout.bottomMargin: 10
                    onTextChanged: SettingsSearch.query = text
                    onCancelled: {
                        if (text !== "") text = ""
                        else settings.closeRequested()
                    }
                }

                Repeater {
                    model: settings.pages

                    NavItem {
                        required property var modelData
                        required property int index
                        label: modelData.label
                        glyph: modelData.glyph
                        current: !settings.searching && settings.currentPage === index
                        onClicked: {
                            search.text = ""
                            settings.currentPage = index
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 10
                    implicitHeight: 1
                    color: Theme.divider
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: Config.path.replace(Quickshell.env("HOME"), "~")
                        wrapMode: Text.WrapAnywhere
                        maximumLineCount: 3
                        color: Theme.textFaint
                        font { family: Theme.font; pixelSize: Theme.smallFontSize - 1; }
                    }

                    ResetButton { Layout.alignment: Qt.AlignBottom }
                }
            }
        }

        // ---- close --------------------------------------------------------
        Rectangle {
            z: 1
            anchors { top: parent.top; right: parent.right; margins: 14; }
            width: 30
            height: 30
            radius: width / 2
            color: closeMouse.containsMouse ? Theme.highlight : "transparent"

            Text {
                anchors.centerIn: parent
                text: ""
                color: Theme.textDim
                font { family: Theme.iconFont; pixelSize: Theme.smallFontSize; }
            }

            MouseArea {
                id: closeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: settings.closeRequested()
            }
        }

        // ---- page ---------------------------------------------------------
        Flickable {
            id: flick
            anchors {
                top: parent.top; bottom: parent.bottom;
                left: sidebar.right; leftMargin: Theme.settingsPadding + 8;
                right: parent.right; rightMargin: Theme.settingsPadding + 20;
            }
            clip: true
            contentWidth: width
            contentHeight: content.implicitHeight + Theme.settingsPadding * 2
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: content
                y: Theme.settingsPadding
                width: flick.width
                spacing: Theme.settingsGap

                Loader {
                    Layout.fillWidth: true
                    active: !settings.searching
                    visible: active
                    sourceComponent: settings.pages[settings.currentPage].page
                    onLoaded: flick.contentY = 0
                }

                // While searching, every page is shown; non-matching rows hide
                ColumnLayout {
                    id: results
                    Layout.fillWidth: true
                    visible: settings.searching
                    spacing: Theme.settingsGap

                    Repeater {
                        model: settings.searching ? settings.pages : []

                        Loader {
                            required property var modelData
                            Layout.fillWidth: true
                            visible: (item?.implicitHeight ?? 0) > 0
                            sourceComponent: modelData.page
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 80
                    visible: settings.searching && results.implicitHeight < 1
                    text: "No settings match “" + SettingsSearch.query.trim() + "”"
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.textFaint
                    font { family: Theme.font; pixelSize: Theme.fontSize; }
                }
            }
        }

        // Thin scroll indicator
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: flick.visibleArea.yPosition * flick.height + 12
            width: 3
            height: flick.visibleArea.heightRatio * flick.height - 24
            radius: width / 2
            color: Theme.border
            visible: flick.contentHeight > flick.height
        }
    }

    // Two-step reset: the first click arms it, the second restores defaults.
    component ResetButton: Rectangle {
        id: reset

        property bool armed: false

        implicitWidth: armed ? confirm.implicitWidth + 40 : 30
        implicitHeight: 30
        radius: Theme.controlRadius
        color: armed ? Theme.highlight : resetMouse.containsMouse ? Theme.surface : "transparent"
        border { color: Theme.border; width: 1; }
        Behavior on implicitWidth { NumberAnimation { duration: Theme.fadeMs; easing.type: Easing.OutCubic } }

        Row {
            anchors.centerIn: parent
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: reset.armed ? Theme.text : Theme.textDim
                font { family: Theme.iconFont; pixelSize: Theme.smallFontSize; }
            }

            Text {
                id: confirm
                anchors.verticalCenter: parent.verticalCenter
                visible: reset.armed
                text: "Reset all?"
                color: Theme.text
                font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 500; }
            }
        }

        Timer {
            running: reset.armed
            interval: 3000
            onTriggered: reset.armed = false
        }

        MouseArea {
            id: resetMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (reset.armed) Config.reset()
                reset.armed = !reset.armed
            }
        }
    }
}
