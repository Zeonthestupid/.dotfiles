import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Services
import qs.Components


Item {
    id: root
    property real value: 0.0
    property bool togglestate: false
    property real from: 0.0
    property real to: 1.0
    property color trackColor: Theme.p.surface2
    property color fillColor: Theme.p.mauve
    property color handleColor: Theme.p.mauve

    property int trackHeight: 10
    property int trackWidth: 100
    property int trackRadius: 6

    property int knobHeight: 14
    property int knobWidth: 14
    property int knobRadius: 7

    property bool isPast : false
    property bool textOnSlider: false
    property bool textOnFront : true
    


    property string knobText: "t"
    property string knobTextColor: "#FFF"

    readonly property bool dragging: mouseArea.pressed
    readonly property real ratio: {
        if (to <= from) return 0.0;
        return Math.max(0.0, Math.min(1.0, (value - from) / (to - from)));
    }

    signal moved(real newValue)
    signal toggle(bool togglestate)

    function updateFromX(mouseX) {
        const clampedX = Math.max(0, Math.min(width, mouseX));
        const normalized = width > 0 ? (clampedX / width) : 0.0;
        const nextVal = from + normalized * (to - from);
        root.value = nextVal;
        if (clampedX > knobWidth) {
            isPast = true
        } else {
            isPast = false
        }
        root.moved(nextVal);
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: root.trackWidth
        height: trackHeight
        radius: trackRadius
        color: root.trackColor
        

        Rectangle {
            opacity: isPast? 1.0 : 0.0
            width: parent.width * root.ratio
            height: parent.height
            radius: parent.radius
            color: root.fillColor
        }
        
        Rectangle {
            id: handle
            width: knobWidth
            height: knobHeight
            radius: knobRadius
            anchors.verticalCenter: track.verticalCenter
            x: Math.max(0, Math.min(root.width - width, (root.width * root.ratio) - (width )))
            color: root.handleColor
            Text {
                visible: textOnSlider
                anchors.centerIn: parent
                color: knobTextColor
                text: knobText
                font.weight: 800
                font.family: "CommitMono Nerd Font"
            }
        }
        Text {
            visible: textOnFront
            anchors.left: parent.left
            text: "    " + knobText
            color: knobTextColor
            anchors.verticalCenter : parent.verticalCenter
        }
    }
    // Knob
    

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onPressed: (mouse) => root.updateFromX(mouse.x)
        onPositionChanged: (mouse) => {
            if (pressed) root.updateFromX(mouse.x);
        }
        onWheel: (wheel) => {
            const step = (root.to - root.from) * 0.05;
            const nextVal = Math.max(root.from, Math.min(root.to, root.value + (wheel.angleDelta.y > 0 ? step : -step)));
            root.value = nextVal;
            root.moved(nextVal);
        }
        onDoubleClicked: {
            togglestate = !root.togglestate
            root.toggle(togglestate)
        }
    }
}

/* example from the right power
Slider {
                    id: volume

                    implicitHeight: 32
                    implicitWidth: 200
                    trackWidth: 200
                    anchors.verticalCenter: parent.verticalCenter

                    Binding on value {
                        when: !volume.dragging
                        value: main.currentVol
                        restoreMode: Binding.RestoreNone
                    }

                    onMoved: (newValue) => {
                        if (main.audio) {
                            main.audio.muted = false
                            main.audio.volume = newValue
                        }
                    }
}

*/