import Quickshell
import QtQuick
import QtQuick.Controls

Rectangle {
    property real temp: 0
    property string desc: "Loading..."
    property int weatherId: 0

    height: 42
    width: weatherText.width + 24
    color: PywalColors.background
    radius: 8

    Component.onCompleted: fetchData()

    Timer {
        interval: 2700000   // 45mins
        running: true
        repeat: true
        onTriggered: fetchData()
    }

    Text {
        id: weatherText
        anchors.centerIn: parent
        font.pixelSize: 16
        color: PywalColors.accent

        text: `${getWeatherEmoji(weatherId)} ${((temp - 273.15) * 9/5 + 32).toFixed(1)}°F ${desc}`
    }

    function getWeatherEmoji(weatherId) {
        switch (true) {
        case weatherId >= 200 && weatherId < 300: return "⛈️"
        case weatherId >= 300 && weatherId < 500: return "🌦️"
        case weatherId >= 500 && weatherId < 600: return "🌧️"
        case weatherId >= 600 && weatherId < 700: return "❄️"
        case weatherId >= 700 && weatherId < 800: return "🌫️"
        case weatherId === 800: return "☀️"
        case weatherId > 800 && weatherId < 900: return "☁️"
        default: return "❓"
        }
    }

    function fetchData() {
        const cityName = "Orlando"
        const apiKey = "a1eae53165d0543f31fa63665d5a66ed"

        let xhr = new XMLHttpRequest()
        xhr.open("GET",
            `https://api.openweathermap.org/data/2.5/weather?q=${cityName}&appid=${apiKey}`
        )

        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                let json = JSON.parse(xhr.responseText)
                temp = json.main.temp
                desc = json.weather[0].description
                weatherId = json.weather[0].id
            }
        }
        xhr.send()
    }
}
