import Quickshell
import QtQuick
import Quickshell.Io
import qs.Services

Rectangle { 
    id: main
    height: 30
    width: 110
    radius: 7
    color: Theme.p.surface0
    property var isOpen: false
    property var isOpenState: 0.0
    property var fadeOutState: 0.0

    MouseArea {
        id: mouse 
        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            main.state = "centerOpen"
        }
        onExited: {
            main.state = ""
        }
    }
    // Main stuff (In closed bar states)
    Text {
        id: clock
        text: "20:00"
        property var textlen
        color: Theme.p.text
        anchors.centerIn: parent
        font.family: "CommitMono Nerd Font"
        font.pixelSize: 18
        font.weight: 550
        font.letterSpacing: 1.2
        opacity: 1-isOpenState
    }
    Process {
          id: dateProc
          command: ["date","+%H:%M"]
          running: true

          stdout: StdioCollector {
            onStreamFinished: clock.text = this.text
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: dateProc.running = true
    }

    // Open Stuff
    Rectangle {
        opacity: isOpenState
        anchors.fill: parent
        readonly property int marginWidth: 12
        anchors.topMargin: marginWidth
        anchors.leftMargin: marginWidth
        anchors.rightMargin: marginWidth
        anchors.bottomMargin: marginWidth
        color: Theme.p.surface1
        radius: 6
        Column {
            anchors.centerIn: parent
            Row {
            anchors.leftMargin: 6
            anchors.centerIn: parent
            spacing: 15
                Rectangle {
                    opacity: main.fadeOutState
                    implicitHeight: 60*fadeOutState
                    implicitWidth: 60*fadeOutState
                    radius: 6
                    color: Theme.p.surface2
                }
                Rectangle {
                    opacity: main.fadeOutState
                    implicitHeight: 60*fadeOutState
                    implicitWidth: 200*fadeOutState
                    radius: 6
                    color: Theme.p.surface2
                }
                Rectangle {
                    opacity: main.fadeOutState
                    implicitHeight: 60*fadeOutState
                    implicitWidth: 60*fadeOutState
                    radius:6
                    color: Theme.p.surface2
                }
            }

        }
        
    }

    states: [
        State {
            name: "hover"
            when: mouse.containsMouse
            PropertyChanges {
                target: main; isOpenState: 0.0; fadeOutState: 0.0; width: 120; color: Theme.p.surface1
            }
            
        },
        State {
            name: "centerOpen"
            PropertyChanges {
                target: main; isOpenState: 1.0; fadeOutState: 1.0; width: 400; height: 200; color: Theme.p.surface0;
            }
            
        }

    ]
    transitions: [
        Transition {
            from: "*"
            to: "centerOpen"
            SequentialAnimation {
                NumberAnimation {properties: "isOpenState"; duration: 25; easing.type: Easing.InOutCubic}
                ParallelAnimation {
                    NumberAnimation {properties: "fadeOutState"; duration: 250; easing.type: Easing.InOutCubic}

                    NumberAnimation { properties: "width, height"; duration: 250; easing.type: Easing.InOutCubic}
                    ColorAnimation { duration: 250 }
                }
            }
            
            
        },  
        Transition {
            from: "centerOpen"
            to: "*"
            SequentialAnimation {
                ParallelAnimation {
                    NumberAnimation { properties: "width, height"; duration: 250; easing.type: Easing.InOutCubic}
                    ColorAnimation { duration: 250 }
                    NumberAnimation {properties: "fadeOutState"; duration: 250; easing.type: Easing.InOutCubic}

                }
                NumberAnimation {properties: "isOpenState"; duration: 20; easing.type: Easing.InOutCubic}
            }
            
            
        },
        Transition {
            from: "*"
            to: "*"
            NumberAnimation { properties: "width"; duration: 175; easing.type: Easing.OutCubic}
            ColorAnimation { duration: 175 }
        }
        
    ]
}