import QtQuick
import Quickshell
import qs.config
import qs.modules.bar.content

PanelWindow {
    id: bar

    anchors {
        top: true;
        left: true;
        right: true;
    }

    implicitHeight: Theme.barHeight
    color: "transparent"

    Item {
        id: container
        anchors.fill: parent

        Rectangle {
            id: pill
            anchors {
                horizontalCenter: parent.horizontalCenter;
                top: parent.top;
                topMargin: -Theme.barRadius;
            }
            color: Theme.bg
            radius: Theme.barRadius
            width: stage.contentWidth + Theme.pillPadding * 2
            height: Theme.barHeight + Theme.barRadius

            // The pill morphs to fit whatever it currently shows
            Behavior on width { NumberAnimation { duration: Theme.pillWidthMs; easing.type: Easing.OutCubic } }

            CenterStage {
                id: stage
                width: parent.width
                height: Theme.barHeight
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; }
            }
        }

        Corner {
            color: Theme.bg
            radius: Theme.barRadius
            anchors { right: pill.left; top: parent.top; }
        }

        Corner {
            flip: true
            color: Theme.bg
            radius: Theme.barRadius
            anchors { left: pill.right; top: parent.top; }
        }

        MediaPill {
            anchors {
                right: pill.left;
                rightMargin: Theme.barRadius + Theme.mediaGap;
                verticalCenter: parent.verticalCenter;
            }
        }
    }
}
