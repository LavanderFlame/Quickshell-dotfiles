import Quickshell
import QtQuick
import QtQuick.Controls

Rectangle{
    property string temp: "Loading..."  // ← Properties at the top level
    property string desc: "..."
    property int weatherId: 0
    width: weatherText.width + 24
    height: 42
    color: "red"
    radius: 8

    Component.onCompleted: fetchData()

    Text{
        id: weatherText
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter

        text: `${getWeatherEmoji(weatherId)} ${(temp - 273.15).toFixed(1)}°F ${desc}` 
        font.pixelSize: 16
        color: "white"
    }

function getWeatherEmoji(weatherId){
    switch(true){
        case (weatherId >= 200 && weatherId < 300):
            return "⛈️"; // Thunderstorm
        case (weatherId >= 300 && weatherId < 500):
            return "🌦️"; // Drizzle
        case (weatherId >= 500 && weatherId < 600):
            return "🌧️";
        case (weatherId >= 600 && weatherId < 700):
            return "❄️"; // Snow
        case (weatherId >= 700 && weatherId < 800):
            return "🌫️"; // Atmosphere
        case (weatherId === 800):
            return "☀️"; // Clear
        case (weatherId > 800 && weatherId < 900):
            return "☁️"; // Clouds
        default:
            return "❓"; // Default/fallback
    }
}


////////////////////////////////////////////////////////////////////////////////////////////////////

   function fetchData() {
    let cityName = "Orlando"
    const apiKey = "a1eae53165d0543f31fa63665d5a66ed"
    
    if (!cityName) return
    
    let xhr = new XMLHttpRequest()
    xhr.open("GET", `https://api.openweathermap.org/data/2.5/weather?q=${cityName}&appid=${apiKey}`)
    xhr.onreadystatechange = function () {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                let json = JSON.parse(xhr.responseText)  // ← Parse FIRST
                temp = json.main.temp                     // ← Update SECOND
                desc = json.weather[0].description  
                weatherId = json.weather[0].id      // ← Update THIRD
                console.log(json.main.temp)
            } else {
                console.error("Request failed:", xhr.status)
            }
        }
    }
    xhr.send()
}
}
