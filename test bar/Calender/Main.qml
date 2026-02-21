import QtQuick
Row {
    id: root
    width: 529
    height: root.fullSize ? 389 : parent.height
    anchors.top: parent.top
    anchors.topMargin: 20
    anchors.left: parent.left
    anchors.leftMargin: 20
    spacing: 80
    property bool fullSize
    property RootStore rootStore: RootStore { }
    signal openNewReminderPopup()
    signal openNewTaskPopup(var selectedDate)
    CalenderPanel {
        id: calendarComponent
        width: 529
        height: 455
        fullSize: root.fullSize
        reminderData: root.rootStore.reminderData
    }
    TaskView {
        visible: root.fullSize
        rootStore: root.rootStore
        calendarSelectedDate: calendarComponent.selectedDate
        onOpenNewTaskPopup: function(selectedDate) {
            root.openNewTaskPopup(selectedDate);
        }
    }

}
