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

    property bool textOnSlider: false
    property bool textOnFront: false

    property string knobText: "t"
    property string knobTextColor: "#FFF"

    property real wheelStep: 0.05   // fraction of the range per wheel notch

    readonly property bool dragging: mouseArea.pressed
    readonly property real ratio: {
        if (to <= from) return 0.0;
        return Math.max(0.0, Math.min(1.0, (value - from) / (to - from)));
    }

    // how far the knob can physically move
    readonly property real travel: Math.max(0, trackWidth - knobWidth)
    readonly property bool atMin: ratio <= 0.001

    signal moved(real newValue)
    signal toggle(bool togglestate)

    implicitWidth: trackWidth
    implicitHeight: Math.max(trackHeight, knobHeight)

    // clamp, apply, and notify only on real changes
    function setValue(newValue) {
        if (to <= from) return;
        const clamped = Math.max(from, Math.min(to, newValue));
        if (clamped === value) return;
        value = clamped;
        moved(clamped);
    }

    // knobCenterX is where the middle of the knob should go
    function updateFromX(knobCenterX) {
        if (travel <= 0) return;
        const normalized = Math.max(0, Math.min(1, (knobCenterX - knobWidth / 2) / travel));
        setValue(from + normalized * (to - from));
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: root.trackWidth
        height: root.trackHeight
        radius: root.trackRadius
        color: root.trackColor

        Rectangle {
            id: fill
            visible: !root.atMin
            // ends flush with the knob's right edge
            width: handle.x + handle.width
            height: parent.height
            radius: parent.radius
            color: root.fillColor
        }

        Rectangle {
            id: handle
            width: root.knobWidth
            height: root.knobHeight
            radius: root.knobRadius
            anchors.verticalCenter: parent.verticalCenter
            x: root.ratio * root.travel
            color: root.handleColor

            Text {
                visible: root.textOnSlider
                anchors.centerIn: parent
                color: root.knobTextColor
                text: root.knobText
                font.weight: 800
                font.family: "CommitMono Nerd Font"
            }
        }

        Text {
            visible: root.textOnFront
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "    " + root.knobText
            color: root.knobTextColor
        }
    }

    MouseArea {
        id: mouseArea
        // match the track horizontally so mouse.x lines up with it
        anchors.left: track.left
        anchors.right: track.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        // distance between the cursor and the knob's center while dragging
        property real grabOffset: 0

        onPressed: (mouse) => {
            const onKnob = mouse.x >= handle.x && mouse.x <= handle.x + handle.width;
            grabOffset = onKnob ? mouse.x - (handle.x + handle.width / 2) : 0;
            if (!onKnob) root.updateFromX(mouse.x);
        }
        onPositionChanged: (mouse) => {
            if (pressed) root.updateFromX(mouse.x - grabOffset);
        }
        onWheel: (wheel) => {
            if (wheel.angleDelta.y === 0) return;
            const notches = wheel.angleDelta.y / 120;
            root.setValue(root.value + notches * root.wheelStep * (root.to - root.from));
        }
        onDoubleClicked: {
            root.togglestate = !root.togglestate;
            root.toggle(root.togglestate);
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