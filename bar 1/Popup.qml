import Quickshell
import QtQuick

PanelWindow {
    id: trayMenu
    visible: false

    width: 220
    color: "transparent"   // important for rounded corners

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: PywalColors.background
        border.color: PywalColors.accent
        border.width: 1

    }
}
