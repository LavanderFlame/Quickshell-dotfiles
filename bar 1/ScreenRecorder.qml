import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io

PanelWindow {
    id: root
    width: 300
    height: 200
    
    property bool isRecording: false
    property string outputPath: ""
    property string geometry: ""
    
    Rectangle {
        anchors.fill: parent
        color: PywalColors.background
        radius: 12
        border.color: PywalColors.color8
        border.width: 2
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15
            
            // Title
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "🎬 Screen Recorder"
                font.pixelSize: 20
                font.bold: true
                color: PywalColors.foreground
            }
            
            // Status indicator
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 150
                Layout.preferredHeight: 40
                color: root.isRecording ? "#ff0000" : PywalColors.color8
                radius: 8
                
                RowLayout {
                    anchors.centerIn: parent
                    spacing: 10
                    
                    Rectangle {
                        width: 12
                        height: 12
                        radius: 6
                        color: "white"
                        visible: root.isRecording
                        
                        SequentialAnimation on opacity {
                            running: root.isRecording
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 0.3; duration: 500 }
                            NumberAnimation { from: 0.3; to: 1.0; duration: 500 }
                        }
                    }
                    
                    Text {
                        text: root.isRecording ? "Recording..." : "Ready"
                        color: "white"
                        font.pixelSize: 14
                        font.bold: true
                    }
                }
            }
            
            // Output path display
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 35
                color: PywalColors.color0
                radius: 6
                visible: root.outputPath !== ""
                
                Text {
                    anchors.centerIn: parent
                    anchors.margins: 10
                    width: parent.width - 20
                    text: root.outputPath
                    color: PywalColors.foreground
                    font.pixelSize: 10
                    elide: Text.ElideMiddle
                }
            }
            
            // Buttons
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                spacing: 10
                
                // Fullscreen record button
                Rectangle {
                    Layout.preferredWidth: 80
                    Layout.preferredHeight: 35
                    color: fullscreenHover.containsMouse ? PywalColors.accent : PywalColors.color1
                    radius: 8
                    visible: !root.isRecording
                    
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Fullscreen"
                        color: "white"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: fullscreenHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: startFullscreenRecording()
                    }
                }
                
                // Select area button
                Rectangle {
                    Layout.preferredWidth: 80
                    Layout.preferredHeight: 35
                    color: areaHover.containsMouse ? PywalColors.accent : PywalColors.color2
                    radius: 8
                    visible: !root.isRecording
                    
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Select Area"
                        color: "white"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: areaHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: startAreaRecording()
                    }
                }
                
                // Stop button
                Rectangle {
                    Layout.preferredWidth: 170
                    Layout.preferredHeight: 35
                    color: stopHover.containsMouse ? "#cc0000" : "#ff0000"
                    radius: 8
                    visible: root.isRecording
                    
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                    
                    Text {
                        anchors.centerIn: parent
                        text: "⬛ Stop Recording"
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: stopHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: stopRecording()
                    }
                }
            }
            
            // Close button
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 35
                color: closeHover.containsMouse ? PywalColors.color8 : PywalColors.color0
                radius: 8
                
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
                
                Text {
                    anchors.centerIn: parent
                    text: "Close"
                    color: PywalColors.foreground
                    font.pixelSize: 12
                }
                
                MouseArea {
                    id: closeHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.visible = false
                }
            }
        }
    }
    
    // Process for getting geometry from slurp
    Process {
        id: slurpProcess
        command: ["sh", "-c", "slurp"]
        
        stdout: SplitParser {
            onRead: data => {
                const geo = data.trim()
                if (geo.length > 0) {
                    root.geometry = geo
                    console.log("Selected geometry:", geo)
                    // Start recording after slurp finishes
                    Qt.callLater(() => startRecordingWithGeometry(geo))
                }
            }
        }
        
        stderr: SplitParser {
            onRead: data => {
                if (data.trim().length > 0) {
                    console.error("Slurp error:", data)
                }
            }
        }
        
        onRunningChanged: {
            console.log("Slurp running:", running)
        }
    }
    
    // Process for wf-recorder
    Process {
        id: recorderProcess
        
        stdout: SplitParser {
            onRead: data => {
                console.log("wf-recorder stdout:", data.trim())
            }
        }
        
        stderr: SplitParser {
            onRead: data => {
                console.log("wf-recorder stderr:", data.trim())
            }
        }
        
        onRunningChanged: {
            console.log("Recorder running:", running)
            if (!running && root.isRecording) {
                // Recording stopped
                root.isRecording = false
                console.log("Recording saved to:", root.outputPath)
            }
        }
    }
    
    // Functions
    function generateOutputPath() {
        const now = new Date()
        const year = now.getFullYear()
        const month = String(now.getMonth() + 1).padStart(2, '0')
        const day = String(now.getDate()).padStart(2, '0')
        const hour = String(now.getHours()).padStart(2, '0')
        const minute = String(now.getMinutes()).padStart(2, '0')
        const second = String(now.getSeconds()).padStart(2, '0')
        
        const filename = `recording-${year}${month}${day}-${hour}${minute}${second}.mp4`
        return `/home/lavander/Videos/Recordings/${filename}`
    }
    
    function startFullscreenRecording() {
        root.outputPath = generateOutputPath()
        
        recorderProcess.command = [
            "wf-recorder",
            "-f", root.outputPath,
            "--audio"
        ]
        
        recorderProcess.running = true
        root.isRecording = true
        
        console.log("Started fullscreen recording to:", root.outputPath)
    }
    
    function startAreaRecording() {
        console.log("Starting area selection...")
        slurpProcess.running = true
    }
    
    function startRecordingWithGeometry(geo) {
        root.outputPath = generateOutputPath()
        
        recorderProcess.command = [
            "wf-recorder",
            "-g", geo,
            "-f", root.outputPath,
            "--audio"
        ]
        
        recorderProcess.running = true
        root.isRecording = true
        
        console.log("Started area recording:", geo, "to:", root.outputPath)
    }
    
    function stopRecording() {
        if (recorderProcess.running) {
            // Send SIGINT to stop recording gracefully
            recorderProcess.running = false
        }
        root.isRecording = false
    }
    
    // Cleanup on close
    Component.onDestruction: {
        if (root.isRecording) {
            stopRecording()
        }
    }
}
