// SettingsMenuWidget.qml - Drawer menu like Waybar groups
import QtQuick
import Quickshell.Io

Item {
  id: settingsMenu
  
  signal wallpaperClicked()
  signal keybindsClicked()
  signal updatesClicked()
  
  property bool expanded: false
  property string text: ""
  property string backgroundColor: PywalColors.background
  property string hoverColor: PywalColors.accentHover
  property string textColor: PywalColors.accent
  
  implicitWidth: expanded ? row.width : mainButton.width
  implicitHeight: 42
  
  Behavior on implicitWidth {
    NumberAnimation { duration: 300; easing.type: Easing.OutBounce }
  }
  
  Row {
    id: row
    spacing: 4
    anchors.fill: parent  // Fill the entire Item
    
    // Main settings button
    MouseArea {
      id: mainButton
      width: 40
      height: 42
      anchors.verticalCenter: parent.verticalCenter  // Center in Row
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      
      onClicked: settingsMenu.expanded = !settingsMenu.expanded
      
      Rectangle {
        anchors.fill: parent
        radius: 8
        color: PywalColors.background
        
        Text {
          anchors.centerIn: parent
          text: ""
          color: PywalColors.accent
          font.pixelSize: 14
        }
      }
    }
    
    // Drawer items (visible when expanded)
    Row {
      spacing: 4
      anchors.verticalCenter: parent.verticalCenter  // Center in parent Row
      visible: settingsMenu.expanded
      opacity: settingsMenu.expanded ? 1.0 : 0.0
      
      Behavior on opacity {
        NumberAnimation { duration: 200 }
      }
      
      // Wallpaper
      MouseArea {
        width: 40
        height: 42
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
          settingsMenu.wallpaperClicked()
          settingsMenu.expanded = false
        }
        
        Rectangle {
          anchors.fill: parent
          radius: 12
          color: parent.containsMouse ? PywalColors.color2 : PywalColors.accent
          
          Behavior on color {
            ColorAnimation { duration: 100 }
          }
          
          Text {
            anchors.centerIn: parent
            text: "󰸉"
            color: PywalColors.foreground
            font.pixelSize: 14
          }
        }
      }

              // Calendar
      MouseArea {
        width: 40
        height: 42
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
          calendarProcess.running = true
          settingsMenu.expanded = false
        }
        
        Rectangle {
          anchors.fill: parent
          radius: 12
          color: parent.containsMouse ? PywalColors.color2 : PywalColors.accent
          
          Behavior on color {
            ColorAnimation { duration: 100 }
          }
          
          Text {
            anchors.centerIn: parent
            text: "📅"
            color: PywalColors.foreground
            font.pixelSize: 14
          }
        }
        
        Process {
          id: calendarProcess
          command: [
        "quickshell",
        "-p",
        "/home/lavander/.config/quickshell/bar 1/Calendar.qml"
    ]
        }
      }    
      
      // Screen recorder
      MouseArea {
        width: 40
        height: 42
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
          recorderProcess.running = true
          settingsMenu.expanded = false
        }
        
        Rectangle {
          anchors.fill: parent
          radius: 12
          color: parent.containsMouse ? PywalColors.color2 : PywalColors.accent
          
          Behavior on color {
            ColorAnimation { duration: 100 }
          }
          
          Text {
            anchors.centerIn: parent
            text: ""
            color: PywalColors.foreground
            font.pixelSize: 14
          }
        }
        
        Process {
          id: recorderProcess
          command: [ "/home/lavander/.config/quickshell/bar 1/scripts/recordArea.sh", "start"]
        }
      }

            
      // News
      MouseArea {
        width: 40
        height: 42
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
          news.visible = true
          settingsMenu.expanded = false
        }
        
        Rectangle {
          anchors.fill: parent
          radius: 12
          color: parent.containsMouse ? PywalColors.color2 : PywalColors.accent
          
          Behavior on color {
            ColorAnimation { duration: 100 }
          }
          
          Text {
            anchors.centerIn: parent
            text: ""
            color: PywalColors.foreground
            font.pixelSize: 14
          }
        }

        News{
          id: news
          visible: false
        }
        
      }

        // Canvas
      MouseArea {
        width: 40
        height: 42
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
          canvasProcess.running = true
          settingsMenu.expanded = false
        }
        
        Rectangle {
          anchors.fill: parent
          radius: 12
          color: parent.containsMouse ? PywalColors.color2 : PywalColors.accent
          
          Behavior on color {
            ColorAnimation { duration: 100 }
          }
          
          Text {
            anchors.centerIn: parent
            text: "📚"
            color: PywalColors.foreground
            font.pixelSize: 14
          }
        }
        
        Process {
          id: canvasProcess
          command: [
        "quickshell",
        "-p",
        "/home/lavander/.config/quickshell/bar 1/Canvas.qml"
    ]
        }
      }
    }
  }
}