// WidgetButton.qml - Styled like Waybar
import QtQuick
import Quickshell

MouseArea {
    property string backgroundColor: PywalColors.background
    property string hoverColor: PywalColors.accentHover
    property string textColor: PywalColors.accent
    property int fontSize: 18
    
    implicitWidth: buttonRect.implicitWidth
    implicitHeight: 42
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    
    
    // Define clock FIRST
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
    
    Rectangle {
        id: buttonRect
        anchors.fill: parent
        // Dynamically calculate width based on which text is visible
        implicitWidth: (buttonText.visible ? buttonText.width : fullDate.width) + 28
        radius: 8
        color: backgroundColor
        
        // Hover rectangle that appears on mouse over
        Rectangle {
            id: hoverRect
            anchors.fill: parent
            radius: 8
            color: parent.parent.hoverColor
            opacity: parent.parent.containsMouse ? 1 : 0
            
            Behavior on opacity {
                NumberAnimation { duration: 100 }
            }
        }
        
        Behavior on opacity {
            NumberAnimation { duration: 100 }
        }
        
        // Animate width changes smoothly
        Behavior on implicitWidth {
            NumberAnimation { duration: 200; easing.type: Easing.InOutQuad }
        }
        
        Text {
            id: buttonText
            anchors.centerIn: parent
            visible: true
            text: Qt.formatDateTime(clock.date, "h:mm AP")
            color: textColor
            font.pixelSize: fontSize
            z: 1  // Keep text above hover rectangle
        }
        
        Text {
            id: fullDate
            anchors.centerIn: parent
            visible: false
            text: Qt.formatDateTime(clock.date, "ddd, MMMM dd, yyyy")
            color: textColor
            font.pixelSize: fontSize
            z: 1  // Keep text above hover rectangle
        }
    }
    
    onClicked: {
        buttonText.visible = !buttonText.visible
        fullDate.visible = !fullDate.visible
    }

    // Calendar{
    //     id: calendar
    //     width: 150
    //     height: 180
    //     visible: hoverHandler.hovered
    //     exclusionMode: ExclusionMode.Ignore
    //    anchors.top: buttonRect.bottom
        
    // }

    // Rectangle{
    //     id: testPanel
    //     width: 130
    //     height: 40
        
        
    //     color: "transparent"
    //     HoverHandler {
    //         id: hoverHandler
    // }
    // }
}

