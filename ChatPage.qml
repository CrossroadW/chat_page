import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: chatPage

    property color windowColor: "#eef1f5"
    property color sidebarColor: "#f7f8fa"
    property color panelColor: "#ffffff"
    property color subtleColor: "#f1f3f6"
    property color borderColor: "#d7dce3"
    property color accentColor: "#4f6b95"
    property color selfBubbleColor: "#dfe8f5"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property bool compactMode: width < 920
    property bool roomListVisible: !compactMode
    property string searchText: ""
    property int currentRoomIndex: 0
    property int nextMessageId: 12
    property int jumpToMessageId: -1
    property int scrollToBottomToken: 0
    property var currentRoom: ({})
    property var currentMessages: []
    property var pendingSendCompletions: []
    property var pendingAutoReplies: []

    property var roomsData: [
        {
            title: "产品讨论组",
            subtitle: "聊天页独立 demo 联调",
            topic: "从 Nheko 提炼出来的聊天主界面，先做成可独立演示、可继续接后端的数据壳。",
            accent: "#4f6b95",
            unread: 0,
            status: "5 人在线",
            pinned: "置顶：先保证 demo 可用，再逐步替换成真实数据模型。",
            draft: "",
            replyTo: null,
            typing: "小林正在输入...",
            autoReplySender: "小林",
            autoReplyMeta: "产品",
            autoReplies: [
                "收到，我这边看到了，当前这版已经接近可演示状态。",
                "我建议下一步优先接上真实消息列表和房间切换接口。",
                "现在这个版本做结构验证没问题，作为展示 demo 也更稳了。"
            ],
            messages: [
                { id: 1, section: "今天", sender: "小林", role: "other", time: "09:10", meta: "产品", text: "我们先把聊天页面单独拆出来，要求能直接运行，不依赖原项目的 Matrix 逻辑。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [{ emoji: "👍", count: 2, mine: false }, { emoji: "🔥", count: 1, mine: false }] },
                { id: 2, section: "", sender: "你", role: "self", time: "09:12", meta: "方案", text: "可以，先保留房间列表、顶部会话栏、消息流和输入区，先做成一个完整的演示页面。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [{ emoji: "✅", count: 1, mine: false }] },
                { id: 3, section: "", sender: "阿周", role: "other", time: "09:15", meta: "开发", text: "那就用本地数据源先跑起来，发送、搜索、切换房间这些交互至少都要通。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [{ emoji: "👏", count: 1, mine: true }] },
                { id: 4, section: "", sender: "你", role: "self", time: "09:18", meta: "确认", text: "没问题，这样后续接 C++ 模型或者 websocket 也比较顺手。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: { id: 1, sender: "小林", text: "我们先把聊天页面单独拆出来，要求能直接运行，不依赖原项目的 Matrix 逻辑。", contentType: "text", attachmentName: "" }, reactions: [] }
            ]
        },
        {
            title: "前端评审",
            subtitle: "界面细节确认",
            topic: "这个 demo 不追求花哨，重点是清晰、稳定、能拿来继续开发。",
            accent: "#667085",
            unread: 2,
            status: "2 条未读",
            pinned: "置顶：颜色尽量克制，中文内容优先。",
            draft: "",
            replyTo: null,
            typing: "",
            autoReplySender: "美术",
            autoReplyMeta: "视觉",
            autoReplies: [
                "现在的配色方向更稳了，适合企业内部工具。",
                "我建议继续压低饱和度，不要出现太跳的强调色。"
            ],
            messages: [
                { id: 5, section: "昨天", sender: "美术", role: "other", time: "20:14", meta: "视觉", text: "聊天气泡和房间列表都可以再收一点，不要太像概念稿。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [{ emoji: "👀", count: 2, mine: false }] },
                { id: 6, section: "", sender: "你", role: "self", time: "20:16", meta: "反馈", text: "同意，最终要的是一个能接业务的页面，而不是一次性展示稿。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [] },
                { id: 7, section: "", sender: "测试", role: "system", time: "20:20", meta: "记录", text: "建议保留搜索、发送、切换房间、移动端返回这几项基础演示能力。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [{ emoji: "💯", count: 1, mine: false }] }
            ]
        },
        {
            title: "接入计划",
            subtitle: "下一步开发安排",
            topic: "等 demo 稳定后，把假数据替换成真实会话模型和消息模型。",
            accent: "#7b8794",
            unread: 0,
            status: "准备中",
            pinned: "置顶：后续优先接消息模型和房间列表模型。",
            draft: "",
            replyTo: null,
            typing: "",
            autoReplySender: "系统助手",
            autoReplyMeta: "提示",
            autoReplies: [
                "后续可以考虑把输入框状态单独做成可复用组件。",
                "如果要接网络层，建议先定义统一的房间和消息字段。"
            ],
            messages: [
                { id: 8, section: "今天", sender: "系统助手", role: "system", time: "10:00", meta: "说明", text: "当前 demo 已移除原项目中的加密、媒体、权限、通话等复杂功能，仅保留聊天主页面骨架。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [] },
                { id: 9, section: "", sender: "你", role: "self", time: "10:03", meta: "计划", text: "后面只要把 roomsData 替换成外部模型，这套界面就可以继续沿用。", contentType: "text", attachmentName: "", attachmentUrl: "", replyTo: null, reactions: [{ emoji: "👍", count: 1, mine: true }] }
            ]
        }
    ]

    function currentTimeText() {
        var now = new Date()
        return String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0")
    }

    function refreshCurrentRoomData() {
        if (!roomsData.length || currentRoomIndex < 0 || currentRoomIndex >= roomsData.length) {
            currentRoom = ({})
            currentMessages = []
            return
        }

        var room = roomsData[currentRoomIndex]
        var messages = room.messages || []
        currentRoom = room

        if (!searchText) {
            currentMessages = messages
            return
        }

        var lowered = searchText.toLowerCase()
        currentMessages = messages.filter(function (message) {
            return (message.text || "").toLowerCase().indexOf(lowered) !== -1
                || (message.sender || "").toLowerCase().indexOf(lowered) !== -1
                || (message.meta || "").toLowerCase().indexOf(lowered) !== -1
                || (message.attachmentName || "").toLowerCase().indexOf(lowered) !== -1
                || (message.reactions || []).some(function (reaction) { return reaction.emoji.indexOf(lowered) !== -1 })
        })
    }

    function replaceRoom(index, room) {
        var rooms = roomsData.slice()
        rooms[index] = room
        roomsData = rooms
    }

    function updateMessageInCurrentRoom(messageId, updater) {
        if (!roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        var messages = (room.messages || []).slice()

        for (var i = 0; i < messages.length; ++i) {
            if (messages[i].id !== messageId)
                continue

            var updated = Object.assign({}, messages[i])
            updater(updated)
            messages[i] = updated
            room.messages = messages
            replaceRoom(currentRoomIndex, room)
            return
        }
    }

    function selectRoom(index) {
        if (index < 0 || index >= roomsData.length)
            return

        currentRoomIndex = index
        var room = Object.assign({}, roomsData[index])
        room.unread = 0
        replaceRoom(index, room)

        if (compactMode)
            roomListVisible = false
    }

    function updateDraft(text) {
        if (!roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        room.draft = text
        replaceRoom(currentRoomIndex, room)
    }

    function setReplyTarget(message) {
        if (!roomsData.length || !message)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        room.replyTo = {
            id: message.id,
            sender: message.sender || "",
            text: message.text || "",
            contentType: message.contentType || "text",
            attachmentName: message.attachmentName || ""
        }
        replaceRoom(currentRoomIndex, room)
    }

    function clearReplyTarget() {
        if (!roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        room.replyTo = null
        replaceRoom(currentRoomIndex, room)
    }

    function deleteMessage(messageId) {
        if (!roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        var messages = []
        var oldMessages = room.messages || []

        for (var i = 0; i < oldMessages.length; ++i) {
            if (oldMessages[i].id !== messageId)
                messages.push(oldMessages[i])
        }

        room.messages = messages

        if (room.replyTo && room.replyTo.id === messageId)
            room.replyTo = null

        if (messages.length > 0) {
            var last = messages[messages.length - 1]
            room.subtitle = last.attachmentName || last.text || room.subtitle
        } else {
            room.subtitle = qsTr("暂无消息")
        }

        replaceRoom(currentRoomIndex, room)
    }

    function jumpToMessage(messageId) {
        jumpToMessageId = messageId
    }

    function requestScrollToBottom(roomIndex) {
        if (roomIndex === currentRoomIndex)
            scrollToBottomToken += 1
    }

    function appendMessage(roomIndex, sender, role, meta, text, contentType, attachmentName, attachmentUrl, replyTo, sendState) {
        if (roomIndex < 0 || roomIndex >= roomsData.length)
            return

        var room = Object.assign({}, roomsData[roomIndex])
        var messages = room.messages.slice()
        messages.push({
            id: nextMessageId++,
            section: "",
            sender: sender,
            role: role,
            time: currentTimeText(),
            meta: meta,
            text: text,
            contentType: contentType || "text",
            attachmentName: attachmentName || "",
            attachmentUrl: attachmentUrl || "",
            replyTo: replyTo || null,
            sendState: sendState || "sent",
            reactions: []
        })
        room.messages = messages
        room.subtitle = attachmentName || text

        if (roomIndex !== currentRoomIndex)
            room.unread = (room.unread || 0) + 1

        replaceRoom(roomIndex, room)
    }

    function shouldFailOutgoing(text, attachmentName) {
        return (text || "").indexOf("!fail") === 0 || (attachmentName || "").toLowerCase().indexOf("fail") !== -1
    }

    function finalizeSendState(messageId, failed) {
        updateMessageInCurrentRoom(messageId, function (message) {
            message.sendState = failed ? "failed" : "sent"
        })
    }

    function scheduleSendCompletion(messageId, failed) {
        var jobs = pendingSendCompletions.slice()
        jobs.push({
            messageId: messageId,
            failed: failed,
            dueAt: Date.now() + 850
        })
        pendingSendCompletions = jobs
        sendCompletionTimer.start()
    }

    function sendAttachment(kind, fileUrl, fileName) {
        if (!roomsData.length || !fileUrl)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        var meta = kind === "image" ? "图片" : (kind === "video" ? "视频" : "文件")
        var replyTo = room.replyTo || null
        room.replyTo = null
        replaceRoom(currentRoomIndex, room)
        var messageId = nextMessageId
        appendMessage(currentRoomIndex, "你", "self", meta, "", kind, fileName, fileUrl, replyTo, "sending")
        requestScrollToBottom(currentRoomIndex)
        scheduleSendCompletion(messageId, shouldFailOutgoing("", fileName))
    }

    function toggleReaction(messageId, emoji) {
        if (!roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        var messages = room.messages.slice()

        for (var i = 0; i < messages.length; ++i) {
            if (messages[i].id !== messageId)
                continue

            var message = Object.assign({}, messages[i])
            var reactions = (message.reactions || []).slice()
            var found = false

            for (var j = 0; j < reactions.length; ++j) {
                if (reactions[j].emoji !== emoji)
                    continue

                found = true
                var reaction = Object.assign({}, reactions[j])
                if (reaction.mine) {
                    reaction.count = Math.max(0, reaction.count - 1)
                    reaction.mine = false
                    if (reaction.count === 0)
                        reactions.splice(j, 1)
                    else
                        reactions[j] = reaction
                } else {
                    reaction.count += 1
                    reaction.mine = true
                    reactions[j] = reaction
                }
                break
            }

            if (!found)
                reactions.push({ emoji: emoji, count: 1, mine: true })

            message.reactions = reactions
            messages[i] = message
            room.messages = messages
            replaceRoom(currentRoomIndex, room)
            return
        }
    }

    function sendMessage(text) {
        if (!text || !text.trim() || !roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        var replyTo = room.replyTo || null
        room.draft = ""
        room.typing = ""
        room.replyTo = null
        replaceRoom(currentRoomIndex, room)

        var shouldFail = shouldFailOutgoing(text.trim(), "")
        appendMessage(currentRoomIndex, "你", "self", "发送", text.trim(), "text", "", "", replyTo)
        var messageId = nextMessageId - 1
        requestScrollToBottom(currentRoomIndex)
        updateMessageInCurrentRoom(messageId, function (message) {
            message.sendState = "sending"
        })
        scheduleSendCompletion(messageId, shouldFail)
        if (!shouldFail)
            scheduleAutoReplies()
    }

    function retryMessage(messageId) {
        updateMessageInCurrentRoom(messageId, function (message) {
            message.sendState = "sending"
        })
        scheduleSendCompletion(messageId, false)
    }

    function scheduleAutoReplies() {
        if (!roomsData.length)
            return

        var room = roomsData[currentRoomIndex]
        var replies = room.autoReplies || []
        if (!replies.length)
            return

        var burstCount = Math.min(replies.length, 2 + Math.floor(Math.random() * 2))
        var queue = []

        for (var i = 0; i < burstCount; ++i)
            queue.push(replies[Math.floor(Math.random() * replies.length)])

        pendingAutoReplies = queue
        triggerTyping()
        autoReplyTimer.interval = 1200
        autoReplyTimer.restart()
    }

    function sendDemoReply() {
        if (!roomsData.length)
            return

        var room = roomsData[currentRoomIndex]
        if (!pendingAutoReplies.length)
            return

        var queue = pendingAutoReplies.slice()
        var reply = queue.shift()
        pendingAutoReplies = queue
        appendMessage(currentRoomIndex, room.autoReplySender || "助手", "other", room.autoReplyMeta || "回复", reply, "text", "", "", null, "sent")

        var updatedRoom = Object.assign({}, roomsData[currentRoomIndex])
        updatedRoom.typing = pendingAutoReplies.length > 0 ? (updatedRoom.autoReplySender || "对方") + "正在输入..." : ""
        replaceRoom(currentRoomIndex, updatedRoom)

        if (pendingAutoReplies.length > 0) {
            autoReplyTimer.interval = 1400 + Math.floor(Math.random() * 1100)
            autoReplyTimer.restart()
        }
    }

    function triggerTyping() {
        if (!roomsData.length)
            return

        var room = Object.assign({}, roomsData[currentRoomIndex])
        room.typing = (room.autoReplySender || "对方") + "正在输入..."
        replaceRoom(currentRoomIndex, room)
    }

    onCompactModeChanged: roomListVisible = !compactMode
    onRoomsDataChanged: refreshCurrentRoomData()
    onCurrentRoomIndexChanged: refreshCurrentRoomData()
    onSearchTextChanged: refreshCurrentRoomData()
    Component.onCompleted: refreshCurrentRoomData()

    Timer {
        id: autoReplyTimer
        interval: 900
        repeat: false
        onTriggered: chatPage.sendDemoReply()
    }

    Timer {
        id: typingTimer
        interval: 450
        repeat: false
        onTriggered: chatPage.triggerTyping()
    }

    Timer {
        id: sendCompletionTimer
        interval: 100
        repeat: true
        running: false
        onTriggered: {
            var now = Date.now()
            var pending = []

            for (var i = 0; i < chatPage.pendingSendCompletions.length; ++i) {
                var job = chatPage.pendingSendCompletions[i]
                if (job.dueAt <= now)
                    chatPage.finalizeSendState(job.messageId, job.failed)
                else
                    pending.push(job)
            }

            chatPage.pendingSendCompletions = pending
            if (pending.length === 0)
                stop()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: windowColor
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: compactMode ? 12 : 18
        spacing: 14

        RoomListPane {
            Layout.fillHeight: true
            Layout.preferredWidth: compactMode ? parent.width : 320
            accentColor: chatPage.accentColor
            borderColor: chatPage.borderColor
            cardColor: chatPage.sidebarColor
            compactMode: chatPage.compactMode
            currentRoomIndex: chatPage.currentRoomIndex
            mutedTextColor: chatPage.mutedTextColor
            rooms: chatPage.roomsData
            textColor: chatPage.textColor
            visible: chatPage.roomListVisible

            onRoomSelected: index => chatPage.selectRoom(index)
        }

        TimelineView {
            id: timelineView
            Layout.fillHeight: true
            Layout.fillWidth: true
            visible: !chatPage.compactMode || !chatPage.roomListVisible
            accentColor: chatPage.accentColor
            borderColor: chatPage.borderColor
            cardColor: chatPage.panelColor
            cardRaisedColor: chatPage.subtleColor
            compactMode: chatPage.compactMode
            currentRoomIndex: chatPage.currentRoomIndex
            messages: chatPage.currentMessages
            mutedTextColor: chatPage.mutedTextColor
            pinnedText: chatPage.currentRoom.pinned || ""
            replyTarget: chatPage.currentRoom.replyTo || null
            roomTitle: chatPage.currentRoom.title || ""
            roomTopic: chatPage.currentRoom.topic || ""
            roomCount: chatPage.roomsData.length
            roomListVisible: chatPage.roomListVisible
            searchText: chatPage.searchText
            selfBubbleColor: chatPage.selfBubbleColor
            scrollToBottomToken: chatPage.scrollToBottomToken
            textColor: chatPage.textColor
            typingText: chatPage.currentRoom.typing || ""

            onAttachmentSelected: (kind, fileUrl, fileName) => chatPage.sendAttachment(kind, fileUrl, fileName)
            onBackRequested: chatPage.roomListVisible = true
            onDeleteRequested: messageId => chatPage.deleteMessage(messageId)
            onJumpRequested: messageId => chatPage.jumpToMessage(messageId)
            onReplyRequested: message => chatPage.setReplyTarget(message)
            onReplyCleared: chatPage.clearReplyTarget()
            onRetryRequested: messageId => chatPage.retryMessage(messageId)
            onDraftChanged: text => chatPage.updateDraft(text)
            onReactionToggled: (messageId, emoji) => chatPage.toggleReaction(messageId, emoji)
            onSearchEdited: text => chatPage.searchText = text
            onSendRequested: text => {
                chatPage.sendMessage(text)
                typingTimer.restart()
            }

            jumpToMessageId: chatPage.jumpToMessageId

            Component.onCompleted: timelineView.updateDraftText(chatPage.currentRoom.draft || "")
            Connections {
                target: chatPage
                function onCurrentRoomChanged() {
                    timelineView.updateDraftText(chatPage.currentRoom.draft || "")
                }
                function onRoomsDataChanged() {
                    timelineView.updateDraftText(chatPage.currentRoom.draft || "")
                }
            }
        }
    }
}
