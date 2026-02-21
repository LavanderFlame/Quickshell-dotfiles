import QtQuick
import Quickshell

Scope {
    id: scope
    required property ShellScreen modelData
    
    property real cornerRadius: 20
    
    PanelWindow {
        id: thing
        width: 400
        height: 400
        color: "transparent"  // Make window transparent
        
        Rectangle {
            anchors.fill: parent
            color: "red"
            
            // Only round bottom corners
            radius: 30
            
            // Mask the top corners to be square
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: cornerRadius
                color: parent.color
            }
        }
    }
}