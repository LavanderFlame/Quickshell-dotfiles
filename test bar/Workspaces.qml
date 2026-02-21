import QtQuick
import Quickshell
import Quickshell.Hyprland

Rectangle {
    implicitWidth: workspaceRow.width + 24
    implicitHeight: 42
    radius: 12
    color: "#1a1a1a"
    
    Row {
        id: workspaceRow
        anchors.centerIn: parent
        spacing: 6
        
        Repeater {
            model: 9
            
            Rectangle {
                property bool isActive: Hyprland.focusedMonitor.activeWorkspace.id === index + 1
                
                width: isActive ? 40 : 20
                height: 24
                color: {
                    if (isActive) return "#5f5247e9"
                    if (mouseArea.containsMouse) return "#777"  // ← Hover color
                    return "#555"  // Default
                }
                opacity: isActive ? 1.0 : 0.7
                radius: isActive ? 12 : 8
                
                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true  // ← Enable hover
                    cursorShape: Qt.PointingHandCursor
                    
                    onClicked: {
                        Hyprland.dispatch("workspace " + (index + 1))
                    }
                }
                
                Behavior on width {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.OutCubic
                    }
                }
                
                Behavior on color {
                    ColorAnimation { duration: 100 }  // ← Smooth color transition
                }
                
                Text {
                    anchors.centerIn: parent
                    text: index + 1
                    color: PywalColors.foreground
                }
            }
        }
    }
}