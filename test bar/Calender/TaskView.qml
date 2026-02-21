import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Frame {
    id: root
    width: 378
    height: 569
    property var rootStore
    property var calendarSelectedDate
    signal openNewTaskPopup(var selectedDate)

    contentItem: Column {
        id: column
        anchors.fill: parent
        anchors.margins: 40
        spacing: 30
        Row {
            spacing: 130
            Label {
                text: qsTr("Tasks")
                font.pixelSize: Style.fontSizeL
            }
            Button {
                width: 107
                height: 35
                text: qsTr("Add New")
                onClicked: {
                    root.openNewTaskPopup(root.calendarSelectedDate);
                }
            }
        }
        Label {
            font.pixelSize: Style.fontSizeL
            color: Style.mainColor
            font.family: Style.fontFamilyBold
            text: !!root.calendarSelectedDate ? Qt.formatDate(root.calendarSelectedDate, "dd MMM") : ""
        }
        Item {
            width: 290
            height: 380
            clip: true
            ListView {
                id: listView
                anchors.fill: parent
                model: root.rootStore.filterTasksModel(root.calendarSelectedDate.getDate())
                delegate: ItemDelegate {
                    width: (parent.width - 5)
                    height: 60
                    background: null
                    contentItem: RowLayout {
                        anchors.fill: parent
                        Label {
                            Layout.preferredWidth: 100
                            text: modelData.time
                            font.pixelSize: Style.fontSizeS
                            color: Style.fontSecondaryColor
                        }
                        Label {
                            Layout.preferredWidth: 150
                            elide: Text.ElideRight
                            text: " " + modelData.text
                            font.pixelSize: Style.fontSizeS
                        }
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                        }
                        ToolButton {
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                            Layout.alignment: Qt.AlignRight
                            icon.source: Style.icon("close")
                            onClicked: {
                                root.rootStore.removeTask(root.calendarSelectedDate.getDate(), index);
                            }
                        }
                    }
                    onClicked: {
                        listView.currentIndex = index;
                    }
                }
            }
        }
    }
}
