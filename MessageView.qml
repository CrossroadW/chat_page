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
    property int scrollToBottomToken: 0
    property bool atBottom: true
    property int firstUnreadMessageId: -1
    property int pendingNewMessageCount: 0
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

    function scrollToBottom() {
        if (listView.count <= 0)
            return

        listView.positionViewAtIndex(listView.count - 1, ListView.End)
        listView.contentY = Math.max(listView.originY, listView.contentHeight - listView.height + listView.originY)
        updateViewportState()
    }

    function ensureLatestVisible() {
        scrollToBottom()
        followBottomTicks = 6
        followBottomTimer.restart()
    }

    function distanceFromBottom() {
        return Math.max(0, listView.contentHeight - (listView.contentY - listView.originY + listView.height))
    }

    function updateViewportState() {
        var isAtBottom = listView.count === 0 || distanceFromBottom() <= 24
        if (atBottom !== isAtBottom)
            atBottom = isAtBottom

        if (isAtBottom)
            clearUnreadState()
    }

    function clearUnreadState() {
        pendingNewMessageCount = 0
        firstUnreadMessageId = -1
    }

    function handleMessagesChanged() {
        if (searchText) {
            clearUnreadState()
            lastKnownCount = messages.length
            Qt.callLater(ensureLatestVisible)
            return
        }

        var count = messages.length
        var lastMessage = count > 0 ? messages[count - 1] : null
        var appended = count > lastKnownCount
        var appendedCount = appended ? count - lastKnownCount : 0
        var shouldStickBottom = followBottomTicks > 0 || atBottom || (lastMessage && lastMessage.role === "self")

        if (appended && !shouldStickBottom && lastMessage && lastMessage.role !== "self") {
            pendingNewMessageCount += appendedCount
            if (firstUnreadMessageId < 0 && lastKnownCount < messages.length)
                firstUnreadMessageId = messages[lastKnownCount].id
        } else if (shouldStickBottom) {
            Qt.callLater(ensureLatestVisible)
        }

        lastKnownCount = count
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

        onCountChanged: {
            if (root.followBottomTicks > 0)
                root.scrollToBottom()
            root.updateViewportState()
        }

        onContentHeightChanged: {
            if (root.followBottomTicks > 0)
                root.scrollToBottom()
            root.updateViewportState()
        }

        onContentYChanged: root.updateViewportState()
        onMovementEnded: root.updateViewportState()

        delegate: Column {
            required property var modelData
            width: listView.width
            spacing: 6

            Rectangle {
                visible: !root.searchText && root.firstUnreadMessageId === modelData.id
                width: parent.width
                height: visible ? 30 : 0
                color: "transparent"

                RowLayout {
                    anchors.fill: parent
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#d7dce3"
                    }

                    Label {
                        color: root.mutedTextColor
                        font.pixelSize: 11
                        text: qsTr("以下是新消息")
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#d7dce3"
                    }
                }
            }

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
                sendState: modelData.sendState || "sent"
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

                onDeleteClicked: messageId => root.deleteSelected(messageId)
                onReactionChosen: (messageId, emoji) => root.reactionSelected(messageId, emoji)
                onRetryClicked: messageId => root.retrySelected(messageId)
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

    property int followBottomTicks: 0
    property int lastKnownCount: messages.length

    onMessagesChanged: handleMessagesChanged()
    onScrollToBottomTokenChanged: {
        Qt.callLater(ensureLatestVisible)
    }
    onJumpToMessageIdChanged: {
        if (jumpToMessageId >= 0)
            Qt.callLater(function () { scrollToMessage(jumpToMessageId) })
    }
    Component.onCompleted: Qt.callLater(scrollToBottom)
    onSearchTextChanged: {
        clearUnreadState()
        lastKnownCount = messages.length
    }
    onAtBottomChanged: {
        if (atBottom)
            clearUnreadState()
    }

    Timer {
        id: highlightReset
        interval: 1800
        repeat: false
        onTriggered: root.highlightedMessageId = -1
    }

    Timer {
        id: followBottomTimer
        interval: 80
        repeat: true
        running: false
        onTriggered: {
            root.scrollToBottom()
            root.followBottomTicks -= 1
            if (root.followBottomTicks <= 0)
                stop()
        }
    }

    Timer {
        id: returnButtonTimer
        interval: 4500
        repeat: false
        onTriggered: root.returnMessageId = -1
    }

    Column {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 18
        spacing: 8
        z: 3

        Button {
            visible: !root.searchText && !root.atBottom
            text: root.pendingNewMessageCount > 0 ? qsTr("有 %1 条新消息").arg(root.pendingNewMessageCount) : qsTr("跳到底部")
            onClicked: root.ensureLatestVisible()
        }

        Button {
            visible: root.returnMessageId >= 0
            text: qsTr("返回原位置")
            onClicked: root.jumpBack()
        }
    }
}
