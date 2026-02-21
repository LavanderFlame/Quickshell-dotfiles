// RecordingIndicator.qml - Simple indicator using bash script
import Quickshell
import QtQuick
import QtQuick.Controls
import Quickshell.Io

Item {
    id: root
    
    property bool isRecording: false
    
    // Check recording status every second
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: checkStatus()
    }
    
    // Recording indicator popup
    PanelWindow {
        id: indicator
        width: 200
        height: 70
        visible: root.isRecording
        
        Rectangle {
            anchors.fill: parent
            color: "#1a1a1a"
            radius: 12
            border.color: "#ff0000"
            border.width: 3
            
            Column {
                anchors.centerIn: parent
                spacing: 8
                
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 12
                    
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 8
                        color: "#ff0000"
                        
                        SequentialAnimation on opacity {
                            running: root.isRecording
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 0.3; duration: 500 }
                            NumberAnimation { from: 0.3; to: 1.0; duration: 500 }
                        }
                    }
                    
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Recording..."
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
                
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Click to stop"
                    color: "#888888"
                    font.pixelSize: 11
                }
            }
            
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: stopRecording()
            }
        }
    }
    
    // Process to check status
    Process {
        id: statusProcess
        command: ["bash", "/home/lavander/.config/quickshell/bar 1/scripts/recordArea.sh", "status"]
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                const status = data.trim()
                root.isRecording = (status === "recording")
            }
        }
    }
    
    // Process for start/stop commands
    Process {
        id: commandProcess
        running: false
        
        stdout: SplitParser {
            onRead: data => {
                console.log("Script:", data.trim())
            }
        }
        
        stderr: SplitParser {
            onRead: data => {
                console.log("Script error:", data.trim())
            }
        }
        
        onRunningChanged: {
            if (!running) {
                // Check status after command finishes
                Qt.callLater(checkStatus)
            }
        }
    }
    
    // Public function to start recording (call from your button)
    function startRecording() {
        console.log("Starting recording...")
        commandProcess.command = ["/home/lavander/.config/quickshell/bar 1/scripts/recordArea.sh", "start"]
        commandProcess.running = true
    }
    
    function stopRecording() {
        console.log("Stopping recording...")
        commandProcess.command = ["/home/lavander/.config/quickshell/bar 1/scripts/recordArea.sh", "stop"]
        commandProcess.running = true
    }
    
    function checkStatus() {
        statusProcess.running = true
    }
    
    Component.onDestruction: {
        if (root.isRecording) {
            stopRecording()
        }
    }
}
