import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15
import SddmComponents 2.0 as Sddm

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#000000"

    readonly property color cyan: "#B1BB2F"
    readonly property color paleCyan: "#c5c5c2"
    readonly property color mutedCyan: "#73735e"
    readonly property color panel: "#19190b"
    readonly property string wallpaper: "file:///home/tod/.cache/current_lock.png"

    Image {
        anchors.fill: parent
        source: root.wallpaper
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#19190b"
        opacity: 0.58
    }

    Canvas {
        anchors.fill: parent
        opacity: 0.065
        onPaint: {
            var ctx = getContext("2d")
            ctx.strokeStyle = root.cyan
            ctx.lineWidth = 1
            for (var y = 0; y < height; y += 3) {
                ctx.beginPath()
                ctx.moveTo(0, y)
                ctx.lineTo(width, y)
                ctx.stroke()
            }
        }
    }

    Column {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 60
        anchors.bottomMargin: 52
        spacing: 6

        Text {
            id: timeText
            text: Qt.formatTime(new Date(), "HH:mm")
            font.family: "monospace"
            font.pixelSize: 80
            font.weight: Font.Thin
            font.letterSpacing: 10
            color: root.paleCyan
            style: Text.Outline
            styleColor: root.cyan

            Timer {
                interval: 1000
                repeat: true
                running: true
                onTriggered: timeText.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }

        Text {
            text: Qt.formatDate(new Date(), "dddd, MMMM d yyyy").toUpperCase()
            font.family: "monospace"
            font.pixelSize: 13
            font.letterSpacing: 7
            color: root.mutedCyan
            opacity: 0.8
        }
    }

    Item {
        id: loginPanel
        width: 360
        height: loginColumn.implicitHeight + 56
        anchors.right: parent.right
        anchors.rightMargin: 140
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            anchors.fill: parent
            color: root.panel
            opacity: 0.90
            border.color: "#4c4c3a"
            border.width: 1
        }

        Rectangle {
            width: 2
            height: parent.height
            color: root.cyan
            anchors.left: parent.left
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0.3; duration: 1400 }
                NumberAnimation { to: 1.0; duration: 1400 }
            }
        }

        Rectangle { width: parent.width; height: 1; color: root.cyan; anchors.top: parent.top; opacity: 0.4 }
        Rectangle { width: 24; height: 2; color: root.cyan; anchors.top: parent.top; anchors.right: parent.right; opacity: 0.9 }
        Rectangle { width: 2; height: 24; color: root.cyan; anchors.top: parent.top; anchors.right: parent.right; opacity: 0.9 }
        Rectangle { width: 24; height: 2; color: root.cyan; anchors.bottom: parent.bottom; anchors.left: parent.left; opacity: 0.9 }
        Rectangle { width: 2; height: 24; color: root.cyan; anchors.bottom: parent.bottom; anchors.left: parent.left; opacity: 0.9 }

        Column {
            id: loginColumn
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            Text {
                text: "SYSTEM ACCESS"
                font.family: "monospace"
                font.pixelSize: 10
                font.letterSpacing: 8
                color: root.cyan
                opacity: 0.7
            }

            Rectangle { width: parent.width; height: 1; color: root.cyan; opacity: 0.15 }

            Rectangle {
                width: 52
                height: 52
                radius: 26
                color: "#232314"
                border.color: root.cyan
                border.width: 1
                anchors.horizontalCenter: parent.horizontalCenter

                Text { anchors.centerIn: parent; text: "◈"; font.pixelSize: 20; color: root.cyan }

                Rectangle {
                    width: 66
                    height: 66
                    radius: 33
                    color: "transparent"
                    border.color: root.cyan
                    border.width: 1
                    anchors.centerIn: parent

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.05; duration: 1600 }
                        NumberAnimation { to: 0.3; duration: 1600 }
                    }
                }
            }

            Text {
                text: userModel.lastUser ? userModel.lastUser.toUpperCase() : "USER"
                font.family: "monospace"
                font.pixelSize: 16
                font.letterSpacing: 6
                color: root.paleCyan
                anchors.horizontalCenter: parent.horizontalCenter
            }

            TextField {
                id: passField
                width: parent.width
                height: 42
                focus: true
                echoMode: TextInput.Password
                passwordCharacter: "◆"
                color: root.cyan
                selectionColor: "#433f27"
                selectedTextColor: root.paleCyan
                font.family: "monospace"
                font.pixelSize: 13
                leftPadding: 34
                rightPadding: 12
                placeholderText: "ACCESS CODE"
                placeholderTextColor: "#73735e"

                background: Rectangle {
                    color: passField.activeFocus ? "#232314" : "#19190b"
                    border.color: passField.activeFocus ? root.cyan : "#4c4c3a"
                    border.width: 1
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "▸"
                    color: root.cyan
                    font.pixelSize: 11
                    opacity: passField.activeFocus ? 1.0 : 0.3
                }

                Keys.onReturnPressed: sddm.login(userModel.lastUser, passField.text, sessionSelector.index)
                Keys.onEnterPressed: sddm.login(userModel.lastUser, passField.text, sessionSelector.index)
            }

            Button {
                id: loginButton
                width: parent.width
                height: 42
                onClicked: sddm.login(userModel.lastUser, passField.text, sessionSelector.index)

                contentItem: Text {
                    text: "INITIALIZE"
                    font.family: "monospace"
                    font.pixelSize: 11
                    font.letterSpacing: 8
                    color: root.cyan
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: loginButton.hovered ? "#3d3e18" : "#232314"
                    border.color: root.cyan
                    border.width: 1

                    Rectangle {
                        anchors.fill: parent
                        clip: true
                        color: "transparent"

                        Rectangle {
                            width: 2
                            height: parent.height
                            color: root.cyan
                            opacity: 0.5
                            NumberAnimation on x { from: -10; to: loginButton.width; duration: 2200; loops: Animation.Infinite }
                        }
                    }
                }
            }

            Text {
                id: errorMessage
                text: ""
                font.family: "monospace"
                font.pixelSize: 10
                font.letterSpacing: 3
                color: "#ff5252"
                visible: text !== ""
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Rectangle { width: parent.width; height: 1; color: root.cyan; opacity: 0.1 }

            Row {
                spacing: 8
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    text: "SESSION"
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.letterSpacing: 4
                    color: root.mutedCyan
                    opacity: 0.5
                }

                Sddm.ComboBox {
                    id: sessionSelector
                    width: 100
                    height: 14
                    borderWidth: 0
                    model: sessionModel
                    index: sessionModel.lastIndex

                    color: "transparent"
                    borderColor: "transparent"
                    focusColor: "transparent"
                    hoverColor: "#3d3e18"
                    menuColor: root.panel
                    textColor: root.mutedCyan
                    arrowColor: "transparent"
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.letterSpacing: 4

                    rowDelegate: Component {
                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            color: sessionSelector.textColor
                            font: sessionSelector.font
                            opacity: 0.8
                            text: parent.modelItem.name.toUpperCase()
                        }
                    }
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 40
        anchors.bottomMargin: 32
        spacing: 16

        Button {
            id: shutdownButton
            width: 34
            height: 34
            onClicked: sddm.powerOff()
            contentItem: Text { text: "⏻"; font.pixelSize: 15; color: root.cyan; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            background: Rectangle { color: "transparent"; border.color: root.cyan; border.width: 1; radius: 17; opacity: shutdownButton.hovered ? 1.0 : 0.5 }
        }

        Button {
            id: rebootButton
            width: 34
            height: 34
            onClicked: sddm.reboot()
            contentItem: Text { text: "↺"; font.pixelSize: 15; color: root.cyan; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            background: Rectangle { color: "transparent"; border.color: root.cyan; border.width: 1; radius: 17; opacity: rebootButton.hovered ? 1.0 : 0.5 }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorMessage.text = "ACCESS DENIED"
            passField.text = ""
            passField.forceActiveFocus()
        }
    }

    Component.onCompleted: passField.forceActiveFocus()
}
