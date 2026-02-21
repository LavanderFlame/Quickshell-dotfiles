import QtQuick
import QtQuick.Controls 
import QtQuick.Layouts 

ApplicationWindow {
    width: 900
    height: 500
    visible: true
    title: "Canvas Assignments Calendar"
    
    property var assignmentsByDate: ({})
    property bool isLoading: true
    property string errorMessage: ""
    
function getTodayDate() {
    var today = new Date()
    return today.getFullYear() + "-" + String(today.getMonth() + 1).padStart(2, '0') + "-" + String(today.getDate()).padStart(2, '0')
}

function getFutureDate(days) {
    var future = new Date()
    future.setDate(future.getDate() + days)
    return future.getFullYear() + "-" + String(future.getMonth() + 1).padStart(2, '0') + "-" + String(future.getDate()).padStart(2, '0')
}

function fetchCanvasAssignments() {
    isLoading = true
    errorMessage = ""

    var today = new Date()
    today.setHours(0, 0, 0, 0)

    var url =
        "https://valenciacollege.instructure.com/api/v1/planner/items" +
        "?per_page=100" +
        "&start_date=" + encodeURIComponent(today.toISOString())

    var xhr = new XMLHttpRequest()

    xhr.open("GET", url)
    xhr.setRequestHeader("Authorization", "Bearer 10792~xhYCP8GAynv7NT8FUnaXYXMPxhfaw88DEQXkWtNAtxJyBhf3ff6DQVrHmtA3TLX8")  // ← Put your token

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            isLoading = false

            if (xhr.status === 200) {
                var events = JSON.parse(xhr.responseText)
                console.log("Fetched", events.length, "events")

                var grouped = {}

                for (var i = 0; i < events.length; i++) {
                    var event = events[i]

                    if (event.plannable_type === "assignment" && event.plannable) {
                        var dueDate = event.plannable_date
                        if (!dueDate)
                            continue

                        var d = new Date(dueDate)
                        d.setHours(0, 0, 0, 0)

                        if (d < today)
                            continue

                        var dateStr =
                            d.getFullYear() + "-" +
                            String(d.getMonth() + 1).padStart(2, "0") + "-" +
                            String(d.getDate()).padStart(2, "0")

                        if (!grouped[dateStr]) {
                            grouped[dateStr] = []
                        }

                        grouped[dateStr].push({
                            name: event.plannable.title,
                            course: event.context_name || "",
                            points: event.plannable.points_possible || 0
                        })
                    }
                }

                var sortedDates = Object.keys(grouped).sort()
                assignmentsByDate = {}
                dateModel.clear()

                for (var j = 0; j < sortedDates.length; j++) {
                    var key = sortedDates[j]
                    assignmentsByDate[key] = grouped[key]
                    dateModel.append({ "dateKey": key })
                }

                console.log("Grouped into", dateModel.count, "dates")

            } else {
                errorMessage = "Failed to fetch: " + xhr.status + " " + xhr.statusText
                console.error(errorMessage)
            }
        }
    }

    xhr.send()
}

    
    Component.onCompleted: {
        fetchCanvasAssignments()
    }
    
    ListModel {
        id: dateModel
    }
    
    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"
        
        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            
            // Header
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 60
                color: "#2c3e50"
                
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    
                    Text {
                        text: "📚 Canvas Assignments"
                        font.pixelSize: 24
                        font.bold: true
                        color: "white"
                        Layout.fillWidth: true
                    }
                    
                    Button {
                        text: isLoading ? "Loading..." : "🔄 Refresh"
                        enabled: !isLoading
                        onClicked: fetchCanvasAssignments()
                    }
                }
            }
            
            // Main content
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: row.width
                contentHeight: height
                
                ScrollBar.horizontal: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
                
                Row {
                    id: row
                    height: parent.height
                    spacing: 12
                    padding: 12
                    
                    Repeater {
                        model: dateModel
                        
                        delegate: Rectangle {
                            width: 250
                            height: row.height - 24
                            color: "white"
                            radius: 8
                            border.color: "#ddd"
                            border.width: 1
                            
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10
                                
                                // Date header
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 50
                                    color: "#3498db"
                                    radius: 6
                                    
                            Text {
    anchors.centerIn: parent
    text: {
        var d = new Date(dateKey + "T00:00:00Z")  // ← Add this
        var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        return days[d.getUTCDay()] + ", " + months[d.getUTCMonth()] + " " + d.getUTCDate()  // ← Add UTC to all three
    }
    font.pixelSize: 16
    font.bold: true
    color: "white"
}
                                }
                                
                                // Assignments list
                                ScrollView {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    clip: true
                                    
                                    ColumnLayout {
                                        width: parent.width
                                        spacing: 8
                                        
                                        Repeater {
                                            model: assignmentsByDate[dateKey]
                                            
                                            delegate: Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: assignmentColumn.implicitHeight + 16
                                                color: "#f8f9fa"
                                                radius: 6
                                                border.color: "#e9ecef"
                                                border.width: 1
                                                
                                                ColumnLayout {
                                                    id: assignmentColumn
                                                    anchors.fill: parent
                                                    anchors.margins: 8
                                                    spacing: 4
                                                    
                                                    Text {
                                                        Layout.fillWidth: true
                                                        text: modelData.name
                                                        font.pixelSize: 13
                                                        font.bold: true
                                                        wrapMode: Text.WordWrap
                                                        color: "#2c3e50"
                                                    }
                                                    
                                                    Text {
                                                        Layout.fillWidth: true
                                                        text: modelData.course
                                                        font.pixelSize: 11
                                                        color: "#7f8c8d"
                                                        wrapMode: Text.WordWrap
                                                    }
                                                    
                                                    Text {
                                                        text: modelData.points + " pts"
                                                        font.pixelSize: 10
                                                        color: "#95a5a6"
                                                        visible: modelData.points > 0
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                // Assignment count
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: assignmentsByDate[dateKey].length + " assignment" + 
                                          (assignmentsByDate[dateKey].length !== 1 ? "s" : "")
                                    font.pixelSize: 11
                                    color: "#95a5a6"
                                }
                            }
                        }
                    }
                }
            }
            
            // Loading/Error overlay
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#f5f5f5"
                visible: isLoading || errorMessage !== "" || dateModel.count === 0
                
                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 20
                    
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: {
                            if (isLoading) return "⏳ Loading assignments..."
                            if (errorMessage !== "") return "❌ " + errorMessage
                            return "📭 No upcoming assignments"
                        }
                        font.pixelSize: 18
                        color: errorMessage !== "" ? "#e74c3c" : "#7f8c8d"
                    }
                    
                    Button {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Try Again"
                        visible: errorMessage !== ""
                        onClicked: fetchCanvasAssignments()
                    }
                }
            }
        }
    }
}