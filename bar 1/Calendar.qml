import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: root
    width: 380
    height: 450
    
    property var currentDate: new Date()
    property var selectedDate: currentDate
    property int displayMonth: currentDate.getMonth()
    property int displayYear: currentDate.getFullYear()
    property var events: ({})
    
    function getDaysInMonth(month, year) {
        return new Date(year, month + 1, 0).getDate()
    }
    
    function getFirstDayOfMonth(month, year) {
        return new Date(year, month, 1).getDay()
    }
    
    function isToday(day, month, year) {
        return day === currentDate.getDate() && 
               month === currentDate.getMonth() && 
               year === currentDate.getFullYear()
    }
    
    function isSelected(day, month, year) {
        return selectedDate && 
               day === selectedDate.getDate() && 
               month === selectedDate.getMonth() && 
               year === selectedDate.getFullYear()
    }
    
    function previousMonth() {
        if (displayMonth === 0) {
            displayMonth = 11
            displayYear--
        } else {
            displayMonth--
        }
    }
    
    function nextMonth() {
        if (displayMonth === 11) {
            displayMonth = 0
            displayYear++
        } else {
            displayMonth++
        }
    }
    
    function goToToday() {
        displayMonth = currentDate.getMonth()
        displayYear = currentDate.getFullYear()
        selectedDate = currentDate
    }

              // Close button
                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 10
                    width: 28
                    height: 28
                    color: closeHover.containsMouse ? PywalColors.color1 : "transparent"
                    radius: 14
                    z: 10
                    
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                    
                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pixelSize: 16
                        color: PywalColors.color8
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: closeHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.visible = false
                    }
                }
                
    Rectangle {
        anchors.fill: parent
        color: "white"
        radius: 16
        border.color: PywalColors.color8 
        border.width: 2
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20
            
               // Header with month/year and navigation
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 70
                color: PywalColors.color4
                radius: 12
                
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 16
                    
                    // Previous month button
                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        color: prevHover.containsMouse ? PywalColors.color1 : PywalColors.color8
                        radius: 20
                        
                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: "‹"
                            font.pixelSize: 28
                            color: prevHover.containsMouse ? PywalColors.color4 : "white"
                            font.bold: true
                        }
                        
                        MouseArea {
                            id: prevHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.previousMonth()
                        }
                    }
                    
                    // Month and year display
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        
                        Column {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: 0
                            width: 180
                            spacing: 4
                            
                            Text {
                                width: parent.width
                                text: Qt.locale().standaloneMonthName(root.displayMonth)
                                font.pixelSize: 20
                                font.bold: true
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideNone
                            }
                            
                            Text {
                                width: parent.width
                                text: root.displayYear
                                font.pixelSize: 13
                                color: PywalColors.color8
                                font.weight: Font.Medium
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                    
                    // Next month button
                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                            color: nextHover.containsMouse ? PywalColors.color1 : PywalColors.color8
                        radius: 20
                        
                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: "›"
                            font.pixelSize: 28
                            color: nextHover.containsMouse ? PywalColors.color4 : "white"
                            font.bold: true
                        }
                        
                        MouseArea {
                            id: nextHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.nextMonth()
                        }
                    }
                }
            }
            
            // Day of week headers
            Row {
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                spacing: 0
                
                Repeater {
                    model: 7
                    
                    Rectangle {
                        width: (parent.width) / 7
                        height: parent.height
                        color: "transparent"
                        
                        Text {
                            anchors.centerIn: parent
                            text: Qt.locale().dayName((index + 0) % 7, Locale.ShortFormat)
                            font.pixelSize: 13
                            font.bold: true
                            color: PywalColors.color8
                        }
                    }
                }
            }
            
            // Calendar grid
            Grid {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                rows: 6
                spacing: 8
                
                Repeater {
                    model: 42
                    
                    delegate: Rectangle {
                        width: (parent.width - 6 * parent.spacing) / 7
                        height: (parent.height - 5 * parent.spacing) / 4.9
                        
                        property int dayNumber: {
                            const firstDay = root.getFirstDayOfMonth(root.displayMonth, root.displayYear)
                            const daysInMonth = root.getDaysInMonth(root.displayMonth, root.displayYear)
                            const dayIndex = index - firstDay + 1
                            
                            if (dayIndex < 1 || dayIndex > daysInMonth) {
                                return 0
                            }
                            return dayIndex
                        }
                        
                        property bool isCurrentMonth: dayNumber > 0
                        property bool isTodayDate: isCurrentMonth && root.isToday(dayNumber, root.displayMonth, root.displayYear)
                        property bool isSelectedDate: isCurrentMonth && root.isSelected(dayNumber, root.displayMonth, root.displayYear)
                        
                        color: {
                            if (isSelectedDate) return PywalColors.color4
                            if (isTodayDate) return PywalColors.color8
                            if (dayMouseArea.containsMouse && isCurrentMonth) return PywalColors.color8
                            return "transparent"
                        }
                        
                        radius: 8
                        border.width: isTodayDate && !isSelectedDate ? 2 : 0
                        border.color: PywalColors.color4
                        
                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: dayNumber > 0 ? dayNumber : ""
                            font.pixelSize: 16
                            font.bold: isTodayDate || isSelectedDate
                            color: {
                                if (isSelectedDate) return "white"
                                if (!isCurrentMonth) return "transparent"
                                return PywalColors.foreground
                            }
                        }
                        
                        // Event indicator dot
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 6
                            width: 5
                            height: 5
                            radius: 2.5
                            color: PywalColors.color1
                            visible: false
                        }
                        
                        MouseArea {
                            id: dayMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: isCurrentMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                            enabled: isCurrentMonth
                            
                            onClicked: {
                                if (isCurrentMonth) {
                                    root.selectedDate = new Date(root.displayYear, root.displayMonth, dayNumber)
                                    console.log("Selected:", Qt.formatDate(root.selectedDate, "yyyy-MM-dd"))
                                }
                            }
                        }
                    }
                }
            }
            
            // Footer with "Today" button
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                color: todayButtonHover.containsMouse ? PywalColors.color8 : PywalColors.color4 
                radius: 10
                
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
                
                Text {
                    anchors.centerIn: parent
                    text: "Go to Today"
                    font.pixelSize: 15
                    font.bold: true
                    color: todayButtonHover.containsMouse ? "white" : "white"
                }
                
                MouseArea {
                    id: todayButtonHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goToToday()
                }
            }
        }
    }
    
    // Update current date every minute
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.currentDate = new Date()
    }
}
