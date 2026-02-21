import QtQuick
import Quickshell
import QtQuick.Controls

FloatingWindow {
    id: root
    width: 400
    height: 600

    property string spriteUrl: ""

    Rectangle {
        anchors.fill: parent
        color: "#222222"
        border.color: "#444444"
        border.width: 2

        Column {
            anchors.fill: parent
            spacing: 12
            padding: 12

            Row {
                spacing: 8

                TextField {
                    id: pokemonName
                    width: 260
                    placeholderText: "Enter Pokémon name"
                }

                Button {
                    width: 96
                    text: "Fetch"
                    onClicked: fetchData()
                }
            }

            Rectangle {
                id: pokemonInfo
                width: parent.width
                height: parent.height - 80
                color: "transparent"

                Image {
                    anchors.centerIn: parent
                    source: spriteUrl
                    visible: spriteUrl !== ""
                    width: 200
                    height: 200
                }
            }
        }
    }

 function fetchData() {
    let name = pokemonName.text.trim().toLowerCase()
    if (!name) return

    let xhr = new XMLHttpRequest()
    xhr.open("GET", "https://pokeapi.co/api/v2/pokemon/" + name)
    xhr.onreadystatechange = function () {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                let json = JSON.parse(xhr.responseText)
                spriteUrl = json.sprites.front_default
            } else {
                console.error("Request failed:", xhr.status)
            }
        }
    }
    xhr.send()
}
}