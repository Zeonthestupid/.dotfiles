import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Services
import qs.Components
import Quickshell.Services.UPower
Rectangle {
    id: main
    height: 30
    width: 30
    radius: 6
    anchors.topMargin:0
    color: Theme.p.surface0
    property var isOpenState: 0.0
    property var isOpen: false
    property var fadeOutState: 0.0


    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property real currentVol: audio ? Math.max(0, Math.min(1,audio.volume)) : 0.0

    readonly property var battery: UPower.displayDevice
    readonly property real batteryPercent: battery ? battery.percentage : 0
    readonly property real batteryArc: batteryPercent * 360
    property bool isMuted: audio ? audio.muted : false
    property real currentBrightness: 0.5

    PwObjectTracker {
        objects: main.sink ? [main.sink] : []
    }
    state: "centerOpen"
    Row {
        spacing: 0
        anchors.fill: parent
        Text {
            color: Theme.p.red
            text:"\uf011"
            font.family: "CommitMono Nerd Font"
            font.pixelSize: 16
            font.weight: 800
            opacity: 1-isOpenState
            anchors.centerIn : parent
        }

    }
    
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
    Process {
        id: brightnessRead
        command: ["brightnessctl", "-m"]
        running: main.isOpen
        onStarted: {
            if (brightnessRead.running)
                brightnessRead.readAgain = true;
            else
                brightnessRead.running = true;
        }

        // set if a change arrives while a read is still running
        property bool readAgain: false

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(",");
                if (parts.length >= 5) {
                    main.currentBrightness =
                        parseFloat(parts[3].replace("%", "")) / 100;
                }
            }
        }

        onExited: {
            if (readAgain) {
                readAgain = false;
                Qt.callLater(() => brightnessRead.running = true);
            }
        }
    }



    Process {
        id: brightnessMonitor
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        running: main.isOpen

        stdout: SplitParser {
            onRead: line => {
                if (!line.includes("(backlight)"))
                    return;

                if (brightnessRead.running)
                    brightnessRead.readAgain = true;
                else
                    brightnessRead.running = true;
            }
        }
    }

    Process {
        id: brightnessWrite
    }
    
    Item {
        anchors.fill: parent
        id: openContainer
        opacity: fadeOutState
        visible: isOpen

        Column { // MAIN COLUMN
            anchors.centerIn: parent
            spacing: 30

            // The sliders (Brightness // Volume)
            

            Item {
            width: parent.width
            height: 220

                Canvas {
                    anchors.fill: parent

                    
                    property real lineWidth: 20
                    property real arcRadius: 100
                    property real level: main.batteryPercent
                    

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()

                        ctx.beginPath()
                        ctx.arc(
                            width / 2,
                            height / 2,
                            arcRadius,
                            -Math.PI / 2,
                            -Math.PI / 2 + (level * 2 * Math.PI),
                            false
                        )

                        ctx.lineWidth = lineWidth
                        ctx.strokeStyle = Theme.p.green
                        ctx.lineCap = "round"
                        ctx.stroke()
                    }
                }
                Column {
                    spacing: -10
                    anchors.centerIn: parent
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: (main.batteryPercent*100) + "%"
                        color: "white"
                        font.family: Theme.font
                        font.weight: 800
                        font.pixelSize: 50
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "not charging"
                        color: "white"
                        font.family: Theme.font
                        font.weight: 400
                        font.pixelSize: 14
                    }
                }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter

                property int padding: 16
                width: sliders.implicitWidth + padding * 2
                height: sliders.implicitHeight

                color: "transparent"
                border.color: Theme.p.surface2
                border.width: 2
                radius: 12

                Column {
                    id: sliders
                    anchors.centerIn: parent
                    spacing: -10
            
                    Row {
                        spacing: 13
                        anchors.horizontalCenter: parent.horizontalCenter
                        Text {
                            text: {
                                if (main.isMuted) return "󰝟";
                                if (main.currentVol < 0.33) return "󰕿";
                                if (main.currentVol < 0.66) return "󰖀";
                                return "󰕾";
                            }
                            width: 22
                            horizontalAlignment: Text.AlignHCenter
                            color: Theme.p.text
                            font.pixelSize: 18
                            font.weight: 800
                            font.family: Theme.font
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        NewSlider {
                        id: volume

                        trackColor: Theme.p.surface2
                        fillColor: Theme.p.green
                        handleColor: Theme.p.green
                        implicitHeight: 50
                        implicitWidth: 220
                        trackWidth: 220
                        trackHeight: 20
                        trackRadius: 20/2
                        knobWidth: 20
                        knobHeight: 20
                        knobRadius: knobWidth/2
                        knobText: main.isMuted ? "\ueb24" : "\ueb75"
                        Binding on value {
                            when: !volume.dragging
                            value: main.currentVol
                            restoreMode: Binding.RestoreNone
                        }

                        onMoved: (newValue) => {
                            if (main.audio) {
                                main.audio.volume = newValue
                            }
                        }
                        onToggle: (tstate) => {
                            if (main.audio) {
                                main.audio.muted = tstate
                            }
                        }

                    }
                    

                    }            
                    
                    Row {
                        spacing: 13
                        anchors.horizontalCenter: parent.horizontalCenter
                        Text {
                            text: {
                                if (main.currentBrightness < 0.15) return "󰃞";
                                if (main.currentBrightness < 0.45) return "󰃟";
                                return "󰃠";
                            }
                            width: 22
                            horizontalAlignment: Text.AlignHCenter
                            color: Theme.p.text
                            font.pixelSize: 15
                            font.weight: 800
                            font.family: Theme.font
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        NewSlider {
                            id: brightness

                            implicitHeight: 50
                            implicitWidth: 220
                            trackWidth: 220
                            trackHeight: 20
                            trackRadius: 20/2
                            knobWidth: 20
                            knobHeight: 20
                            knobRadius: knobWidth/2
                            from: 0.01

                            trackColor: Theme.p.surface2
                            fillColor: Theme.p.red
                            handleColor: Theme.p.red
                            anchors.verticalCenter: parent.verticalCenter

                            knobText: "\uf185"

                            Binding on value {
                                when: !brightness.dragging
                                value: main.currentBrightness
                                restoreMode: Binding.RestoreNone
                            }

                            onMoved: (newValue) => {
                                main.currentBrightness = newValue

                                brightnessWrite.exec({
                                    command: [
                                        "brightnessctl",
                                        "set",
                                        Math.round(newValue * 100) + "%"
                                    ]
                                })
                            }
                        }
                    }
                }

                
            }

            // The power profiles btns!
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                id: profilebtn
                spacing: 0

                property int buttonWidth: 80
                property int buttonHeight: 34
                property int outerRadius: 12

                readonly property var profiles: {
                    const list = [
                        { profile: PowerProfile.PowerSaver, icon: "\uf06c", accent: Theme.p.green },
                        { profile: PowerProfile.Balanced,   icon: "\uf24e", accent: Theme.p.mauve },
                        { profile: PowerProfile.Performance, icon: "\uf0e7", accent: Theme.p.red }
                    ];
                    return list;
                }

                Repeater {
                    model: profilebtn.profiles

                    Rectangle {
                        id: button
                        required property var modelData
                        required property int index

                        // all buttons compare against the same value, which links them
                        readonly property bool selected: PowerProfiles.profile === modelData.profile
                        readonly property bool first: index === 0
                        readonly property bool last: index === profilebtn.profiles.length - 1

                        width: profilebtn.buttonWidth
                        height: profilebtn.buttonHeight

                        // round only the outside corners (Qt 6.7+)
                        topLeftRadius: first ? profilebtn.outerRadius : 0
                        bottomLeftRadius: first ? profilebtn.outerRadius : 0
                        topRightRadius: last ? profilebtn.outerRadius : 0
                        bottomRightRadius: last ? profilebtn.outerRadius : 0

                        color: selected ? modelData.accent : Theme.p.surface1

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: button.modelData.icon
                            color: button.selected ? Theme.p.surface0 : Theme.p.text
                            font.family: "CommitMono Nerd Font"
                            font.pixelSize: 16
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onClicked: PowerProfiles.profile = button.modelData.profile
                        }
                    }
                }
            }
            Row {
                id: powerbtn
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                property int buttonWidth: 60
                property int buttonHeight: 34
                property int outerRadius: 12

                readonly property var actions: [
                    // sleep
                    { icon: "\uf186", accent: Theme.p.blue,  command: ["systemctl", "suspend"] },
                    // lock
                    { icon: "\uf023", accent: Theme.p.green, command: ["loginctl", "lock-session"] },
                    // hibernate
                    { icon: "\uf2dc", accent: Theme.p.mauve, command: ["systemctl", "hibernate"] },
                    // shutdown
                    { icon: "\uf011", accent: Theme.p.red,   command: ["systemctl", "poweroff"] }
                ]

                Repeater {
                    model: powerbtn.actions

                    Rectangle {
                        id: button
                        required property var modelData
                        required property int index

                        readonly property bool first: index === 0
                        readonly property bool last: index === powerbtn.actions.length - 1
                        readonly property bool hovered: mouse.containsMouse

                        width: powerbtn.buttonWidth
                        height: powerbtn.buttonHeight

                        // round only the outer corners of the group
                        radius: 6

                        color: hovered ? modelData.accent : Theme.p.surface1
                        opacity: mouse.pressed ? 0.75 : 1.0

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: button.modelData.icon
                            color: button.hovered ? Theme.p.surface0 : Theme.p.text
                            font.family: "CommitMono Nerd Font"
                            font.pixelSize: 16
                        }

                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onClicked: Quickshell.execDetached(button.modelData.command)
                        }
                    }
                }
            }
        }
    }

    states: [
        State {
            name: "hover"
            when: mouse.containsMouse
            PropertyChanges {
                target: main; isOpenState: 0.0; fadeOutState: 0.0; isOpen: false; width: 45; color: Theme.p.surface1
            }
        },
        State {
            name: "centerOpen"
            PropertyChanges {
                target: main; isOpenState: 1.0; fadeOutState: 1.0; isOpen: true; width: 300; height: 600; color: Theme.p.surface0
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


/* Scrapped


Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    id: mute
                    implicitWidth: 32
                    implicitHeight: 32
                    radius: 6
                    color: Theme.p.surface1
                    Text {
                        anchors.centerIn: parent
                        text: main.isMuted ? "\ueb24" : "\ueb75"
                        color: main.isMuted ? Theme.p.red : Theme.p.mauve
                        font.family: "CommitMono Nerd Font"
                        font.pixelSize: 20
                        font.weight: 800
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {2
                            if (main.audio)
                                main.audio.muted = !main.audio.muted
                        }
                    }
                }



*/