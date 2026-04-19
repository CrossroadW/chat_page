import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtMultimedia

Item {
    id: root

    property int messageId: -1
    property bool isSelf: false
    property bool isSystem: false
    property string sender: ""
    property string text: ""
    property string metaText: ""
    property string timeText: ""
    property string contentType: "text"
    property string attachmentName: ""
    property url attachmentUrl: ""
    property string sendState: "sent"
    property bool highlighted: false
    property var replyTo: null
    property var reactions: []
    property color selfBubbleColor: "#dfe8f5"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property string emojiFontFamily: "Segoe UI Emoji"
    property var quickReactions: ["👍", "❤️", "😂"]
    property real avatarSize: 34
    property real sideGap: 10
    property real maxBubbleWidth: Math.min(width * 0.72, 720)

    signal reactionChosen(int messageId, string emoji)
    signal deleteClicked(int messageId)
    signal retryClicked(int messageId)
    signal replyClicked(var message)
    signal replyJumpRequested(int fromMessageId, int targetMessageId)

    function attachmentBadgeText() {
        if (contentType === "image")
            return qsTr("图片")
        if (contentType === "video")
            return qsTr("视频")
        if (contentType === "file")
            return qsTr("文件")
        return ""
    }

    function replyPreviewText() {
        if (!replyTo)
            return ""
        if (replyTo.text && replyTo.text.length > 0)
            return replyTo.text
        return qsTr("[%1]").arg(replyTo.attachmentName || replyTo.contentType || qsTr("消息"))
    }

    implicitHeight: messageItem.height

    MediaPlayer {
        id: videoPlayer
        source: root.contentType === "video" ? root.attachmentUrl : ""
        videoOutput: videoSurface
        audioOutput: AudioOutput {
            volume: 1.0
        }
    }

    Item {
        id: messageItem

        width: parent.width
        height: Math.max(avatarBox.visible ? avatarBox.y + avatarBox.height : 0, contentArea.height)

        Item {
            id: avatarBox

            visible: !isSystem
            width: avatarSize
            height: avatarSize
            x: isSelf ? messageItem.width - avatarSize : 0
            y: contentArea.height - avatarSize - (reactionFlow.visible ? reactionFlow.height + 6 : 0)

            Rectangle {
                anchors.fill: parent
                radius: 12
                color: isSelf ? "#c9d8ec" : "#e7ebf0"

                Label {
                    anchors.centerIn: parent
                    color: textColor
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    text: sender.length > 0 ? sender.charAt(0) : "?"
                }
            }
        }

        Item {
            id: contentArea

            width: Math.max(bubble.width, actionBar.implicitWidth, reactionFlow.implicitWidth)
            height: actionBar.height + 6 + bubble.height + (reactionFlow.visible ? 6 + reactionFlow.height : 0)
            x: isSystem ? 0 : (isSelf ? messageItem.width - width - avatarSize - sideGap : avatarSize + sideGap)
            y: 0

            HoverHandler {
                id: hoverTracker
            }

            Row {
                id: actionBar

                spacing: 6
                height: 28
                opacity: (hoverTracker.hovered || emojiPicker.visible) ? 1 : 0
                enabled: opacity > 0
                x: isSelf ? Math.max(0, contentArea.width - width) : 0
                y: 0

                Behavior on opacity {
                    NumberAnimation { duration: 90 }
                }

                Repeater {
                    model: quickReactions

                    delegate: ToolButton {
                        required property string modelData

                        text: modelData
                        padding: 0
                        implicitWidth: 30
                        implicitHeight: 28
                        onClicked: root.reactionChosen(root.messageId, modelData)

                        contentItem: Label {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: parent.text
                            font.family: root.emojiFontFamily
                            font.pixelSize: 14
                        }

                        background: Rectangle {
                            radius: 10
                            color: parent.hovered ? "#eef3f9" : "#ffffff"
                            border.color: "#d7dce3"
                        }
                    }
                }

                ToolButton {
                    text: "↩"
                    font.pixelSize: 14
                    implicitWidth: 30
                    implicitHeight: 28
                    onClicked: root.replyClicked({
                        id: root.messageId,
                        sender: root.sender,
                        text: root.text,
                        contentType: root.contentType,
                        attachmentName: root.attachmentName
                    })

                    background: Rectangle {
                        radius: 10
                        color: parent.hovered ? "#eef3f9" : "#ffffff"
                        border.color: "#d7dce3"
                    }
                }

                ToolButton {
                    text: "＋"
                    font.pixelSize: 15
                    implicitWidth: 30
                    implicitHeight: 28
                    onClicked: moreMenu.popup()

                    background: Rectangle {
                        radius: 10
                        color: parent.hovered ? "#eef3f9" : "#ffffff"
                        border.color: "#d7dce3"
                    }
                }
            }

            Rectangle {
                id: bubble

                width: Math.min(maxBubbleWidth, bubbleContent.implicitWidth + 20)
                height: bubbleContent.implicitHeight + 20
                radius: 16
                color: highlighted ? "#fff8d9" : (isSystem ? "#f1f3f6" : (isSelf ? selfBubbleColor : "#ffffff"))
                border.color: highlighted ? "#e0bf4f" : (isSystem ? "#d7dce3" : "#dfe4ea")
                border.width: highlighted ? 2 : 1
                x: isSelf ? Math.max(0, contentArea.width - width) : 0
                y: actionBar.height + 6

                Behavior on color {
                    ColorAnimation { duration: 180 }
                }

                Behavior on border.color {
                    ColorAnimation { duration: 180 }
                }

                ColumnLayout {
                    id: bubbleContent

                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Label {
                            Layout.alignment: Qt.AlignVCenter
                            color: textColor
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            text: sender
                        }

                        Label {
                            Layout.alignment: Qt.AlignVCenter
                            visible: metaText.length > 0
                            color: mutedTextColor
                            font.pixelSize: 11
                            text: metaText
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Label {
                            Layout.alignment: Qt.AlignVCenter
                            color: mutedTextColor
                            font.pixelSize: 11
                            text: timeText
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        color: textColor
                        font.pixelSize: 14
                        lineHeight: 1.35
                        text: root.text
                        wrapMode: Text.Wrap
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        visible: !!replyTo
                        radius: 10
                        color: Qt.rgba(79 / 255, 107 / 255, 149 / 255, 0.08)
                        border.color: "#c8d4e5"
                        border.width: 1
                        implicitHeight: 48

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Rectangle {
                                Layout.preferredWidth: 3
                                Layout.fillHeight: true
                                radius: 2
                                color: "#4f6b95"
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Label {
                                    Layout.fillWidth: true
                                    color: textColor
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    text: replyTo ? replyTo.sender : ""
                                }

                                Label {
                                    Layout.fillWidth: true
                                    color: mutedTextColor
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    text: replyPreviewText()
                                }
                            }
                        }

                        TapHandler {
                            onTapped: if (replyTo) root.replyJumpRequested(root.messageId, replyTo.id)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        visible: contentType === "image"
                        radius: 12
                        color: "#f4f6f9"
                        border.color: "#d7dce3"
                        implicitHeight: 248

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 180
                                radius: 10
                                color: "#e9edf2"
                                clip: true

                                Image {
                                    id: previewImage
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    fillMode: Image.PreserveAspectFit
                                    source: root.contentType === "image" && root.attachmentUrl ? root.attachmentUrl.toString() : ""
                                    sourceSize.width: 960
                                    cache: false
                                    asynchronous: true
                                }

                                Label {
                                    anchors.centerIn: parent
                                    visible: previewImage.status === Image.Loading
                                    color: mutedTextColor
                                    text: qsTr("图片加载中...")
                                }

                                Label {
                                    anchors.centerIn: parent
                                    visible: previewImage.status === Image.Error
                                    color: mutedTextColor
                                    text: qsTr("图片加载失败")
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Rectangle {
                                    radius: 10
                                    color: "#d9e2ef"
                                    height: 24
                                    width: badgeLabel.implicitWidth + 14

                                    Label {
                                        id: badgeLabel
                                        anchors.centerIn: parent
                                        color: textColor
                                        font.pixelSize: 11
                                        text: qsTr("图片")
                                    }
                                }

                                Label {
                                    Layout.fillWidth: true
                                    color: mutedTextColor
                                    elide: Text.ElideRight
                                    font.pixelSize: 12
                                    text: attachmentName
                                }

                                Button {
                                    text: qsTr("预览")
                                    onClicked: imagePreview.open()

                                    background: Rectangle {
                                        radius: 10
                                        color: parent.hovered ? "#e3eaf3" : "transparent"
                                    }

                                    contentItem: Label {
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        color: root.textColor
                                        font.pixelSize: 12
                                        text: parent.text
                                    }
                                }
                            }
                        }

                        TapHandler {
                            onTapped: imagePreview.open()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        visible: contentType === "video"
                        radius: 12
                        color: "#f4f6f9"
                        border.color: "#d7dce3"
                        implicitHeight: 258

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 172
                                radius: 12
                                color: "#10151d"
                                clip: true

                                VideoOutput {
                                    id: videoSurface
                                    anchors.fill: parent
                                    fillMode: VideoOutput.PreserveAspectFit
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    color: Qt.rgba(0, 0, 0, 0.18)
                                    visible: videoPlayer.playbackState !== MediaPlayer.PlayingState
                                }

                                ToolButton {
                                    anchors.centerIn: parent
                                    implicitWidth: 56
                                    implicitHeight: 56
                                    text: videoPlayer.playbackState === MediaPlayer.PlayingState ? "⏸" : "▶"
                                    onClicked: {
                                        if (videoPlayer.playbackState === MediaPlayer.PlayingState)
                                            videoPlayer.pause()
                                        else
                                            videoPlayer.play()
                                    }

                                    background: Rectangle {
                                        radius: 28
                                        color: Qt.rgba(255, 255, 255, 0.9)
                                    }

                                    contentItem: Label {
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        color: root.textColor
                                        font.pixelSize: 22
                                        text: parent.text
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Rectangle {
                                    radius: 10
                                    color: "#d9e2ef"
                                    height: 24
                                    width: videoBadge.implicitWidth + 14

                                    Label {
                                        id: videoBadge
                                        anchors.centerIn: parent
                                        color: textColor
                                        font.pixelSize: 11
                                        text: qsTr("视频")
                                    }
                                }

                                Label {
                                    Layout.fillWidth: true
                                    color: mutedTextColor
                                    elide: Text.ElideRight
                                    font.pixelSize: 12
                                    text: attachmentName
                                }

                                Button {
                                    text: qsTr("外部打开")
                                    onClicked: Qt.openUrlExternally(attachmentUrl)
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        visible: contentType === "file"
                        radius: 12
                        color: "#f4f6f9"
                        border.color: "#d7dce3"
                        implicitHeight: 86

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                radius: 12
                                color: "#d9e2ef"

                                Label {
                                    anchors.centerIn: parent
                                    color: textColor
                                    font.pixelSize: 16
                                    text: "文"
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Label {
                                    Layout.fillWidth: true
                                    color: textColor
                                    elide: Text.ElideRight
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    text: attachmentName
                                }

                                Label {
                                    color: mutedTextColor
                                    font.pixelSize: 12
                                    text: qsTr("文件 · 点击外部打开")
                                }
                            }

                            Button {
                                Layout.alignment: Qt.AlignVCenter
                                text: qsTr("打开文件")
                                onClicked: Qt.openUrlExternally(attachmentUrl)

                                background: Rectangle {
                                    radius: 10
                                    color: parent.hovered ? "#e3eaf3" : "#e9eef5"
                                }

                                contentItem: Label {
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: root.textColor
                                    font.pixelSize: 12
                                    text: parent.text
                                }
                            }
                        }

                        TapHandler {
                            onTapped: Qt.openUrlExternally(attachmentUrl)
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: isSelf
                        spacing: 8

                        Item {
                            Layout.fillWidth: true
                        }

                        Label {
                            color: sendState === "failed" ? "#c25757" : mutedTextColor
                            font.pixelSize: 11
                            text: sendState === "sending" ? qsTr("发送中...") : (sendState === "failed" ? qsTr("发送失败") : qsTr("已发送"))
                        }

                        Button {
                            visible: sendState === "failed"
                            text: qsTr("重试")
                            onClicked: root.retryClicked(root.messageId)
                        }
                    }
                }
            }

            Flow {
                id: reactionFlow

                width: contentArea.width
                spacing: 6
                visible: reactions.length > 0
                x: 0
                y: bubble.y + bubble.height + 6
                layoutDirection: isSelf ? Qt.RightToLeft : Qt.LeftToRight

                Repeater {
                    model: root.reactions

                    delegate: Rectangle {
                        required property var modelData

                        height: 28
                        radius: 14
                        color: modelData.mine ? "#eef3f9" : "#ffffff"
                        border.color: modelData.mine ? "#9eb2cf" : "#d7dce3"
                        border.width: 1
                        width: reactionLabel.implicitWidth + 18

                        Label {
                            id: reactionLabel
                            anchors.centerIn: parent
                            color: textColor
                            font.family: root.emojiFontFamily
                            font.pixelSize: 12
                            text: modelData.emoji + " " + modelData.count
                        }

                        TapHandler {
                            onTapped: root.reactionChosen(root.messageId, modelData.emoji)
                        }
                    }
                }
            }
        }
    }

    EmojiPicker {
        id: emojiPicker
        parent: root
        x: isSelf ? Math.max(0, contentArea.x + contentArea.width - width) : contentArea.x
        y: Math.max(0, contentArea.y + actionBar.y - height - 8)
        onEmojiSelected: emoji => root.reactionChosen(root.messageId, emoji)
    }

    Menu {
        id: moreMenu

        MenuItem {
            text: qsTr("回复")
            onTriggered: root.replyClicked({
                id: root.messageId,
                sender: root.sender,
                text: root.text,
                contentType: root.contentType,
                attachmentName: root.attachmentName
            })
        }

        MenuItem {
            text: qsTr("添加表情反馈")
            onTriggered: emojiPicker.open()
        }

        MenuItem {
            text: qsTr("删除这条消息")
            onTriggered: root.deleteClicked(root.messageId)
        }

        MenuItem {
            enabled: root.isSelf && root.sendState === "failed"
            text: qsTr("重试发送")
            onTriggered: root.retryClicked(root.messageId)
        }

        MenuSeparator {}

        MenuItem {
            enabled: root.contentType !== "text" && !!root.attachmentUrl
            text: qsTr("外部打开附件")
            onTriggered: Qt.openUrlExternally(root.attachmentUrl)
        }
    }

    Popup {
        id: imagePreview

        parent: root.Window.contentItem
        modal: true
        focus: true
        padding: 16
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: Math.min((root.Window.width || Screen.width) * 0.82, 960)
        height: Math.min((root.Window.height || Screen.height) * 0.82, 760)
        anchors.centerIn: parent

        background: Rectangle {
            radius: 18
            color: "#ffffff"
            border.color: "#cfd6df"
        }

        contentItem: ColumnLayout {
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                Label {
                    Layout.fillWidth: true
                    color: root.textColor
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    text: root.attachmentName || qsTr("图片预览")
                    elide: Text.ElideRight
                }

                Button {
                    text: qsTr("外部打开")
                    onClicked: Qt.openUrlExternally(root.attachmentUrl)
                }

                ToolButton {
                    text: "✕"
                    onClicked: imagePreview.close()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#f4f6f9"
                radius: 14
                border.color: "#d7dce3"
                clip: true

                Item {
                    anchors.fill: parent
                    anchors.margins: 8

                    Image {
                        id: previewLarge
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectFit
                        source: imagePreview.visible && root.contentType === "image" && root.attachmentUrl ? root.attachmentUrl.toString() : ""
                        sourceSize.width: 1800
                        cache: false
                        asynchronous: true
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: previewLarge.status === Image.Loading
                        color: root.mutedTextColor
                        text: qsTr("图片加载中...")
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: previewLarge.status === Image.Error
                        color: root.mutedTextColor
                        text: qsTr("无法预览该图片")
                    }
                }
            }
        }
    }
}
