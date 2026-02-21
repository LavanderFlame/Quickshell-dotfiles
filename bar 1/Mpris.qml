import QtQuick
import Quickshell.Services.Mpris

Rectangle {
    id: root

    height: 42
    radius: 8
    color: PywalColors.background

    // Safety clamp
    property int maxWidth: 360

    implicitWidth: trackInfo.width + 60

    /* ------------------------------
     * Player resolution logic
     * ------------------------------ */

    property var player: null

    function resolvePlayer() {
        if (!Mpris.players || Mpris.players.values.length === 0) {
            player = null
            return
        }

        const validPlayers = Mpris.players.values.filter(p =>
            p.identity && !p.identity.toLowerCase().includes("rofi")
        )

        if (validPlayers.length === 0) {
            player = null
            return
        }

        const playing = validPlayers.find(p => p.isPlaying)
        player = playing ? playing : validPlayers[0]
    }

    Component.onCompleted: resolvePlayer()

    Connections {
        target: Mpris.players
        function onValuesChanged() { resolvePlayer() }
    }

    /* ------------------------------
     * UI
     * ------------------------------ */

    Row {
        id: contentRow
        anchors.fill: parent
        anchors.margins: 8
        spacing: 12
        visible: player !== null

        // Play / Pause
        MouseArea {
            width: 20
            height: parent.height
            enabled: player && player.canTogglePlaying
            cursorShape: Qt.PointingHandCursor

            onClicked: player.togglePlaying()

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: parent.containsMouse
                    ? PywalColors.accentHover
                    : PywalColors.background

                Text {
                    anchors.centerIn: parent
                    text: player && player.isPlaying ? "󰏤" : "▶"
                    color: PywalColors.foreground
                    font.pixelSize: 18
                }
            }
        }

        // Track info (AUTO WIDTH)
        Column {
            id: trackInfo
            spacing: 2
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: titleText
                text: player.trackTitle || "Nothing playing"
                font.pixelSize: 13
                font.bold: true
                color: PywalColors.foreground
                elide: Text.ElideRight
                maximumLineCount: 1
                
            }

            Text {
                id: artistText
                text: player.trackArtist || "Unknown artist"
                font.pixelSize: 10
                color: PywalColors.accent
                elide: Text.ElideRight
                maximumLineCount: 1
            }

               // Pulsing animation
                SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: recorderProcess.running
                NumberAnimation { from: 1.0; to: 0.3; duration: 2000 }
                NumberAnimation { from: 0.3; to: 1.0; duration: 2000 }
            }
        }
    }

    // No player fallback
    Text {
        anchors.centerIn: parent
        visible: player === null
        text: "♪"
        font.pixelSize: 12
        color: PywalColors.accent
        opacity: 0.5
    }
}
