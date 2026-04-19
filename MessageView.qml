import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property var messages: []
    property string searchText: ""
    property int jumpToMessageId: -1
    property int highlightedMessageId: -1
    property int returnMessageId: -1
    property color borderColor: "#d7dce3"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property color selfBubbleColor: "#dfe8f5"

    signal reactionSelected(int messageId, string emoji)
    signal replySelected(var message)
    signal requestJumpToMessage(int messageId)
    signal jumpHandled()

    implicitHeight: 320
    radius: 16
    color: "#fafbfc"
    border.color: borderColor
    border.width: 1

    function scrollToBottom() {
        if (listView.count > 0)
            listView.positionViewAtEnd()
    }

    function scrollToMessage(messageId) {
        for (var i = 0; i < messages.length; ++i) {
            if (messages[i].id === messageId) {
                listView.positionViewAtIndex(i, ListView.Center)
                highlightedMessageId = messageId
                highlightReset.restart()
                jumpHandled()
                return
            }
        }
        jumpHandled()
    }

    function jumpBack() {
        if (returnMessageId < 0)
            return
        scrollToMessage(returnMessageId)
        returnMessageId = -1
        returnButtonTimer.stop()
    }

    ListView {
        id: listView
        anchors.fill: parent
        anchors.margins: 12
        clip: true
        spacing: 8
        model: root.messages

        delegate: Column {
            required property var modelData
            width: listView.width
            spacing: 6

            Rectangle {
                visible: modelData.section && modelData.section.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 10
                color: "#eef1f5"
                height: 26
                width: sectionLabel.implicitWidth + 18

                Label {
                    id: sectionLabel
                    anchors.centerIn: parent
                    color: mutedTextColor
                    font.pixelSize: 11
                    text: modelData.section
                }
            }

            MessageBubble {
                width: parent.width
                attachmentName: modelData.attachmentName || ""
                attachmentUrl: modelData.attachmentUrl || ""
                contentType: modelData.contentType || "text"
                highlighted: root.highlightedMessageId === modelData.id
                messageId: modelData.id
                reactions: modelData.reactions || []
                isSelf: modelData.role === "self"
                isSystem: modelData.role === "system"
                metaText: modelData.meta
                mutedTextColor: root.mutedTextColor
                replyTo: modelData.replyTo || null
                selfBubbleColor: root.selfBubbleColor
                sender: modelData.sender
                text: modelData.text || ""
                textColor: root.textColor
                timeText: modelData.time

                onReactionChosen: (messageId, emoji) => root.reactionSelected(messageId, emoji)
                onReplyClicked: message => root.replySelected(message)
                onReplyJumpRequested: (fromMessageId, targetMessageId) => {
                    root.returnMessageId = fromMessageId
                    root.requestJumpToMessage(targetMessageId)
                    returnButtonTimer.restart()
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 8
        visible: root.messages.length === 0

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            color: textColor
            font.pixelSize: 16
            text: searchText ? qsTr("没有找到相关消息") : qsTr("当前还没有消息")
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            color: mutedTextColor
            font.pixelSize: 12
            text: searchText ? qsTr("换个关键词试试") : qsTr("发送一条消息开始演示")
        }
    }

    onMessagesChanged: Qt.callLater(scrollToBottom)
    onJumpToMessageIdChanged: {
        if (jumpToMessageId >= 0)
            Qt.callLater(function () { scrollToMessage(jumpToMessageId) })
    }
    Component.onCompleted: Qt.callLater(scrollToBottom)

    Timer {
        id: highlightReset
        interval: 1800
        repeat: false
        onTriggered: root.highlightedMessageId = -1
    }

    Timer {
        id: returnButtonTimer
        interval: 4500
        repeat: false
        onTriggered: root.returnMessageId = -1
    }

    Button {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 18
        visible: root.returnMessageId >= 0
        text: qsTr("返回原位置")
        z: 3
        onClicked: root.jumpBack()
    }
}
