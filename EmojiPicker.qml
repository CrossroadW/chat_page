import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: picker

    property var emojis: ["😀", "😁", "😂", "🤣", "😊", "😍", "😘", "😎", "🤔", "😭", "😡", "👍", "👎", "👏", "🎉", "🔥", "❤️", "💯", "👀", "✅"]
    property string emojiFontFamily: "Segoe UI Emoji"
    signal emojiSelected(string emoji)

    width: 248
    height: 208
    padding: 10
    modal: false
    focus: true

    background: Rectangle {
        radius: 14
        color: "#ffffff"
        border.color: "#d7dce3"
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        Label {
            Layout.fillWidth: true
            color: "#6e7781"
            font.pixelSize: 12
            text: qsTr("选择表情")
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 5
            columnSpacing: 6
            rowSpacing: 6

            Repeater {
                model: picker.emojis

                delegate: ToolButton {
                    required property string modelData

                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 34
                    text: modelData
                    onClicked: {
                        picker.emojiSelected(modelData)
                        picker.close()
                    }

                    contentItem: Label {
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: parent.text
                        font.family: picker.emojiFontFamily
                        font.pixelSize: 18
                    }

                    background: Rectangle {
                        radius: 10
                        color: parent.hovered ? "#eef3f9" : "transparent"
                    }
                }
            }
        }
    }
}
