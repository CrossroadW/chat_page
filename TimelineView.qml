import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property var currentRoom: ({})
    property var messages: []
    property int currentRoomIndex: 0
    property int roomCount: 0
    property bool compactMode: false
    property bool roomListVisible: false
    property string searchText: ""
    property int jumpToMessageId: -1
    property color cardColor: "#ffffff"
    property color cardRaisedColor: "#f1f3f6"
    property color borderColor: "#d7dce3"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property color accentColor: "#4f6b95"
    property color selfBubbleColor: "#dfe8f5"

    signal backRequested()
    signal draftChanged(string text)
    signal reactionToggled(int messageId, string emoji)
    signal replyRequested(var message)
    signal replyCleared()
    signal searchEdited(string text)
    signal sendRequested(string text)
    signal attachmentSelected(string kind, url fileUrl, string fileName)
    signal jumpRequested(int messageId)

    radius: 20
    color: cardColor
    border.color: borderColor
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: compactMode ? 12 : 16
        spacing: 12

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: compactMode ? 118 : 106
            radius: 18
            color: cardRaisedColor
            border.color: borderColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ToolButton {
                        visible: compactMode && !roomListVisible
                        text: qsTr("返回")
                        onClicked: root.backRequested()

                        background: Rectangle {
                            radius: 12
                            color: "white"
                            border.color: borderColor
                        }

                        contentItem: Label {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: textColor
                            font.pixelSize: 12
                            text: parent.text
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Label {
                            Layout.fillWidth: true
                            color: textColor
                            elide: Text.ElideRight
                            font.pixelSize: 21
                            font.weight: Font.DemiBold
                            text: currentRoom.title || "未命名会话"
                        }

                        Label {
                            Layout.fillWidth: true
                            color: mutedTextColor
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            text: currentRoom.topic || ""
                        }
                    }

                    Rectangle {
                        radius: 12
                        color: "#ffffff"
                        border.color: borderColor
                        implicitHeight: 32
                        implicitWidth: roomIndexText.implicitWidth + 18

                        Label {
                            id: roomIndexText
                            anchors.centerIn: parent
                            color: mutedTextColor
                            font.pixelSize: 12
                            text: qsTr("%1 / %2").arg(currentRoomIndex + 1).arg(roomCount)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 12
                        color: "#ffffff"
                        border.color: borderColor

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 8

                            Label {
                                text: qsTr("搜索")
                                color: mutedTextColor
                                font.pixelSize: 12
                            }

                            TextField {
                                id: searchField
                                Layout.fillWidth: true
                                background: null
                                color: textColor
                                placeholderText: qsTr("输入关键词筛选当前会话")
                                placeholderTextColor: mutedTextColor
                                text: root.searchText
                                onTextEdited: root.searchEdited(text)
                            }
                        }
                    }

                    Rectangle {
                        radius: 12
                        color: "#ffffff"
                        border.color: borderColor
                        implicitHeight: 40
                        implicitWidth: pinText.implicitWidth + 22

                        Label {
                            id: pinText
                            anchors.centerIn: parent
                            color: accentColor
                            font.pixelSize: 12
                            text: qsTr("当前会话")
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: currentRoom.pinned ? 40 : 0
            visible: !!currentRoom.pinned
            radius: 12
            color: cardRaisedColor
            border.color: borderColor

            Label {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                color: mutedTextColor
                elide: Text.ElideRight
                font.pixelSize: 12
                verticalAlignment: Text.AlignVCenter
                text: currentRoom.pinned || ""
            }
        }

        MessageView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 220
            borderColor: root.borderColor
            mutedTextColor: root.mutedTextColor
            selfBubbleColor: root.selfBubbleColor
            textColor: root.textColor
            messages: root.messages
            searchText: root.searchText
            jumpToMessageId: root.jumpToMessageId

            onJumpHandled: root.jumpRequested(-1)
            onReplySelected: message => root.replyRequested(message)
            onReactionSelected: (messageId, emoji) => root.reactionToggled(messageId, emoji)
            onRequestJumpToMessage: messageId => root.jumpRequested(messageId)
        }

        Label {
            Layout.fillWidth: true
            color: mutedTextColor
            font.pixelSize: 12
            text: currentRoom.typing || ""
            visible: !!currentRoom.typing
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: currentRoom.replyTo ? 56 : 0
            visible: !!currentRoom.replyTo
            radius: 12
            color: cardRaisedColor
            border.color: borderColor

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10

                Rectangle {
                    Layout.preferredWidth: 4
                    Layout.fillHeight: true
                    radius: 2
                    color: accentColor
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        Layout.fillWidth: true
                        color: textColor
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        text: qsTr("回复 %1").arg(currentRoom.replyTo ? currentRoom.replyTo.sender : "")
                    }

                    Label {
                        Layout.fillWidth: true
                        color: mutedTextColor
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        text: currentRoom.replyTo ? ((currentRoom.replyTo.text && currentRoom.replyTo.text.length > 0) ? currentRoom.replyTo.text : qsTr("[%1]").arg(currentRoom.replyTo.attachmentName || currentRoom.replyTo.contentType)) : ""
                    }
                }

                ToolButton {
                    text: "✕"
                    onClicked: root.replyCleared()
                }
            }
        }

        MessageInput {
            Layout.fillWidth: true
            Layout.minimumHeight: 124
            Layout.preferredHeight: 124
            borderColor: root.borderColor
            draft: currentRoom.draft || ""
            mutedTextColor: root.mutedTextColor
            textColor: root.textColor

            onAttachmentSelected: (kind, fileUrl, fileName) => root.attachmentSelected(kind, fileUrl, fileName)
            onDraftTextChanged: text => root.draftChanged(text)
            onSendPressed: text => root.sendRequested(text)
        }
    }

    onSearchTextChanged: {
        if (searchField.text !== searchText)
            searchField.text = searchText
    }
}
