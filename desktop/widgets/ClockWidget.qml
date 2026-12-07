import QtQuick

// Real system time, refreshed every second.
Card {
    id: root
    property date now: new Date()

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Column {
        anchors.centerIn: parent
        spacing: 2
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                text: Qt.formatTime(root.now, "HH")
                font.family: root.theme.fontHead; font.pixelSize: 62; font.weight: Font.Medium
                color: Sys.prefs.clockColor === "accent" ? root.theme.text : root.theme.tone(Sys.prefs.clockColor)
            }
            Text {
                text: ":"
                font.family: root.theme.fontHead; font.pixelSize: 62; font.weight: Font.Medium
                color: root.theme.tone(Sys.prefs.clockColor)
                // The colon breathes with each second.
                opacity: root.now.getSeconds() % 2 === 0 || root.theme.reducedMotion ? 1 : 0.35
                Behavior on opacity { NumberAnimation { duration: root.theme.slide } }
            }
            Text {
                text: Qt.formatTime(root.now, "mm")
                font.family: root.theme.fontHead; font.pixelSize: 62; font.weight: Font.Medium
                color: root.theme.tone(Sys.prefs.clockColor)
            }
        }
        // A thin line fills across the minute.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 150; height: 3; radius: 2; color: root.theme.track
            Rectangle {
                height: parent.height; radius: 2; color: root.theme.accent
                width: parent.width * (root.now.getSeconds() + 1) / 60
                Behavior on width { NumberAnimation { duration: root.now.getSeconds() === 0 ? 0 : 1000; easing.type: Easing.Linear } }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "dddd, d MMMM yyyy")
            font.family: root.theme.fontUi; font.pixelSize: root.theme.textBody
            color: root.theme.textMuted
        }
    }
}
