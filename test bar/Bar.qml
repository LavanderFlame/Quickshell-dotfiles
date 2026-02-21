import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    // Bar at bottom layer
    PanelWindow {
        id: barWindow
        property bool popupVisible: false
        
        WlrLayershell.layer: WlrLayer.Bottom
        
        anchors {
            top: true
            left: true
            right: true
        }
        
        implicitHeight: 42
        color: "#1a1a1a"
        
        Item {
            anchors.fill: parent
            anchors.margins: 6
            
            // Left side - Toggle button
            Rectangle {
                id: toggleButton
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 150
                height: 30
                color: mouseArea.containsMouse ? "#555" : "#333"
                radius: 6
                
                Text {
                    anchors.centerIn: parent
                    text: "Toggle Popup"
                    color: "white"
                }
                
                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: barWindow.popupVisible = !barWindow.popupVisible
                }
            }

        
        }
    }
    
    Unknown {
        visible: barWindow.popupVisible
    }
}