import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs

Rectangle {
    id: root

    property string draft: ""
    property color borderColor: "#d7dce3"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property string emojiFontFamily: "Segoe UI Emoji"
    property var recentEmoji: ["😀", "😂", "👍", "❤️", "🎉"]

    signal draftTextChanged(string text)
    signal sendPressed(string text)
    signal attachmentSelected(string kind, url fileUrl, string fileName)

    implicitHeight: 124
    radius: 16
    color: "#ffffff"
    border.color: borderColor
    border.width: 1

    function submit() {
        if (!editor.text.trim())
            return
        sendPressed(editor.text)
        editor.text = ""
        draftTextChanged("")
    }

    function insertEmoji(emoji) {
        editor.insert(editor.cursorPosition, emoji)
        editor.forceActiveFocus()
    }

    function basename(path) {
        var normalized = String(path)
        var parts = normalized.split("/")
        return parts.length ? parts[parts.length - 1] : normalized
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 72
            radius: 14
            color: "#fafbfc"
            border.color: borderColor

            RowLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                ToolButton {
                    id: attachButton
                    Layout.alignment: Qt.AlignBottom
                    text: "＋"
                    implicitWidth: 34
                    implicitHeight: 34
                    onClicked: attachMenu.open()

                    contentItem: Label {
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: parent.text
                        color: root.textColor
                        font.pixelSize: 18
                    }

                    background: Rectangle {
                        radius: 10
                        color: parent.hovered ? "#eef3f9" : "transparent"
                    }
                }

                ToolButton {
                    id: emojiButton
                    Layout.alignment: Qt.AlignBottom
                    text: "😊"
                    implicitWidth: 34
                    implicitHeight: 34
                    onClicked: emojiPicker.open()

                    contentItem: Label {
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: parent.text
                        font.family: root.emojiFontFamily
                        font.pixelSize: 18
                    }

                    background: Rectangle {
                        radius: 10
                        color: parent.hovered ? "#eef3f9" : "transparent"
                    }
                }

                TextArea {
                    id: editor
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    background: null
                    color: textColor
                    placeholderText: qsTr("输入消息，回车发送，Shift+回车换行")
                    placeholderTextColor: mutedTextColor
                    selectByMouse: true
                    verticalAlignment: TextEdit.AlignTop
                    wrapMode: TextEdit.Wrap

                    Component.onCompleted: text = root.draft
                    Keys.onPressed: event => {
                        if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !(event.modifiers & Qt.ShiftModifier)) {
                            root.submit()
                            event.accepted = true
                        }
                    }
                    onTextChanged: root.draftTextChanged(text)
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                spacing: 6

                Repeater {
                    model: root.recentEmoji

                    delegate: ToolButton {
                        required property string modelData
                        text: modelData
                        implicitWidth: 28
                        implicitHeight: 28
                        onClicked: root.insertEmoji(modelData)

                        contentItem: Label {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: parent.text
                            font.family: root.emojiFontFamily
                            font.pixelSize: 15
                        }

                        background: Rectangle {
                            radius: 9
                            color: parent.hovered ? "#eef3f9" : "transparent"
                        }
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                color: mutedTextColor
                font.pixelSize: 12
                text: qsTr("支持 emoji，也可发送图片、文件和视频附件")
                verticalAlignment: Text.AlignVCenter
            }

            Button {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                Layout.preferredHeight: 40
                Layout.preferredWidth: 88
                text: qsTr("发送")
                enabled: editor.text.trim().length > 0
                onClicked: root.submit()

                background: Rectangle {
                    radius: 12
                    color: parent.enabled ? "#4f6b95" : "#c2c8d0"
                }

                contentItem: Label {
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: "white"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    text: parent.text
                }
            }
        }
    }

    Menu {
        id: attachMenu

        x: attachButton.x
        y: attachButton.y - height - 6

        MenuItem {
            text: qsTr("发送图片")
            onTriggered: imageDialog.open()
        }
        MenuItem {
            text: qsTr("发送文件")
            onTriggered: fileDialog.open()
        }
        MenuItem {
            text: qsTr("发送视频")
            onTriggered: videoDialog.open()
        }
    }

    FileDialog {
        id: imageDialog
        title: qsTr("选择图片")
        nameFilters: [qsTr("图片文件 (*.png *.jpg *.jpeg *.bmp *.webp *.gif)")]
        onAccepted: root.attachmentSelected("image", selectedFile, root.basename(selectedFile))
    }

    FileDialog {
        id: fileDialog
        title: qsTr("选择文件")
        nameFilters: [qsTr("所有文件 (*.*)")]
        onAccepted: root.attachmentSelected("file", selectedFile, root.basename(selectedFile))
    }

    FileDialog {
        id: videoDialog
        title: qsTr("选择视频")
        nameFilters: [qsTr("视频文件 (*.mp4 *.mov *.avi *.mkv *.webm)")]
        onAccepted: root.attachmentSelected("video", selectedFile, root.basename(selectedFile))
    }

    EmojiPicker {
        id: emojiPicker
        x: 42
        y: -height - 8
        parent: root
        onEmojiSelected: emoji => root.insertEmoji(emoji)
    }

    onDraftChanged: {
        if (editor.text !== draft)
            editor.text = draft
    }
}
