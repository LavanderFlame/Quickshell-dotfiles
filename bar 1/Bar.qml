// Bar.qml - Full Featured Bar
import QtQuick
import Quickshell.Services.SystemTray
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland


Scope {
  id: root
  property bool wallpaperSelectorOpen: false


  Variants {
    model: Quickshell.screens
    
    PanelWindow {
      id: panelWindow
      required property var modelData
      screen: modelData
      WlrLayershell.layer: WlrLayer.Bottom

      anchors {
        top: true
        left: true
        right: true
      }
      
      implicitHeight: 50
      color: "transparent"
      
      Item {
        anchors.fill: parent
        anchors.margins: 6
        
        // LEFT SECTION
        Row {
          id: leftSection
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          spacing: 4
          height: parent.height
          
          // Launcher
          WidgetButton {
            text: "󰣇"
            anchors.verticalCenter: parent.verticalCenter
            onClicked: {
              launcherProcess.running = true
            }
            
            Process {
              id: launcherProcess
              command: ["/home/lavander/.config/rofi/type-7/quickapps.sh"]
            }
          }

         

            // Window title
          WindowTitleWidget {
            anchors.verticalCenter: parent.verticalCenter
          }
           //Taskbar
         

          // Workspaces
          WorkspacesWidget {
            anchors.verticalCenter: parent.verticalCenter
          }

          Weather{
            anchors.verticalCenter: parent.verticalCenter
          }
        }
        
        // CENTER SECTION
        Row {
          anchors.centerIn: parent
          spacing: 4
          
          // Clock
          ClockWidget {
           
          }
          
          // Settings menu
          SettingsMenuWidget {
            id: settingsMenu
            anchors.verticalCenter: parent.verticalCenter
            onWallpaperClicked: root.wallpaperSelectorOpen = true
            
          }
        }
        
        // RIGHT SECTION
        Row {
          id: rightSection
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: 4
          height: parent.height

          //recording indicator
          SS {
        id: recordIndicator
    }

          Canva{
            implicitWidth: 200 
            visible: !settingsMenu.expanded // <-- Add ": 50" for closed st
          }
          Mpris{}

           // Bluetooth
          BluetoothWidget {
            anchors.verticalCenter: parent.verticalCenter
          }

          // Network
          NetworkWidget {
            anchors.verticalCenter: parent.verticalCenter
          }
          
          // Power menu
          WidgetButton {
            text: "󰐥"
            anchors.verticalCenter: parent.verticalCenter
            onClicked: {
              powerMenuProcess.running = true
            }
            
            Process {
              id: powerMenuProcess
              command: ["/home/lavander/.config/rofi/type-7/powermenu.sh"]
            }
          }
        }
      }
    }
  }
  
  // Wallpaper selector
  WallpaperSelector {
    visible: root.wallpaperSelectorOpen
    onSelectorClosed: root.wallpaperSelectorOpen = false
  }

  
}