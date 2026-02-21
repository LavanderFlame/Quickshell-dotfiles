import QtQuick
import Quickshell
import QtQuick.Controls

PanelWindow {
    id: root
    width: 1000
    height: 600
    color: "transparent"

    // Property to hold news
    property var newsData: []

    Rectangle {
        anchors.fill: parent
        color: PywalColors.background
        border.color: PywalColors.accent
        border.width: 2
        radius: 8

        Rectangle {
            width: parent.width
            height: 60
            color: PywalColors.color1
            z: 2 
            radius: parent.radius
            
            // Top Bar
            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 20
                spacing: 20

                Rectangle {
                    id: xButton
                    width: 32
                    height: 32
                    color: "#ff5555"
                    radius: 16
                    anchors.verticalCenter: parent.verticalCenter
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.visible = false
                    }
                    
                    Text {
                        anchors.centerIn: parent
                        text: "X"
                        color: "white"
                        font.bold: true
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Daily News"
                    color: "white"
                    font.bold: true
                    font.pointSize: 24
                }
            }
        }

        // News content
        ListView {
            id: newsList
            anchors.top: parent.top
            anchors.topMargin: 60
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 10
            model: newsData
            spacing: 10
            clip: true

            delegate: Rectangle {
                id: delegateRect
                width: newsList.width
                color: hovered ? PywalColors.accent : (index % 2 === 0 ? PywalColors.background : PywalColors.color1)
                implicitHeight: rowContent.implicitHeight + 20
                radius: 8

                // Track hover state
                property bool hovered: false

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData && modelData.url) {
                            Qt.openUrlExternally(modelData.url)
                            console.log("Opening:", modelData.url)
                        }
                    }
                    onEntered: delegateRect.hovered = true
                    onExited: delegateRect.hovered = false
                }

                Row {
                    id: rowContent
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 10
                    spacing: 15

                    // News image
                    Rectangle {
                        width: 120
                        height: 80
                        color: PywalColors.accent
                        radius: 6
                        visible: modelData && modelData.urlToImage
                        
                        Image {
                            anchors.fill: parent
                            source: modelData && modelData.urlToImage ? modelData.urlToImage : ""
                            
                            // Fallback icon
                            Text {
                                anchors.centerIn: parent
                                text: "📰"
                                font.pixelSize: 40
                                visible: parent.status === Image.Error || parent.status === Image.Null
                            }
                        }
                    }

                    // Text content
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        width: parent.width - 150

                        // Title
                        Text {
                            width: parent.width
                            text: modelData ? modelData.title : "Loading..."
                            color: "white"
                            font.bold: true
                            font.pointSize: 14
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        // Description
                        Text {
                            width: parent.width
                            text: modelData ? (modelData.description || modelData.content || "No description") : "Loading..."
                            color: "#cccccc"
                            font.pointSize: 11
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }

                        // Source and time
                        Row {
                            spacing: 10
                            
                            Text {
                                text: modelData && modelData.source ? modelData.source.name : "Unknown source"
                                color: PywalColors.accent
                                font.pointSize: 9
                            }
                            
                            Text {
                                text: "•"
                                color: PywalColors.accent
                                font.pointSize: 9
                            }
                            
                            Text {
                                text: {
                                    if (!modelData || !modelData.publishedAt) return ""
                                    const date = new Date(modelData.publishedAt)
                                    const now = new Date()
                                    const diff = now - date
                                    const hours = Math.floor(diff / (1000 * 60 * 60))
                                    if (hours < 1) return "Just now"
                                    if (hours < 24) return hours + "h ago"
                                    const days = Math.floor(hours / 24)
                                    return days + "d ago"
                                }
                                color: PywalColors.accent
                                font.pointSize: 9
                            }
                        }
                    }
                }
            }
            
            // Scrollbar
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }
        }
        
        // Loading indicator
        Text {
            anchors.centerIn: parent
            text: "Loading news..."
            color: PywalColors.accent
            font.pointSize: 16
            visible: newsData.length === 0
        }
    }

    Component.onCompleted: fetchData()

    function fetchData() {
        const API_KEY = "3887d6ef99e248f89b9c3debdfd1a37a"
        let xhr = new XMLHttpRequest()
        xhr.open("GET", "https://newsapi.org/v2/top-headlines?country=us&apiKey=" + API_KEY)
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    let json = JSON.parse(xhr.responseText)
                    console.log("API Response:", JSON.stringify(json).substring(0, 200))
                    
                    if (json.articles) {
                        newsData = json.articles
                        console.log("Loaded news:", newsData.length, "articles")
                    } else {
                        console.error("No articles in response:", json)
                    }
                } else {
                    console.error("Request failed:", xhr.status, xhr.statusText)
                }
            }
        }
        xhr.send()
    }
}
