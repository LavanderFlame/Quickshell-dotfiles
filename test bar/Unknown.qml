import QtQuick
import Quickshell
import Quickshell.Wayland
import QtQuick.Shapes

 // Popup as PanelWindow at top layer
    PanelWindow {
        id: popupPanel
        
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.exclusiveZone: 0
        
        anchors {
            top: true
        }
        
        margins {
            top: barWindow.height - 40  // Position below bar
        }
        
        width: 300
        height: 200
        color: "transparent"
        
        Rectangle {
            anchors.fill: parent
            radius: 15
            color: "#1a1a1a"
            
            Text {
                anchors.centerIn: parent
                text: "Under the bar!"
                color: "white"
                font.pixelSize: 16
            }

        
            
        }

            }
        

    