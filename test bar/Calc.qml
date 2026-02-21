import Quickshell
import QtQuick
import QtQuick.Controls

PanelWindow {
  id: root
  width: 400
  height: 600
  color: "#1a1a1a"
  
  property string displayText: "0"
  property real currentValue: 0
  property real storedValue: 0
  property string currentOperation: ""
  property bool newNumber: true
  
  function handleNumber(num) {
    if (newNumber) {
      displayText = num
      newNumber = false
    } else {
      if (displayText === "0") {
        displayText = num
      } else {
        displayText += num
      }
    }
  }
  
  function handleDecimal() {
    if (newNumber) {
      displayText = "0."
      newNumber = false
    } else if (displayText.indexOf(".") === -1) {
      displayText += "."
    }
  }
  
  function handleOperation(op) {
    currentValue = parseFloat(displayText)
    
    if (currentOperation !== "" && !newNumber) {
      calculate()
    }
    
    storedValue = parseFloat(displayText)
    currentOperation = op
    newNumber = true
  }
  
  function calculate() {
    currentValue = parseFloat(displayText)
    var result = 0
    
    switch (currentOperation) {
      case "+":
        result = storedValue + currentValue
        break
      case "-":
        result = storedValue - currentValue
        break
      case "×":
        result = storedValue * currentValue
        break
      case "÷":
        if (currentValue !== 0) {
          result = storedValue / currentValue
        } else {
          displayText = "Error"
          currentOperation = ""
          newNumber = true
          return
        }
        break
      default:
        result = currentValue
    }
    
    if (result % 1 === 0) {
      displayText = result.toString()
    } else {
      displayText = result.toFixed(8).replace(/\.?0+$/, "")
    }
    
    currentOperation = ""
    newNumber = true
  }
  
  function clear() {
    displayText = "0"
    currentValue = 0
    storedValue = 0
    currentOperation = ""
    newNumber = true
  }
  
  // Helper component for buttons
  component CalcButton: Rectangle {
    property string label: ""
    property string buttonType: "number" // number, operator, action
    property int span: 1
    signal clicked()
    
    width: span === 2 ? (85 * 2 + 10) : 85
    height: 70
    radius: 12
    color: {
      if (buttonType === "operator") return "#ff9500"
      if (buttonType === "action") return "#d4d4d2"
      return "#333333"
    }
    
    Text {
      anchors.centerIn: parent
      text: label
      color: buttonType === "action" ? "#1a1a1a" : "white"
      font.pixelSize: label === "=" ? 32 : 28
      font.bold: true
    }
    
    MouseArea {
      anchors.fill: parent
      onClicked: parent.clicked()
    }
  }
  
  Column {
    anchors.fill: parent
    anchors.margins: 20
    spacing: 20
    
    // Display
    Rectangle {
      width: parent.width
      height: 120
      color: "#2a2a2a"
      radius: 12
      
      Column {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 5
        
        Text {
          width: parent.width
          height: 20
          text: currentOperation !== "" ? storedValue + " " + currentOperation : ""
          color: "#888888"
          font.pixelSize: 16
          horizontalAlignment: Text.AlignRight
        }
        
        Text {
          width: parent.width
          height: parent.height - 25
          text: displayText
          color: "white"
          font.pixelSize: 42
          font.bold: true
          horizontalAlignment: Text.AlignRight
          verticalAlignment: Text.AlignVCenter
          elide: Text.ElideLeft
          minimumPixelSize: 20
          fontSizeMode: Text.Fit
        }
      }
    }
    
    // Buttons
    Column {
      width: parent.width
      spacing: 10
      
      // Row 1: C, ⌫, ÷
      Row {
        spacing: 10
        
        CalcButton {
          label: "C"
          buttonType: "action"
          span: 2
          onClicked: root.clear()
        }
        
        CalcButton {
          label: "⌫"
          buttonType: "action"
          onClicked: {
            if (!root.newNumber && root.displayText.length > 1) {
              root.displayText = root.displayText.slice(0, -1)
            } else {
              root.displayText = "0"
              root.newNumber = true
            }
          }
        }
        
        CalcButton {
          label: "÷"
          buttonType: "operator"
          onClicked: root.handleOperation("÷")
        }
      }
      
      // Row 2: 7, 8, 9, ×
      Row {
        spacing: 10
        
        CalcButton {
          label: "7"
          onClicked: root.handleNumber("7")
        }
        
        CalcButton {
          label: "8"
          onClicked: root.handleNumber("8")
        }
        
        CalcButton {
          label: "9"
          onClicked: root.handleNumber("9")
        }
        
        CalcButton {
          label: "×"
          buttonType: "operator"
          onClicked: root.handleOperation("×")
        }
      }
      
      // Row 3: 4, 5, 6, -
      Row {
        spacing: 10
        
        CalcButton {
          label: "4"
          onClicked: root.handleNumber("4")
        }
        
        CalcButton {
          label: "5"
          onClicked: root.handleNumber("5")
        }
        
        CalcButton {
          label: "6"
          onClicked: root.handleNumber("6")
        }
        
        CalcButton {
          label: "-"
          buttonType: "operator"
          onClicked: root.handleOperation("-")
        }
      }
      
      // Row 4: 1, 2, 3, +
      Row {
        spacing: 10
        
        CalcButton {
          label: "1"
          onClicked: root.handleNumber("1")
        }
        
        CalcButton {
          label: "2"
          onClicked: root.handleNumber("2")
        }
        
        CalcButton {
          label: "3"
          onClicked: root.handleNumber("3")
        }
        
        CalcButton {
          label: "+"
          buttonType: "operator"
          onClicked: root.handleOperation("+")
        }
      }
      
      // Row 5: 0, ., =
      Row {
        spacing: 10
        
        CalcButton {
          label: "0"
          span: 2
          onClicked: root.handleNumber("0")
        }
        
        CalcButton {
          label: "."
          onClicked: root.handleDecimal()
        }
        
        CalcButton {
          label: "="
          buttonType: "operator"
          onClicked: root.calculate()
        }
      }
    }
  }
}
