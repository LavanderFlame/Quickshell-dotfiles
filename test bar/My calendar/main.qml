import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow{
    id: root
    width: 200
    height: 180

    property var currentDate: new Date()
    property var selectedDate: currentDate
    property int currentMonth: currentDate.getMonth()
    property var reminderData: []

    function resetCalendar() {
        root.selectedDate = root.currentDate;
        calendarList.currentIndex = root.currentMonth;
        calendarList.positionViewAtIndex(calendarList.currentIndex, ListView.Beginning);
    }

    Rectangle{
        anchors.fill: parent
        anchors.margins: 4
        color: "white"
        radius: 4
        
        ListView{
            id: calendarList
            anchors.fill: parent
            anchors.margins: 6
            orientation: ListView.Horizontal
            clip: true
            model: 12
            highlightMoveDuration: 1
            highlightRangeMode: ListView.StrictlyEnforceRange

            delegate: Item{
                width: calendarList.width
                height: calendarList.height

                Column{
                    anchors.fill: parent
                    spacing: 4
                    
                    Row{
                        width: parent.width - 10
                        height: 16
                        spacing: 2
                        
                        Label{
                            font.pixelSize: 9
                            font.bold: true
                            text: Qt.locale().standaloneMonthName(index).substring(0,3) + " " + monthGrid.year
                            color: "#333333"
                        }
                        
                        Item{
                            width: parent.width - 60
                            height: parent.height
                        }
                        
                        Rectangle{
                            width: 12
                            height: 12
                            color: "#e0e0e0"
                            radius: 2
                            opacity: (calendarList.currentIndex > 0) ? 1 : 0.3
                            
                            Text{
                                anchors.centerIn: parent
                                text: "‹"
                                font.pixelSize: 10
                            }
                            
                            MouseArea{
                                anchors.fill: parent
                                enabled: calendarList.currentIndex > 0
                                onClicked: { calendarList.decrementCurrentIndex(); }
                            }
                        }

                        Rectangle{
                            width: 12
                            height: 12
                            color: "#e0e0e0"
                            radius: 2
                            
                            Text{
                                anchors.centerIn: parent
                                text: "›"
                                font.pixelSize: 10
                            }
                            
                            MouseArea{
                                anchors.fill: parent
                                onClicked: { calendarList.incrementCurrentIndex(); }
                            }
                        }
                    }
                    
                    // Day of week headers
                    Row {
                        width: parent.width
                        height: 10
                        spacing: 1
                        Repeater {
                            model: 7
                            Label {
                                width: 22
                                height: 10
                                horizontalAlignment: Text.AlignHCenter
                                font.pixelSize: 7
                                color: "#999999"
                                text: Qt.locale().dayName(index, Locale.ShortFormat).substring(0,1)
                            }
                        }
                    }
             
                    MonthGrid {
                        id: monthGrid
                        width: parent.width
                        height: parent.height - 28
                        spacing: 1
                        locale: Qt.locale()
                        month: index
                        
                        delegate: Item {
                            width: 22
                            height: 18

                            Rectangle {
                                id: highlight
                                width: 20
                                height: 16
                                anchors.centerIn: parent
                                radius: 2
                                color: "#4285f4"
                                visible: (!!root.selectedDate && (Qt.formatDate(root.selectedDate,"ddd MMM d yyyy")
                                         === Qt.formatDate(model.date,"ddd MMM d yyyy")))
                            }

                            Label {
                                id: dayNameLabel
                                anchors.centerIn: parent
                                text: model.day
                                font.pixelSize: 7
                                color: highlight.visible ? "#ffffff" : (model.month === monthGrid.month ? "#000000" : "#cccccc")
                            }

                            Rectangle {
                                width: 2
                                height: 2
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                radius: 1
                                property var delegateDate: (model.date.toString().substring(8,10) + model.date.toString().substring(4, 7)).replace(/\s/g,"")
                                visible: !!(root.reminderData && root.reminderData.includes(delegateDate))
                                color: (visible && root.reminderData) ? root.reminderData[root.reminderData.indexOf(delegateDate)+1] : "transparent"
                            }
                        }
                        
                        onClicked: function(date) {
                            root.selectedDate = date;
                        }
                    }
                }
            }
            
            Component.onCompleted: {
                root.resetCalendar();
            }
        }
    }
}
