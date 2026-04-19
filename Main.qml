import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    width: 1360
    height: 860
    visible: true
    title: qsTr("聊天页面演示")
    color: "#eef1f5"

    ChatPage {
        anchors.fill: parent
    }
}
