import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Frame {
    id: root

    property bool fullSize
    property var reminderData
    property var currentDate: new Date()
    property var selectedDate: root.currentDate
    property int currentMonth: root.currentDate.getMonth()

    function resetCalendar() {
        root.selectedDate = root.currentDate;
        calendarList.currentIndex = root.currentMonth;
        calendarList.positionViewAtIndex(calendarList.currentIndex, ListView.Beginning);
    }

    contentItem: Item {
        anchors.fill: parent
        anchors {
            leftMargin:15
            rightMargin: 15
            topMargin: 10
            bottomMargin: root.fullSize ? 25 : 40
        }
        Label {
            id: title
            width: visible ? 105 : 0
            height: visible ? 24 : 0
            anchors.top: parent.top
            anchors.topMargin: 20
            anchors.left: parent.left
            anchors.leftMargin: 40
            visible: !root.fullSize
            font.pixelSize: 20
            text: qsTr("Calendar")
        }

        ListView {
            id: calendarList
            anchors.top: title.visible ? title.bottom : parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors {
                leftMargin: 40
                rightMargin: 40
                topMargin: 20
                bottomMargin: 20
            }
            spacing: 20
            orientation: ListView.Horizontal
            clip: true
            model: 12
            highlightMoveDuration: 1
            highlightRangeMode: ListView.StrictlyEnforceRange

            delegate: Item {
                width: 410
                height: root.fullSize ? 278 : 300

                ColumnLayout {
                    width: parent.width

                    RowLayout {
                        id: navigationLayout
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        Label {
                            font.pixelSize: 20
                            text: Qt.locale().standaloneMonthName(index) + " " + monthGrid.year
                            color: root.fullSize ? "#000000" : "#444444"
                        }
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }

                        Button {
                            Layout.preferredWidth: 27
                            Layout.preferredHeight: 27
                            icon.color: undefined
                            opacity: (calendarList.currentIndex > 0) ? 1 : 0
                            Behavior on opacity { NumberAnimation {}}
                            onClicked: { calendarList.decrementCurrentIndex(); }
                        }

                        Button {
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 30
                            text: qsTr("Today")
                            onClicked: { root.resetCalendar(); }
                        }

                        Button {
                            Layout.preferredWidth: 27
                            Layout.preferredHeight: 27
                            icon.color: undefined
                            onClicked: { calendarList.incrementCurrentIndex(); }
                        }
                    }

                    DayOfWeekRow {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 35
                        spacing: 6
                        topPadding: 6
                        bottomPadding: 6
                        locale: Qt.locale()
                        delegate: Item {
                            width: parent.width
                            height: 20
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                color: "#888888"  // Fixed: replaced Style.inactiveColor with a concrete color
                                text: model.shortName
                            }
                        }
                    }

                    MonthGrid {
                        id: monthGrid  // Fixed: removed extra space before 'id'
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 6
                        locale: Qt.locale()
                        month: index
                        delegate: Item {
                            width: 40
                            height: 40

                            Rectangle {
                                id: highlight
                                width: 37
                                height: 37
                                anchors.centerIn: parent
                                radius: (width/2)
                                color: "#0303ff"  // Fixed: replaced Style.mainColor with a concrete color
                                visible: (!!root.selectedDate && (Qt.formatDate(root.selectedDate,"ddd MMM d yyyy")
                                         === Qt.formatDate(model.date,"ddd MMM d yyyy")))
                            }

                            Label {
                                id: dayNameLabel
                                anchors.centerIn: parent
                                text: model.day
                                color: highlight.visible ? "#ffffff" : "#000000"  // Fixed: corrected color format
                            }

                            Rectangle {
                                width: 8
                                height: 8
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: dayNameLabel.bottom
                                radius: (width/2)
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
