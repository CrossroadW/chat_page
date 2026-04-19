import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property var messages: []
    property string searchText: ""
    property int jumpToMessageId: -1
    property int highlightedMessageId: -1
    property int scrollToBottomToken: 0
    property bool animateScroll: false
    property real returnContentY: 0
    property bool returnAvailable: false
    property color borderColor: "#d7dce3"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property color selfBubbleColor: "#dfe8f5"

    signal deleteSelected(int messageId)
    signal reactionSelected(int messageId, string emoji)
    signal retrySelected(int messageId)
    signal replySelected(var message)
    signal requestJumpToMessage(int messageId)
    signal jumpHandled()

    implicitHeight: 320
    radius: 16
    color: "#fafbfc"
    border.color: borderColor
    border.width: 1

    function bottomContentY() {
        return Math.max(listView.originY, listView.contentHeight - listView.height + listView.originY)
    }

    function scrollToBottom(animated) {
        if (messageModel.count <= 0)
            return

        animateScroll = !!animated
        listView.contentY = bottomContentY()
        if (animateScroll)
            animationResetTimer.restart()
    }

    function syncMessageModel() {
        var i
        var currentCount = messageModel.count
        var nextCount = messages.length

        if (nextCount === currentCount + 1) {
            var canAppend = true
            for (i = 0; i < currentCount; ++i) {
                if (messageModel.get(i).id !== messages[i].id) {
                    canAppend = false
                    break
                }
            }
            if (canAppend) {
                messageModel.append(messages[nextCount - 1])
                return
            }
        }

        var needsReset = currentCount !== nextCount
        if (!needsReset) {
            for (i = 0; i < nextCount; ++i) {
                if (messageModel.get(i).id !== messages[i].id) {
                    needsReset = true
                    break
                }
            }
        }

        if (needsReset) {
            messageModel.clear()
            for (i = 0; i < nextCount; ++i)
                messageModel.append(messages[i])
            return
        }

        for (i = 0; i < nextCount; ++i) {
            var nextMessage = messages[i]
            var currentMessage = messageModel.get(i)

            for (var key in nextMessage) {
                if (JSON.stringify(currentMessage[key]) !== JSON.stringify(nextMessage[key]))
                    messageModel.setProperty(i, key, nextMessage[key])
            }
        }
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
        listView.contentY = Math.max(listView.originY, Math.min(returnContentY, bottomContentY()))
        returnAvailable = false
        returnButtonTimer.stop()
    }

    ListView {
        id: listView
        anchors.fill: parent
        anchors.margins: 12
        clip: true
        spacing: 8
        model: messageModel
        boundsBehavior: Flickable.StopAtBounds

        Behavior on contentY {
            enabled: root.animateScroll && !listView.dragging && !listView.flicking
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        delegate: Column {
            width: listView.width
            spacing: 6

            Rectangle {
                visible: model.section && model.section.length > 0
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
                    text: model.section
                }
            }

            MessageBubble {
                width: parent.width
                attachmentName: model.attachmentName || ""
                attachmentUrl: model.attachmentUrl || ""
                contentType: model.contentType || "text"
                highlighted: root.highlightedMessageId === model.id
                messageId: model.id
                reactions: model.reactions || []
                sendState: model.sendState || "sent"
                isSelf: model.role === "self"
                isSystem: model.role === "system"
                metaText: model.meta
                mutedTextColor: root.mutedTextColor
                replyTo: model.replyTo || null
                selfBubbleColor: root.selfBubbleColor
                sender: model.sender
                text: model.text || ""
                textColor: root.textColor
                timeText: model.time

                onDeleteClicked: messageId => root.deleteSelected(messageId)
                onReactionChosen: (messageId, emoji) => root.reactionSelected(messageId, emoji)
                onRetryClicked: messageId => root.retrySelected(messageId)
                onReplyClicked: message => root.replySelected(message)
                onReplyJumpRequested: (fromMessageId, targetMessageId) => {
                    root.returnContentY = listView.contentY
                    root.returnAvailable = true
                    returnButtonTimer.restart()
                    root.requestJumpToMessage(targetMessageId)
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

    onJumpToMessageIdChanged: {
        if (jumpToMessageId >= 0)
            Qt.callLater(function () { scrollToMessage(jumpToMessageId) })
    }
    onMessagesChanged: syncMessageModel()
    onScrollToBottomTokenChanged: Qt.callLater(function () { scrollToBottom(true) })
    Component.onCompleted: syncMessageModel()

    Timer {
        id: highlightReset
        interval: 1800
        repeat: false
        onTriggered: root.highlightedMessageId = -1
    }

    Timer {
        id: animationResetTimer
        interval: 220
        repeat: false
        onTriggered: root.animateScroll = false
    }

    ListModel {
        id: messageModel
        dynamicRoles: true
    }

    Button {
        id: returnButton
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 18
        visible: opacity > 0
        enabled: returnAvailable
        opacity: returnAvailable ? 1 : 0
        scale: returnAvailable ? 1 : 0.96
        text: qsTr("跳回原位置")
        z: 2
        onClicked: root.jumpBack()

        background: Rectangle {
            radius: 14
            color: returnButton.hovered ? "#f4f6f9" : "#ffffff"
            border.color: "#d7dce3"
            border.width: 1
        }

        contentItem: RowLayout {
            spacing: 6

            Label {
                color: root.mutedTextColor
                font.pixelSize: 12
                text: "↩"
            }

            Label {
                color: root.textColor
                font.pixelSize: 12
                font.weight: Font.Medium
                text: returnButton.text
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    Timer {
        id: returnButtonTimer
        interval: 4500
        repeat: false
        onTriggered: root.returnAvailable = false
    }

}
