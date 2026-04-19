import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root

    property var rooms: []
    property int currentRoomIndex: 0
    property bool compactMode: false
    property color cardColor: "#f7f8fa"
    property color borderColor: "#d7dce3"
    property color textColor: "#20242a"
    property color mutedTextColor: "#6e7781"
    property color accentColor: "#4f6b95"

    signal roomSelected(int index)

    radius: 20
    color: cardColor
    border.color: borderColor
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            Label {
                text: qsTr("会话列表")
                color: textColor
                font.pixelSize: 24
                font.weight: Font.DemiBold
            }

            Label {
                text: compactMode ? qsTr("移动端房间切换") : qsTr("独立聊天页演示")
                color: mutedTextColor
                font.pixelSize: 12
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            radius: 14
            color: "#ffffff"
            border.color: borderColor

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12

                Label {
                    text: qsTr("共 %1 个房间").arg(rooms.length)
                    color: textColor
                    font.pixelSize: 13
                }

                Item { Layout.fillWidth: true }

                Label {
                    text: qsTr("Demo")
                    color: accentColor
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }
        }

        ListView {
            id: roomList
            Layout.fillHeight: true
            Layout.fillWidth: true
            clip: true
            spacing: 8
            model: rooms

            delegate: Rectangle {
                required property int index
                required property var modelData

                width: roomList.width
                height: 86
                radius: 16
                color: index === currentRoomIndex ? "#eef3f9" : "#ffffff"
                border.color: index === currentRoomIndex ? accentColor : borderColor
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Rectangle {
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredHeight: 42
                        Layout.preferredWidth: 42
                        radius: 14
                        color: "#e8edf4"

                        Label {
                            anchors.centerIn: parent
                            color: textColor
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            text: modelData.title.charAt(0)
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        RowLayout {
                            Layout.fillWidth: true

                            Label {
                                Layout.fillWidth: true
                                color: textColor
                                elide: Text.ElideRight
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                text: modelData.title
                            }

                            Rectangle {
                                visible: modelData.unread > 0
                                radius: 9
                                color: accentColor
                                implicitHeight: 18
                                implicitWidth: Math.max(18, unreadText.implicitWidth + 10)

                                Label {
                                    id: unreadText
                                    anchors.centerIn: parent
                                    color: "white"
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    text: modelData.unread
                                }
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            color: mutedTextColor
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            text: modelData.subtitle
                        }

                        Label {
                            Layout.fillWidth: true
                            color: mutedTextColor
                            elide: Text.ElideRight
                            font.pixelSize: 11
                            text: modelData.status
                        }
                    }
                }

                TapHandler {
                    onTapped: root.roomSelected(index)
                }
            }
        }
    }
}
